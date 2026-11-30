#include "ekstraktor.hpp"

#include <algorithm>
#include <cmath>
#include <sstream>

#include "audio_io.hpp"
#include "dsp.hpp"
#include "perturbacja.hpp"
#include "samogloski.hpp"

using dsp::Vec;

namespace {

// Tie-break order when quality scores are equal.
const std::vector<std::string> WARIANTY = {"gornoprzepustowy", "bez_filtra", "gp_przydzwiek", "gp_odszumianie"};
constexpr double TIE = 0.005;

Vec slice(const Vec& x, size_t a, size_t b) {
    b = std::min(b, x.size());
    return a < b ? Vec(x.begin() + a, x.begin() + b) : Vec{};
}

double get_or(const Cechy& c, const char* key, double def) {
    auto it = c.find(key);
    return it != c.end() ? it->second : def;
}

Cechy cechy_cpp(const Vec& y, double fs, double f0) {
    Cechy o;
    const auto tr = dsp::frame_track(y, fs, 0.01, 60, 700, 0.45);
    const auto M = dsp::mfcc(y, fs, 13, 40, 8000.0, 0.025, 0.01);
    std::vector<int> voiced;
    for (int t = 0; t < int(M.size()); ++t)
        if (t < int(tr.f0.size()) && tr.f0[t] > 0) voiced.push_back(t);
    if (voiced.size() < 10)
        for (int t = 0; t < int(M.size()); ++t) voiced.push_back(t);
    if (!M.empty()) {
        for (int q = 1; q <= 13; ++q) {
            Vec c, d;
            for (int t : voiced) {
                c.push_back(M[t][q]);
                if (t >= 2 && t + 2 < int(M.size()))
                    d.push_back((M[t + 1][q] - M[t - 1][q] + 2 * (M[t + 2][q] - M[t - 2][q])) / 10.0);
            }
            const std::string n = std::to_string(q);
            o["mfcc" + n + "_mean"] = dsp::mean(c);
            o["mfcc" + n + "_std"] = dsp::stdev(c);
            o["dmfcc" + n + "_std"] = dsp::stdev(d);
        }
    }
    const auto ss = dsp::spectral_stats(y, fs);
    o["spec_centroid_hz"] = ss.centroid_hz;
    o["spec_flatness_db"] = ss.flatness_db;
    o["spec_rolloff85_hz"] = ss.rolloff85_hz;
    for (const auto& [k, v] : perturbacja::extracting_shimmer_jitter(y, fs, f0)) o["wlasny_" + k] = v;
    return o;
}

VowelCandidate make_candidate(PraatBridge& praat, const Vec& xs, const Segment& s, double fs) {
    const Vec y = slice(xs, s.start, s.end);
    const Cechy f = praat.formants(y, fs);
    VowelCandidate c;
    c.F1 = get_or(f, "F1", NAN);
    c.F2 = get_or(f, "F2", NAN);
    c.F3 = get_or(f, "F3", NAN);
    c.f0 = get_or(f, "f0", s.f0_median);
    c.duration_s = double(s.end - s.start) / fs;
    c.periodicity = s.nacf_mean;
    const auto M = dsp::mfcc(y, fs, 12, 40, 8000.0, 0.025, 0.01);
    if (M.size() >= 10) {
        for (int q = 1; q <= 12; ++q) {
            double m = 0;
            for (const auto& r : M) m += r[q];
            c.cep[q - 1] = m / M.size();
        }
        c.has_cep = true;
    }
    return c;
}

int count_found(const VowelAssignment& a) {
    return int(std::count_if(a.index.begin(), a.index.end(), [](int k) { return k >= 0; }));
}

WynikSamogloski vowel_base(int v, const Segment& s, double fs, double confidence) {
    WynikSamogloski r;
    r.samogloska = VowelAssignment::names[v];
    r.od_s = s.start / fs;
    r.do_s = s.end / fs;
    r.pelny_od_s = s.full_start / fs;
    r.pelny_do_s = s.full_end / fs;
    r.pewnosc_rozpoznania = confidence;
    return r;
}

// Denoising gave the features closest to the clean originals at every tested SNR, while the quality
// score q is usually tied across variants. So: best q among the non-denoised variants, then switch to
// the denoised one below snr_odszumiania unless it costs more than 0.05 in q.
void pick_variant(WynikSamogloski& r, double snr_db, const Opcje& op, const std::map<std::string, Cechy>& res) {
    std::string best;
    double bq = -1;
    for (const auto& name : WARIANTY) {
        if (!res.count(name) || name == "gp_odszumianie") continue;
        const double q = r.jakosc_wariantow[name];
        if (q > bq + TIE) { bq = q; best = name; }
    }
    const double q_raw = r.jakosc_wariantow["bez_filtra"], q_hp = r.jakosc_wariantow["gornoprzepustowy"];
    std::ostringstream why;
    why.precision(3);
    if (res.count("gp_odszumianie") && snr_db < op.snr_odszumiania && r.jakosc_wariantow["gp_odszumianie"] >= bq - 0.05) {
        why << "SNR " << snr_db << " dB < " << op.snr_odszumiania << " dB -> odszumianie (q="
            << r.jakosc_wariantow["gp_odszumianie"] << ", bez odszumiania " << bq << ")";
        best = "gp_odszumianie";
    } else {
        why << "najwyzsza jakosc pomiaru q=" << bq << " (bez filtra " << q_raw << ", gornoprzepustowy " << q_hp << ")";
        if (best == "gornoprzepustowy" && std::fabs(q_hp - q_raw) <= TIE) why << "; remis -> filtr GP";
        if (best == "bez_filtra") why << "; bez filtra pomiar wiarygodniejszy";
    }
    r.wybrany_wariant = best;
    r.powod_wyboru = why.str();
    r.cechy = res.at(best);
}

}  // namespace

WynikNagrania analizuj(const std::string& plik, PraatBridge& praat, const Opcje& op) {
    WynikNagrania w = analizuj_sygnal(load_audio(plik), praat, op);
    w.plik = plik;
    return w;
}

WynikNagrania analizuj_sygnal(const std::vector<double>& x, double fs, PraatBridge& praat, const Opcje& op) {
    Audio au;
    au.x = x;
    au.fs = fs;
    au.channels = 1;
    size_t clip = 0;
    for (double v : x) clip += std::fabs(v) >= 0.999;
    au.clip_fraction = x.empty() ? 0 : double(clip) / x.size();
    au.clipped = au.clip_fraction > 0.001;
    return analizuj_sygnal(au, praat, op);
}

WynikNagrania analizuj_sygnal(const Audio& au, PraatBridge& praat, const Opcje& op) {
    WynikNagrania w;
    w.fs = au.fs;
    w.kanaly = au.channels;
    w.czas_s = au.x.size() / au.fs;
    w.przesterowanie_frakcja = au.clip_fraction;
    if (au.clipped) w.ostrzezenia.push_back("przesterowanie nagrania (obciete probki) - zawyza shimmer i zaniza HNR");
    if (au.fs < 16000) w.ostrzezenia.push_back("czestotliwosc probkowania < 16 kHz - cechy widmowe > fs/2 niedostepne");
    Vec x = au.x;
    dsp::remove_dc(x);

    // Segment on a 50 Hz high-passed copy: removes handling noise and wind rumble.
    const Vec xs = dsp::filtfilt(dsp::butter_highpass(4, 50.0, au.fs), x);
    auto seg = segment_vowels(xs, au.fs, op.segmentacja);
    w.snr_db = seg.snr_db;
    w.tlo_db = seg.noise_floor_db;
    if (seg.segments.empty()) {
        w.ostrzezenia.push_back("nie znaleziono odcinkow podtrzymanej fonacji");
        return w;
    }
    if (seg.snr_db < 25)
        w.ostrzezenia.push_back("niski SNR (" + std::to_string(int(seg.snr_db)) + " dB) - nagrywaj w cichym pomieszczeniu");

    std::vector<int> order;
    std::vector<VowelCandidate> vc;
    std::map<std::pair<size_t, size_t>, VowelCandidate> cache;
    auto identify = [&]() {
        order.resize(seg.segments.size());
        for (size_t i = 0; i < order.size(); ++i) order[i] = int(i);
        std::sort(order.begin(), order.end(), [&](int a, int b) {
            return seg.segments[a].end - seg.segments[a].start > seg.segments[b].end - seg.segments[b].start;
        });
        if (int(order.size()) > op.max_kandydatow) order.resize(op.max_kandydatow);
        std::sort(order.begin(), order.end());
        vc.clear();
        for (int i : order) {
            const auto& s = seg.segments[i];
            const auto key = std::make_pair(s.start, s.end);
            if (!cache.count(key)) cache[key] = make_candidate(praat, xs, s, au.fs);
            vc.push_back(cache[key]);
        }
        return assign_vowels(vc, op.rozpoznawanie);
    };
    auto complete = [&](const VowelAssignment& a) {
        for (int v = 0; v < 3; ++v)
            if (a.index[v] < 0 || a.confidence[v] < op.min_pewnosc) return false;
        return true;
    };

    // A missing vowel usually means two vowels were said without a pause and the spectral change was
    // below split_thr in noise. Retry with a lower threshold; keep a split only if it helps recognition.
    auto as = identify();
    for (int round = 0; round < 2 && !complete(as); ++round) {
        std::vector<size_t> idx(seg.segments.size());
        for (size_t i = 0; i < idx.size(); ++i) idx[i] = i;
        std::sort(idx.begin(), idx.end(), [&](size_t a, size_t b) {
            return seg.segments[a].full_end - seg.segments[a].full_start >
                   seg.segments[b].full_end - seg.segments[b].full_start;
        });
        bool accepted = false;
        for (size_t i : idx) {
            auto trial = seg;
            if (!split_segment(trial, i, au.fs, xs.size(), 4.0, op.segmentacja)) continue;
            std::swap(seg, trial);
            auto as2 = identify();
            if (complete(as2) || (count_found(as2) > count_found(as) && round == 0)) {
                as = as2;
                accepted = true;
                w.ostrzezenia.push_back("samogloski bez pauzy - odcinek podzielony na podstawie zmiany widma");
                break;
            }
            std::swap(seg, trial);
        }
        if (!accepted) break;
    }
    as = identify();

    for (size_t j = 0; j < order.size(); ++j) {
        const auto& s = seg.segments[order[j]];
        w.kandydaci.push_back({s.start / au.fs, s.end / au.fs, s.full_start / au.fs, s.full_end / au.fs,
                               vc[j].F1, vc[j].F2, vc[j].F3, vc[j].f0, ""});
    }
    w.vtln_k = as.vtln_k;
    w.metoda_rozpoznania = as.method;
    w.pewnosc_przypisania = as.posterior;
    Vec f0s;
    for (int v = 0; v < 3; ++v) {
        const std::string name = VowelAssignment::names[v];
        if (as.index[v] < 0) {
            w.ostrzezenia.push_back("nie znaleziono samogloski /" + name + "/");
            continue;
        }
        w.kandydaci[as.index[v]].etykieta = name;
        f0s.push_back(vc[as.index[v]].f0);
        if (as.confidence[v] < op.min_pewnosc)
            w.ostrzezenia.push_back("niepewne rozpoznanie /" + name + "/ (" +
                                    std::to_string(as.confidence[v]).substr(0, 4) + ")");
    }
    if (f0s.empty()) return w;
    if (op.tylko_segmentacja) {
        for (int v = 0; v < 3; ++v)
            if (as.index[v] >= 0)
                w.samogloski[VowelAssignment::names[v]] =
                    vowel_base(v, seg.segments[order[as.index[v]]], au.fs, as.confidence[v]);
        return w;
    }

    // Filter variants of the whole recording; all use the same segment boundaries.
    const double f0min = *std::min_element(f0s.begin(), f0s.end());
    w.hp_fc = op.hp_fc > 0 ? op.hp_fc : std::clamp(0.6 * f0min, 40.0, 70.0);
    std::map<std::string, Vec> var;
    var["bez_filtra"] = x;
    var["gornoprzepustowy"] = dsp::filtfilt(dsp::butter_highpass(4, w.hp_fc, au.fs), x);
    w.przydzwiek_hz = dsp::detect_hum(var["gornoprzepustowy"], au.fs, seg.noise_frames, seg.hop_s);
    Vec base = var["gornoprzepustowy"];
    if (w.przydzwiek_hz > 0) {
        w.ostrzezenia.push_back("wykryto przydzwiek sieciowy " + std::to_string(int(w.przydzwiek_hz)) + " Hz");
        // Notch the fundamental only: notches on its harmonics also remove voice harmonics.
        // The rest of the hum is in the noise spectrum and goes with spectral subtraction.
        if (f0min >= 1.4 * w.przydzwiek_hz) {
            var["gp_przydzwiek"] = dsp::remove_hum(base, au.fs, w.przydzwiek_hz, 1.01 * w.przydzwiek_hz);
            base = var["gp_przydzwiek"];
        }
    }
    if (op.odszumianie) {
        Vec d = dsp::spectral_subtraction(base, au.fs, seg.noise_frames, seg.hop_s);
        if (!d.empty()) var["gp_odszumianie"] = std::move(d);
    }

    for (int v = 0; v < 3; ++v) {
        if (as.index[v] < 0) continue;
        const auto& s = seg.segments[order[as.index[v]]];
        WynikSamogloski r = vowel_base(v, s, au.fs, as.confidence[v]);
        std::map<std::string, Cechy> res;
        for (const auto& [name, sig] : var) {
            const Vec y = slice(sig, s.start, s.end);
            Cechy c = praat.features(y, au.fs);
            for (const auto& [k, val] : cechy_cpp(y, au.fs, get_or(c, "f0_mediana_hz", s.f0_median))) c[k] = val;
            r.jakosc_wariantow[name] = get_or(c, "q_jakosc", 0.0);
            res[name] = std::move(c);
        }
        pick_variant(r, w.snr_db, op, res);
        if (get_or(r.cechy, "ok", 0) == 0)
            w.ostrzezenia.push_back("/" + r.samogloska + "/: brak periodycznosci (nie wykryto F0) - "
                                    "miary perturbacji niedostepne, dostepne cechy widmowe i MFCC");
        if (op.wszystkie_warianty) r.wszystkie_warianty = std::move(res);
        w.samogloski[r.samogloska] = std::move(r);
    }
    return w;
}

namespace {

std::string esc(const std::string& s) {
    std::string o;
    for (char c : s) {
        if (c == '"' || c == '\\') { o += '\\'; o += c; }
        else if (c == '\n') o += "\\n";
        else o += c;
    }
    return o;
}

std::string num(double v) {
    if (!std::isfinite(v)) return "null";
    std::ostringstream s;
    s.precision(8);
    s << v;
    return s.str();
}

std::string map_json(const Cechy& c, const std::string& ind) {
    std::string o = "{";
    bool first = true;
    for (const auto& [k, v] : c) {
        o += (first ? "\n" : ",\n") + ind + "  \"" + esc(k) + "\": " + num(v);
        first = false;
    }
    return o + "\n" + ind + "}";
}

}  // namespace

std::string do_json(const WynikNagrania& w, int) {
    std::ostringstream o;
    o << "{\n  \"plik\": \"" << esc(w.plik) << "\",\n"
      << "  \"fs_hz\": " << num(w.fs) << ",\n  \"czas_s\": " << num(w.czas_s) << ",\n"
      << "  \"kanaly\": " << w.kanaly << ",\n  \"przesterowanie_frakcja\": " << num(w.przesterowanie_frakcja) << ",\n"
      << "  \"snr_db\": " << num(w.snr_db) << ",\n  \"przydzwiek_hz\": " << num(w.przydzwiek_hz) << ",\n"
      << "  \"filtr_gp_hz\": " << num(w.hp_fc) << ",\n  \"vtln_k\": " << num(w.vtln_k) << ",\n"
      << "  \"pewnosc_przypisania\": " << num(w.pewnosc_przypisania) << ",\n"
      << "  \"metoda_rozpoznania\": \"" << w.metoda_rozpoznania << "\",\n  \"ostrzezenia\": [";
    for (size_t i = 0; i < w.ostrzezenia.size(); ++i) o << (i ? ", " : "") << "\"" << esc(w.ostrzezenia[i]) << "\"";
    o << "],\n  \"segmenty\": [";
    for (size_t i = 0; i < w.kandydaci.size(); ++i) {
        const auto& k = w.kandydaci[i];
        o << (i ? "," : "") << "\n    {\"od_s\": " << num(k.od_s) << ", \"do_s\": " << num(k.do_s)
          << ", \"F1\": " << num(k.F1) << ", \"F2\": " << num(k.F2) << ", \"f0\": " << num(k.f0)
          << ", \"etykieta\": \"" << k.etykieta << "\"}";
    }
    o << "\n  ],\n  \"samogloski\": {";
    bool first = true;
    for (const auto& [name, r] : w.samogloski) {
        o << (first ? "\n" : ",\n") << "    \"" << name << "\": {\n"
          << "      \"od_s\": " << num(r.od_s) << ", \"do_s\": " << num(r.do_s) << ",\n"
          << "      \"pelny_od_s\": " << num(r.pelny_od_s) << ", \"pelny_do_s\": " << num(r.pelny_do_s) << ",\n"
          << "      \"pewnosc_rozpoznania\": " << num(r.pewnosc_rozpoznania) << ",\n"
          << "      \"wariant\": \"" << r.wybrany_wariant << "\",\n"
          << "      \"powod_wyboru\": \"" << esc(r.powod_wyboru) << "\",\n"
          << "      \"jakosc_wariantow\": " << map_json(r.jakosc_wariantow, "      ") << ",\n"
          << "      \"cechy\": " << map_json(r.cechy, "      ");
        if (!r.wszystkie_warianty.empty()) {
            o << ",\n      \"wszystkie_warianty\": {";
            bool f2 = true;
            for (const auto& [vn, c] : r.wszystkie_warianty) {
                o << (f2 ? "\n" : ",\n") << "        \"" << vn << "\": " << map_json(c, "        ");
                f2 = false;
            }
            o << "\n      }";
        }
        o << "\n    }";
        first = false;
    }
    o << "\n  }\n}\n";
    return o.str();
}
