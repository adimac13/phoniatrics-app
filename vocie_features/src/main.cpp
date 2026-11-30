// Command-line front end: ekstraktor_glosu file.wav [...] [--json out] [--csv out] [options]. See usage().
#include <cmath>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <set>
#include <string>
#include <vector>

#include "audio_io.hpp"
#include "dsp.hpp"
#include "ekstraktor.hpp"

#ifdef _WIN32
#include <windows.h>
#endif

static void usage() {
    std::cerr << "Uzycie: ekstraktor_glosu nagranie.wav [...] [opcje]\n"
                 "  --json PLIK             wynik JSON (wiele nagran: tablica)\n"
                 "  --csv PLIK              tabela: wiersz = nagranie x samogloska\n"
                 "  --wszystkie-warianty    cechy kazdego wariantu filtracji\n"
                 "  --bez-odszumiania       bez wariantu z odejmowaniem widmowym\n"
                 "  --snr-odszumiania DB    prog SNR dla odszumiania (domyslnie 50)\n"
                 "  --hp HZ                 staly filtr gornoprzepustowy\n"
                 "  --tylko-segmentacja     tylko segmentacja i rozpoznanie\n"
                 "  --waga-formantow W      waga modelu formantowego (domyslnie 0.5)\n"
                 "  --cisza                 bez komunikatow na stderr\n";
}

int main(int argc, char** argv) {
#ifdef _WIN32
    SetConsoleOutputCP(CP_UTF8);
#endif
    std::vector<std::string> files;
    std::string json_path, csv_path;
    Opcje op;
    bool quiet = false, dump_mfcc = false;
    for (int i = 1; i < argc; ++i) {
        const std::string a = argv[i];
        if (a == "--json" && i + 1 < argc) json_path = argv[++i];
        else if (a == "--csv" && i + 1 < argc) csv_path = argv[++i];
        else if (a == "--wszystkie-warianty") op.wszystkie_warianty = true;
        else if (a == "--bez-odszumiania") op.odszumianie = false;
        else if (a == "--hp" && i + 1 < argc) op.hp_fc = std::stod(argv[++i]);
        else if (a == "--snr-odszumiania" && i + 1 < argc) op.snr_odszumiania = std::stod(argv[++i]);
        else if (a == "--cisza") quiet = true;
        else if (a == "--zrzut-mfcc") dump_mfcc = true;
        else if (a == "--tylko-segmentacja") op.tylko_segmentacja = true;
        else if (a == "--waga-formantow" && i + 1 < argc) op.rozpoznawanie.formant_weight = std::stod(argv[++i]);
        else if (a == "-h" || a == "--help") { usage(); return 0; }
        else if (!a.empty() && a[0] == '-') { std::cerr << "nieznana opcja: " << a << "\n"; usage(); return 2; }
        else files.push_back(a);
    }
    if (files.empty()) { usage(); return 2; }
    if (dump_mfcc) {  // mean MFCC c1..c12, used to check the Python replica in narzedzia/
        for (const auto& f : files) {
            Audio au = load_audio(f);
            dsp::remove_dc(au.x);
            const auto y = dsp::filtfilt(dsp::butter_highpass(4, 50.0, au.fs), au.x);
            const auto M = dsp::mfcc(y, au.fs, 12, 40, 8000.0, 0.025, 0.01);
            std::cout << f;
            for (int q = 1; q <= 12; ++q) {
                double m = 0;
                for (const auto& r : M) m += r[q];
                std::cout << "," << m / M.size();
            }
            std::cout << "\n";
        }
        return 0;
    }

    try {
        PraatBridge praat;
        std::vector<WynikNagrania> wyniki;
        int errors = 0;
        for (const auto& f : files) {
            try {
                if (!quiet) std::cerr << "[analiza] " << f << "\n";
                wyniki.push_back(analizuj(f, praat, op));
                if (!quiet)
                    for (const auto& o : wyniki.back().ostrzezenia) std::cerr << "  ostrzezenie: " << o << "\n";
            } catch (const std::exception& e) {
                ++errors;
                std::cerr << "  BLAD (" << f << "): " << e.what() << "\n";
            }
        }
        std::string js;
        if (wyniki.size() == 1) js = do_json(wyniki[0]);
        else {
            js = "[\n";
            for (size_t i = 0; i < wyniki.size(); ++i) js += (i ? ",\n" : "") + do_json(wyniki[i]);
            js += "]\n";
        }
        if (!json_path.empty()) std::ofstream(json_path, std::ios::binary) << js;
        else if (csv_path.empty()) std::cout << js;

        if (!csv_path.empty()) {
            std::set<std::string> cols;
            for (const auto& w : wyniki)
                for (const auto& [v, r] : w.samogloski)
                    for (const auto& [k, _] : r.cechy) cols.insert(k);
            std::ofstream c(csv_path, std::ios::binary);
            c << "plik,samogloska,od_s,do_s,pewnosc_rozpoznania,wariant,snr_db";
            for (const auto& k : cols) c << "," << k;
            c << "\n";
            for (const auto& w : wyniki)
                for (const auto& [v, r] : w.samogloski) {
                    c << "\"" << w.plik << "\"," << v << "," << r.od_s << "," << r.do_s << ","
                      << r.pewnosc_rozpoznania << "," << r.wybrany_wariant << "," << w.snr_db;
                    for (const auto& k : cols) {
                        c << ",";
                        auto it = r.cechy.find(k);
                        if (it != r.cechy.end() && std::isfinite(it->second)) c << it->second;
                    }
                    c << "\n";
                }
        }
        return errors ? 1 : 0;
    } catch (const std::exception& e) {
        std::cerr << "BLAD: " << e.what() << "\n";
        return 1;
    }
}
