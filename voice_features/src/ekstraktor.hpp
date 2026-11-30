#pragma once
#include <map>
#include <string>
#include <vector>

#include "praat_bridge.hpp"
#include "samogloski.hpp"
#include "segmentacja.hpp"

struct Opcje {
    bool odszumianie = true;
    double snr_odszumiania = 50.0;    // use the denoised variant below this SNR [dB]
    double hp_fc = 0;                 // 0 = derived from F0
    int max_kandydatow = 8;
    double min_pewnosc = 0.6;
    bool tylko_segmentacja = false;
    bool jedna_samogloska = false;    // analyze only the longest sustained vowel without splitting
    VowelOptions rozpoznawanie;
    SegmentationOptions segmentacja;
};

struct Kandydat {
    double od_s, do_s, pelny_od_s, pelny_do_s, F1, F2, F3, f0;
    std::string etykieta;
};

struct WynikSamogloski {
    std::string samogloska;
    double od_s = 0, do_s = 0;
    double pelny_od_s = 0, pelny_do_s = 0;
    double pewnosc_rozpoznania = 0;
    std::string wybrany_wariant;
    std::string powod_wyboru;
    Cechy cechy;
};

struct WynikNagrania {
    std::string plik;
    double fs = 0, czas_s = 0;
    int kanaly = 0;
    double przesterowanie_frakcja = 0;
    double snr_db = 0, tlo_db = 0;
    double przydzwiek_hz = 0;
    double hp_fc = 0;
    double vtln_k = 1, pewnosc_przypisania = 0;
    std::string metoda_rozpoznania;
    std::vector<Kandydat> kandydaci;
    std::map<std::string, WynikSamogloski> samogloski;  // "a", "i", "u"
    std::vector<std::string> ostrzezenia;
};

struct Audio;

struct GlosCache {
    bool valid = false;
    bool ma_segment = false;
    std::string wav_path;
    std::vector<double> x;  // DC-removed signal
    double fs = 0, czas_s = 0;
    int kanaly = 0;
    double przesterowanie_frakcja = 0;
    double snr_db = 0, tlo_db = 0;
    double przydzwiek_hz = 0;
    double hp_fc = 0;
    std::vector<bool> noise_frames;
    double hop_s = 0.01;
    size_t start = 0, end = 0;
    double pelny_od_s = 0, pelny_do_s = 0;
    double f0 = 0, F1 = 0, F2 = 0, F3 = 0;
    double vtln_k = 1.0;
    std::string metoda_rozpoznania;
    std::string etykieta;
    double pewnosc_przypisania = 0;
    double pewnosc_rozpoznania = 0;
    std::string wybrany_wariant;
    std::string powod_wyboru;
    std::vector<std::string> ostrzezenia;
};

/// Validates the recording, selects the winning segment and filter variant, and populates `cache`.
void sprawdz_nagranie(const std::string& plik, PraatBridge& praat, const Opcje& opcje, GlosCache& cache);
std::string do_json_sprawdz(const GlosCache& cache);

/// Segments, filters with the single chosen variant, and extracts the trimmed feature set.
/// If `cache` is non-null and `cache->valid && cache->wav_path == plik`, reuses and invalidates `*cache`.
WynikNagrania analizuj(const std::string& plik, PraatBridge& praat, const Opcje& opcje = {},
                       GlosCache* cache = nullptr);
std::string do_json(const WynikNagrania& w, int indent = 2);
