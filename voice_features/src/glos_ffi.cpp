// C API for dart:ffi and other FFI consumers. Returned strings are JSON and must be released
// with glos_zwolnij(). Options: "key=value;..." (odszumianie, hp, snr_odszumiania,
// tylko_segmentacja, jedna_samogloska). Calls are serialised because Praat is not thread-safe.
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "audio_io.hpp"
#include "dsp.hpp"
#include "ekstraktor.hpp"

#if defined(_WIN32)
#define GLOS_API extern "C" __declspec(dllexport)
#else
#define GLOS_API extern "C" __attribute__((visibility("default"))) __attribute__((used))
#endif

namespace {
std::mutex g_mutex;
std::unique_ptr<PraatBridge> g_praat;
GlosCache g_cache;

Opcje parse_options(const char* c) {
    Opcje op;
    const std::string s = c ? c : "";
    size_t p = 0;
    while (p < s.size()) {
        size_t e = s.find(';', p);
        if (e == std::string::npos) e = s.size();
        const std::string kv = s.substr(p, e - p);
        const size_t eq = kv.find('=');
        if (eq != std::string::npos) {
            const std::string k = kv.substr(0, eq), v = kv.substr(eq + 1);
            if (k == "odszumianie") op.odszumianie = v != "0";
            else if (k == "hp") op.hp_fc = std::atof(v.c_str());
            else if (k == "snr_odszumiania") op.snr_odszumiania = std::atof(v.c_str());
            else if (k == "tylko_segmentacja") op.tylko_segmentacja = (v == "1" || v == "true");
            else if (k == "jedna_samogloska") op.jedna_samogloska = (v == "1" || v == "true");
        }
        p = e + 1;
    }
    return op;
}

char* dup(const std::string& s) {
    char* r = static_cast<char*>(std::malloc(s.size() + 1));
    if (r) std::memcpy(r, s.c_str(), s.size() + 1);
    return r;
}

std::string error_json(const std::string& msg) {
    std::string e;
    for (char c : msg) e += (c == '"' || c == '\\') ? ' ' : c;
    return "{\"blad\": \"" + e + "\"}";
}

template <class F>
char* run_str(F&& f) {
    std::lock_guard<std::mutex> lock(g_mutex);
    try {
        if (!g_praat) g_praat = std::make_unique<PraatBridge>();
        return dup(f(*g_praat));
    } catch (const std::exception& e) {
        return dup(error_json(e.what()));
    } catch (...) {
        return dup(error_json("nieznany blad analizy"));
    }
}
}  // namespace

GLOS_API char* glos_sprawdz_nagranie(const char* sciezka, const char* opcje) {
    const std::string path = sciezka ? sciezka : "";
    return run_str([&](PraatBridge& p) {
        g_cache = GlosCache{};
        sprawdz_nagranie(path, p, parse_options(opcje), g_cache);
        return do_json_sprawdz(g_cache);
    });
}

GLOS_API char* glos_analizuj_plik(const char* sciezka, const char* opcje) {
    const std::string path = sciezka ? sciezka : "";
    return run_str([&](PraatBridge& p) {
        return do_json(analizuj(path, p, parse_options(opcje), &g_cache));
    });
}

GLOS_API uint8_t* glos_spektrogram(const char* sciezka, int* out_w, int* out_h) {
    if (out_w) *out_w = 0;
    if (out_h) *out_h = 0;
    const std::string path = sciezka ? sciezka : "";
    std::lock_guard<std::mutex> lock(g_mutex);
    try {
        dsp::MelSpectrogram img;
        if (g_cache.valid && !path.empty() && g_cache.wav_path == path && !g_cache.x.empty()) {
            if (g_cache.ma_segment && g_cache.start < g_cache.end && g_cache.end <= g_cache.x.size()) {
                dsp::Vec y(g_cache.x.begin() + g_cache.start, g_cache.x.begin() + g_cache.end);
                img = dsp::mel_spectrogram_rgba(y, g_cache.fs);
            } else {
                img = dsp::mel_spectrogram_rgba(g_cache.x, g_cache.fs);
            }
        } else {
            Audio au = load_audio(path);
            dsp::remove_dc(au.x);
            img = dsp::mel_spectrogram_rgba(au.x, au.fs);
        }
        if (img.rgba.empty() || img.width <= 0 || img.height <= 0) return nullptr;
        uint8_t* buf = static_cast<uint8_t*>(std::malloc(img.rgba.size()));
        if (!buf) return nullptr;
        std::memcpy(buf, img.rgba.data(), img.rgba.size());
        if (out_w) *out_w = img.width;
        if (out_h) *out_h = img.height;
        return buf;
    } catch (...) {
        return nullptr;
    }
}

GLOS_API void glos_zwolnij(char* json) { std::free(json); }

GLOS_API void glos_zwolnij_bufor(uint8_t* buf) { std::free(buf); }
