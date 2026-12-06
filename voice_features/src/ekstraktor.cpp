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
    // 50 Hz Butterworth high-pass filter: removes handling noise and wind rumble; reused for feature extraction.
    c.x = dsp::filtfilt(dsp::butter_highpass(4, 50.0, c.fs), c.x);

    auto seg = segment_vowels(c.x, c.fs, op.segmentacja);
    c.snr_db = seg.snr_db;
    c.tlo_db = seg.noise_floor_db;

    if (seg.segments.empty()) {
        c.ostrzezenia.push_back("nie znaleziono odcinkow podtrzymanej fonacji");
        c.valid = false;
        return;
    }
    if (seg.snr_db < 25)
        c.ostrzezenia.push_back("niski SNR (" + std::to_string(int(seg.snr_db)) + " dB) - nagrywaj w cichym pomieszczeniu");

    auto best_it = std::max_element(seg.segments.begin(), seg.segments.end(), [](const Segment& a, const Segment& b) {
        return (a.end - a.start) < (b.end - b.start);
    });
    const Segment& ws = *best_it;
    const Vec y = slice(c.x, ws.start, ws.end);
    const Cechy f = praat.formants(y, c.fs);

    c.start = ws.start;
    c.end = ws.end;
    c.pelny_od_s = ws.full_start / c.fs;
    c.pelny_do_s = ws.full_end / c.fs;
    c.F1 = get_or(f, "F1", NAN);
    c.F2 = get_or(f, "F2", NAN);
    c.F3 = get_or(f, "F3", NAN);
    c.f0 = get_or(f, "f0", ws.f0_median);

    const VowelACheck va = detect_vowel_a(c.F1, c.F2);
    c.wykryto_a = va.wykryto_a;
    c.pewnosc_przypisania = va.pewnosc;
    c.vtln_k = va.vtln_k;
    c.ma_segment = va.wykryto_a;

    if (!c.wykryto_a) {
        c.ostrzezenia.push_back("nie wykryto samogloski /a/");
    } else if (c.pewnosc_przypisania < op.min_pewnosc) {
        c.ostrzezenia.push_back("niepewne rozpoznanie /a/ (" +
                                std::to_string(c.pewnosc_przypisania).substr(0, 4) + ")");
    }

    if (c.pelny_do_s - c.pelny_od_s < 3.0)
        c.ostrzezenia.push_back("zbyt krotki odcinek samogloski (< 3 s)");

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
    w.vtln_k = c.vtln_k;
    w.wykryto_a = c.wykryto_a;
    w.pewnosc_przypisania = c.pewnosc_przypisania;
    w.ostrzezenia = c.ostrzezenia;

    if (!c.ma_segment) return w;

    const double od_s = c.start / c.fs;
    const double do_s = c.end / c.fs;
    w.kandydaci.push_back({od_s, do_s, c.pelny_od_s, c.pelny_do_s, c.F1, c.F2, c.F3, c.f0, c.wykryto_a});

    WynikSamogloski r;
    r.samogloska = "a";
    r.od_s = od_s;
    r.do_s = do_s;
    r.pelny_od_s = c.pelny_od_s;
    r.pelny_do_s = c.pelny_do_s;
    r.pewnosc_rozpoznania = c.pewnosc_przypisania;

    if (op.tylko_segmentacja) {
        w.samogloski[r.samogloska] = std::move(r);
        return w;
    }

    const Vec y = slice(c.x, c.start, c.end);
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
    std::ostringstream o;
    o << "{\n"
      << "  \"fs_hz\": " << num(c.fs) << ",\n"
      << "  \"czas_s\": " << num(c.czas_s) << ",\n"
      << "  \"kanaly\": " << c.kanaly << ",\n"
      << "  \"przesterowanie_frakcja\": " << num(c.przesterowanie_frakcja) << ",\n"
      << "  \"snr_db\": " << num(c.snr_db) << ",\n"
      << "  \"pelny_od_s\": " << num(c.pelny_od_s) << ",\n"
      << "  \"pelny_do_s\": " << num(c.pelny_do_s) << ",\n"
      << "  \"czas_samogloski_s\": " << num(czas_samogloski_s) << ",\n"
      << "  \"za_krotkie\": " << (za_krotkie ? "true" : "false") << ",\n"
      << "  \"wykryto_a\": " << (c.wykryto_a ? "true" : "false") << ",\n"
      << "  \"pewnosc_przypisania\": " << num(c.pewnosc_przypisania) << ",\n"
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
      << "  \"snr_db\": " << num(w.snr_db) << ",\n  \"vtln_k\": " << num(w.vtln_k) << ",\n"
      << "  \"wykryto_a\": " << (w.wykryto_a ? "true" : "false") << ",\n"
      << "  \"pewnosc_przypisania\": " << num(w.pewnosc_przypisania) << ",\n  \"ostrzezenia\": [";
    for (size_t i = 0; i < w.ostrzezenia.size(); ++i) o << (i ? ", " : "") << "\"" << esc(w.ostrzezenia[i]) << "\"";
    o << "],\n  \"segmenty\": [";
    for (size_t i = 0; i < w.kandydaci.size(); ++i) {
        const auto& k = w.kandydaci[i];
        o << (i ? "," : "") << "\n    {\"od_s\": " << num(k.od_s) << ", \"do_s\": " << num(k.do_s)
          << ", \"F1\": " << num(k.F1) << ", \"F2\": " << num(k.F2) << ", \"f0\": " << num(k.f0)
          << ", \"wykryto_a\": " << (k.wykryto_a ? "true" : "false") << "}";
    }
    o << "\n  ],\n  \"samogloski\": {";
    bool first = true;
    for (const auto& [name, r] : w.samogloski) {
        o << (first ? "\n" : ",\n") << "    \"" << name << "\": {\n"
          << "      \"od_s\": " << num(r.od_s) << ", \"do_s\": " << num(r.do_s) << ",\n"
          << "      \"pelny_od_s\": " << num(r.pelny_od_s) << ", \"pelny_do_s\": " << num(r.pelny_do_s) << ",\n"
          << "      \"pewnosc_rozpoznania\": " << num(r.pewnosc_rozpoznania) << ",\n"
          << "      \"cechy\": " << map_json(r.cechy, "      ")
          << "\n    }";
        first = false;
    }
    o << "\n  }\n}\n";
    return o.str();
}
