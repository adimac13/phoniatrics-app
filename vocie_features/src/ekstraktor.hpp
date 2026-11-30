#pragma once
#include <map>
#include <string>
#include <vector>

#include "praat_bridge.hpp"
#include "samogloski.hpp"
#include "segmentacja.hpp"

struct Opcje {
    bool wszystkie_warianty = false;  // also return features of every filter variant
    bool odszumianie = true;
    double snr_odszumiania = 50.0;    // use the denoised variant below this SNR [dB]
    double hp_fc = 0;                 // 0 = derived from F0
    int max_kandydatow = 8;
    double min_pewnosc = 0.6;
    bool tylko_segmentacja = false;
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
    std::map<std::string, double> jakosc_wariantow;
    std::map<std::string, Cechy> wszystkie_warianty;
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

/// Segments /a/ /i/ /u/, filters, extracts features and picks the most reliable variant per vowel.
WynikNagrania analizuj(const std::string& plik, PraatBridge& praat, const Opcje& opcje = {});
/// Same as analizuj() for an in-memory mono signal in [-1, 1].
WynikNagrania analizuj_sygnal(const std::vector<double>& x, double fs, PraatBridge& praat, const Opcje& opcje = {});
WynikNagrania analizuj_sygnal(const Audio& audio, PraatBridge& praat, const Opcje& opcje = {});
std::string do_json(const WynikNagrania& w, int indent = 2);
