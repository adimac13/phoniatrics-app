#pragma once
#include <map>
#include <string>
#include <vector>

#include "praat_bridge.hpp"
#include "samogloski.hpp"
#include "segmentacja.hpp"

struct Opcje {
    double min_pewnosc = 0.6;
    bool tylko_segmentacja = false;
    SegmentationOptions segmentacja;
};

struct Kandydat {
    double od_s, do_s, pelny_od_s, pelny_do_s, F1, F2, F3, f0;
    bool wykryto_a = false;
};

struct WynikSamogloski {
    std::string samogloska;
    double od_s = 0, do_s = 0;
    double pelny_od_s = 0, pelny_do_s = 0;
    double pewnosc_rozpoznania = 0;
    Cechy cechy;
};

struct WynikNagrania {
    std::string plik;
    double fs = 0, czas_s = 0;
    int kanaly = 0;
    double przesterowanie_frakcja = 0;
    double snr_db = 0, tlo_db = 0;
    double vtln_k = 1, pewnosc_przypisania = 0;
    bool wykryto_a = false;
    std::vector<Kandydat> kandydaci;
    std::map<std::string, WynikSamogloski> samogloski;  // "a"
    std::vector<std::string> ostrzezenia;
};

struct Audio;

struct GlosCache {
    bool valid = false;
    bool ma_segment = false;
    bool wykryto_a = false;
    std::string wav_path;
    std::vector<double> x;  // DC-removed and 50 Hz Butterworth high-pass filtered signal
    double fs = 0, czas_s = 0;
    int kanaly = 0;
    double przesterowanie_frakcja = 0;
    double snr_db = 0, tlo_db = 0;
    size_t start = 0, end = 0;
    double pelny_od_s = 0, pelny_do_s = 0;
    double f0 = 0, F1 = 0, F2 = 0, F3 = 0;
    double vtln_k = 1.0;
    double pewnosc_przypisania = 0;
    std::vector<std::string> ostrzezenia;
};

/// Validates the recording, filters with a 50 Hz high-pass filter, selects the winning segment, and populates `cache`.
void sprawdz_nagranie(const std::string& plik, PraatBridge& praat, const Opcje& opcje, GlosCache& cache);
std::string do_json_sprawdz(const GlosCache& cache);

/// Segments, filters with a 50 Hz high-pass filter, and extracts the trimmed feature set.
/// If `cache` is non-null and `cache->valid && cache->wav_path == plik`, reuses and invalidates `*cache`.
WynikNagrania analizuj(const std::string& plik, PraatBridge& praat, const Opcje& opcje = {},
                       GlosCache* cache = nullptr);
std::string do_json(const WynikNagrania& w, int indent = 2);
