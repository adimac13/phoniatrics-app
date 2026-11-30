#include "ekstraktor.hpp"

#include <algorithm>
#include <cmath>
#include <sstream>
#include <utility>

#include "audio_io.hpp"
#include "dsp.hpp"
#include "samogloski.hpp"

using dsp::Vec;

namespace {

Vec slice(const Vec& x, size_t a, size_t b) {
    b = std::min(b, x.size());
    return a < b ? Vec(x.begin() + a, x.begin() + b) : Vec{};
}

double get_or(const Cechy& c, const char* key, double def) {
    auto it = c.find(key);
    return it != c.end() ? it->second : def;
}

Cechy cechy_cpp(const Vec& y, double fs) {
    Cechy o;
    const auto M = dsp::mfcc(y, fs, 13, 40, 8000.0, 0.025, 0.01);
    for (int q = 1; q <= 13; ++q) {
        Vec c;
        c.reserve(M.size());
        for (const auto& row : M) c.push_back(row[q]);
        const std::string n = std::to_string(q);
        o["mfcc" + n + "_mean"] = dsp::mean(c);
        o["mfcc" + n + "_std"] = dsp::stdev(c);
    }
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

void sprawdz_audio(const Audio& au, const std::string& wav_path, PraatBridge& praat, const Opcje& op, GlosCache& c) {
    c = GlosCache{};
    c.wav_path = wav_path;
    c.fs = au.fs;
    c.kanaly = au.channels;
    c.czas_s = au.fs > 0 ? au.x.size() / au.fs : 0.0;
    c.przesterowanie_frakcja = au.clip_fraction;
    if (au.clipped) c.ostrzezenia.push_back("przesterowanie nagrania (obciete probki) - zawyza shimmer i zaniza HNR");
    if (au.fs < 16000) c.ostrzezenia.push_back("czestotliwosc probkowania < 16 kHz - cechy widmowe > fs/2 niedostepne");

    c.x = au.x;
    dsp::remove_dc(c.x);

    // Segment on a 50 Hz high-passed copy: removes handling noise and wind rumble.
    const Vec xs = dsp::filtfilt(dsp::butter_highpass(4, 50.0, c.fs), c.x);
    auto seg = segment_vowels(xs, c.fs, op.segmentacja);
    c.snr_db = seg.snr_db;
    c.tlo_db = seg.noise_floor_db;
    c.noise_frames = std::move(seg.noise_frames);
    c.hop_s = seg.hop_s;

    if (seg.segments.empty()) {
        c.ostrzezenia.push_back("nie znaleziono odcinkow podtrzymanej fonacji");
        c.przydzwiek_hz = dsp::detect_hum(xs, c.fs, c.noise_frames, c.hop_s);
        if (c.przydzwiek_hz > 0)
            c.ostrzezenia.push_back("wykryto przydzwiek sieciowy " + std::to_string(int(c.przydzwiek_hz)) + " Hz");
        c.valid = false;
        return;
    }
    if (seg.snr_db < 25)
        c.ostrzezenia.push_back("niski SNR (" + std::to_string(int(seg.snr_db)) + " dB) - nagrywaj w cichym pomieszczeniu");

    std::vector<int> order;
    std::vector<VowelCandidate> vc;
    if (op.jedna_samogloska) {
        auto best_it = std::max_element(seg.segments.begin(), seg.segments.end(), [](const Segment& a, const Segment& b) {
            return (a.end - a.start) < (b.end - b.start);
        });
        order = {int(best_it - seg.segments.begin())};
        vc = {make_candidate(praat, xs, *best_it, c.fs)};
    } else {
        order.resize(seg.segments.size());
        for (size_t i = 0; i < order.size(); ++i) order[i] = int(i);
        std::sort(order.begin(), order.end(), [&](int a, int b) {
            return seg.segments[a].end - seg.segments[a].start > seg.segments[b].end - seg.segments[b].start;
        });
        if (int(order.size()) > op.max_kandydatow) order.resize(op.max_kandydatow);
        std::sort(order.begin(), order.end());
        vc.reserve(order.size());
        for (int i : order) vc.push_back(make_candidate(praat, xs, seg.segments[i], c.fs));
    }

    const VowelAssignment as = assign_vowels(vc, op.rozpoznawanie);
    c.vtln_k = as.vtln_k;
    c.metoda_rozpoznania = as.method;

    int win_v = -1;
    size_t best_len = 0;
    for (int v = 0; v < 3; ++v) {
        if (as.index[v] < 0) continue;
        const auto& s = seg.segments[order[as.index[v]]];
        const size_t len = s.end - s.start;
        if (win_v < 0 || len > best_len) {
            win_v = v;
            best_len = len;
        }
    }

    if (win_v >= 0) {
        const int ci = as.index[win_v];
        const Segment& ws = seg.segments[order[ci]];
        const VowelCandidate& wvc = vc[ci];
        c.ma_segment = true;
        c.start = ws.start;
        c.end = ws.end;
        c.pelny_od_s = ws.full_start / c.fs;
        c.pelny_do_s = ws.full_end / c.fs;
        c.f0 = wvc.f0;
        c.F1 = wvc.F1;
        c.F2 = wvc.F2;
        c.F3 = wvc.F3;
        c.etykieta = VowelAssignment::names[win_v];
        c.pewnosc_rozpoznania = as.confidence[win_v];
        c.pewnosc_przypisania = op.jedna_samogloska ? as.posterior : as.confidence[win_v];
        if (c.pewnosc_przypisania < op.min_pewnosc)
            c.ostrzezenia.push_back("niepewne rozpoznanie /" + c.etykieta + "/ (" +
                                    std::to_string(c.pewnosc_przypisania).substr(0, 4) + ")");
    } else {
        auto best_it = std::max_element(seg.segments.begin(), seg.segments.end(), [](const Segment& a, const Segment& b) {
            return (a.end - a.start) < (b.end - b.start);
        });
        c.start = best_it->start;
        c.end = best_it->end;
        c.pelny_od_s = best_it->full_start / c.fs;
        c.pelny_do_s = best_it->full_end / c.fs;
        c.f0 = best_it->f0_median;
        c.pewnosc_przypisania = 0.0;
        c.ostrzezenia.push_back("nie rozpoznano samogloski");
    }

    if (c.pelny_do_s - c.pelny_od_s < 3.0)
        c.ostrzezenia.push_back("zbyt krotki odcinek samogloski (< 3 s)");

    c.hp_fc = op.hp_fc > 0 ? op.hp_fc
            : (std::isfinite(c.f0) && c.f0 > 0 ? std::clamp(0.6 * c.f0, 40.0, 70.0) : 50.0);
    c.przydzwiek_hz = dsp::detect_hum(xs, c.fs, c.noise_frames, c.hop_s);
    if (c.przydzwiek_hz > 0)
        c.ostrzezenia.push_back("wykryto przydzwiek sieciowy " + std::to_string(int(c.przydzwiek_hz)) + " Hz");

    const double noise_s = double(std::count(c.noise_frames.begin(), c.noise_frames.end(), true)) * c.hop_s;
    if (op.odszumianie && c.snr_db < op.snr_odszumiania && noise_s >= 0.25) {
        c.wybrany_wariant = "gp_odszumianie";
        c.powod_wyboru = "SNR < " + std::to_string(int(op.snr_odszumiania)) + " dB i cisza >= 0.25 s -> odszumianie";
    } else if (c.przydzwiek_hz > 0 && std::isfinite(c.f0) && c.f0 >= 1.4 * c.przydzwiek_hz) {
        c.wybrany_wariant = "gp_przydzwiek";
        c.powod_wyboru = "przydzwiek sieciowy -> filtr wycinajacy";
    } else {
        c.wybrany_wariant = "gornoprzepustowy";
        c.powod_wyboru = "filtr gornoprzepustowy";
    }

    c.valid = !wav_path.empty() && c.ma_segment;
}

WynikNagrania analizuj_z_cache(GlosCache&& c, const std::string& plik, PraatBridge& praat, const Opcje& op) {
    WynikNagrania w;
    w.plik = plik;
    w.fs = c.fs;
    w.czas_s = c.czas_s;
    w.kanaly = c.kanaly;
    w.przesterowanie_frakcja = c.przesterowanie_frakcja;
    w.snr_db = c.snr_db;
    w.tlo_db = c.tlo_db;
    w.przydzwiek_hz = c.przydzwiek_hz;
    w.hp_fc = c.hp_fc;
    w.vtln_k = c.vtln_k;
    w.pewnosc_przypisania = c.pewnosc_przypisania;
    w.metoda_rozpoznania = c.metoda_rozpoznania;
    w.ostrzezenia = c.ostrzezenia;

    if (!c.ma_segment) return w;

    const double od_s = c.start / c.fs;
    const double do_s = c.end / c.fs;
    w.kandydaci.push_back({od_s, do_s, c.pelny_od_s, c.pelny_do_s, c.F1, c.F2, c.F3, c.f0, c.etykieta});

    WynikSamogloski r;
    r.samogloska = c.etykieta;
    r.od_s = od_s;
    r.do_s = do_s;
    r.pelny_od_s = c.pelny_od_s;
    r.pelny_do_s = c.pelny_do_s;
    r.pewnosc_rozpoznania = c.pewnosc_rozpoznania;
    r.wybrany_wariant = c.wybrany_wariant;
    r.powod_wyboru = c.powod_wyboru;

    if (op.tylko_segmentacja) {
        w.samogloski[r.samogloska] = std::move(r);
        return w;
    }

    // Apply only the single selected filter variant and slice [start, end].
    Vec sig = dsp::filtfilt(dsp::butter_highpass(4, c.hp_fc, c.fs), c.x);
    if (c.wybrany_wariant == "gp_przydzwiek") {
        sig = dsp::remove_hum(sig, c.fs, c.przydzwiek_hz, 1.01 * c.przydzwiek_hz);
    } else if (c.wybrany_wariant == "gp_odszumianie") {
        if (c.przydzwiek_hz > 0 && std::isfinite(c.f0) && c.f0 >= 1.4 * c.przydzwiek_hz)
            sig = dsp::remove_hum(sig, c.fs, c.przydzwiek_hz, 1.01 * c.przydzwiek_hz);
        Vec d = dsp::spectral_subtraction(sig, c.fs, c.noise_frames, c.hop_s);
        if (!d.empty()) sig = std::move(d);
    }

    const Vec y = slice(sig, c.start, c.end);
    Cechy cechy = praat.features(y, c.fs);
    for (const auto& [k, val] : cechy_cpp(y, c.fs)) cechy[k] = val;

    if (!std::isfinite(get_or(cechy, "f0_srednia_hz", NAN))) {
        w.ostrzezenia.push_back("/" + r.samogloska + "/: brak periodycznosci (nie wykryto F0) - "
                                "miary perturbacji niedostepne, dostepne cechy widmowe i MFCC");
    }
    r.cechy = std::move(cechy);
    w.samogloski[r.samogloska] = std::move(r);
    return w;
}

}  // namespace

void sprawdz_nagranie(const std::string& plik, PraatBridge& praat, const Opcje& op, GlosCache& cache) {
    cache = GlosCache{};
    sprawdz_audio(load_audio(plik), plik, praat, op, cache);
}

WynikNagrania analizuj(const std::string& plik, PraatBridge& praat, const Opcje& op, GlosCache* cache) {
    GlosCache local;
    if (cache && cache->valid && !plik.empty() && cache->wav_path == plik) {
        local = std::move(*cache);
        *cache = GlosCache{};  // Invalidate so a future call never reuses stale data.
    } else {
        if (cache) *cache = GlosCache{};
        sprawdz_nagranie(plik, praat, op, local);
        local.valid = false;
    }
    return analizuj_z_cache(std::move(local), plik, praat, op);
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

std::string do_json_sprawdz(const GlosCache& c) {
    const double czas_samogloski_s = c.pelny_do_s > c.pelny_od_s ? (c.pelny_do_s - c.pelny_od_s) : 0.0;
    const bool za_krotkie = czas_samogloski_s < 3.0;
    const bool pewnosc_ok = !c.etykieta.empty() && std::isfinite(c.pewnosc_przypisania) && c.pewnosc_przypisania > 0.5;
    std::ostringstream o;
    o << "{\n"
      << "  \"fs_hz\": " << num(c.fs) << ",\n"
      << "  \"czas_s\": " << num(c.czas_s) << ",\n"
      << "  \"kanaly\": " << c.kanaly << ",\n"
      << "  \"przesterowanie_frakcja\": " << num(c.przesterowanie_frakcja) << ",\n"
      << "  \"snr_db\": " << num(c.snr_db) << ",\n"
      << "  \"przydzwiek_hz\": " << num(c.przydzwiek_hz) << ",\n"
      << "  \"pelny_od_s\": " << num(c.pelny_od_s) << ",\n"
      << "  \"pelny_do_s\": " << num(c.pelny_do_s) << ",\n"
      << "  \"czas_samogloski_s\": " << num(czas_samogloski_s) << ",\n"
      << "  \"za_krotkie\": " << (za_krotkie ? "true" : "false") << ",\n"
      << "  \"etykieta\": \"" << esc(c.etykieta) << "\",\n"
      << "  \"pewnosc_przypisania\": " << num(c.pewnosc_przypisania) << ",\n"
      << "  \"pewnosc_ok\": " << (pewnosc_ok ? "true" : "false") << ",\n"
      << "  \"wariant\": \"" << esc(c.wybrany_wariant) << "\",\n"
      << "  \"ostrzezenia\": [";
    for (size_t i = 0; i < c.ostrzezenia.size(); ++i)
        o << (i ? ", " : "") << "\"" << esc(c.ostrzezenia[i]) << "\"";
    o << "]\n}\n";
    return o.str();
}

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
          << "      \"cechy\": " << map_json(r.cechy, "      ")
          << "\n    }";
        first = false;
    }
    o << "\n  }\n}\n";
    return o.str();
}
