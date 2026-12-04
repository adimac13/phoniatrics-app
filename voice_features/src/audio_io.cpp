#include "audio_io.hpp"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <random>
#include <stdexcept>
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace fs = std::filesystem;

static uint32_t rd32(const unsigned char* p) { return p[0] | (p[1] << 8) | (p[2] << 16) | (uint32_t(p[3]) << 24); }
static uint16_t rd16(const unsigned char* p) { return uint16_t(p[0] | (p[1] << 8)); }

static Audio read_wav(const std::string& path) {
    std::ifstream f(path, std::ios::binary);
    if (!f) throw std::runtime_error("nie mozna otworzyc pliku: " + path);
    std::vector<unsigned char> d((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
    if (d.size() < 12 || std::memcmp(d.data(), "RIFF", 4) || std::memcmp(d.data() + 8, "WAVE", 4))
        throw std::runtime_error("to nie jest plik WAV (RIFF/WAVE)");
    int fmt = 0, ch = 0, bits = 0;
    uint32_t sr = 0;
    const unsigned char* data = nullptr;
    size_t data_len = 0;
    for (size_t pos = 12; pos + 8 <= d.size();) {
        const uint32_t len = rd32(&d[pos + 4]);
        const unsigned char* c = &d[pos + 8];
        const size_t avail = std::min<size_t>(len, d.size() - pos - 8);
        if (!std::memcmp(&d[pos], "fmt ", 4) && avail >= 16) {
            fmt = rd16(c);
            ch = rd16(c + 2);
            sr = rd32(c + 4);
            bits = rd16(c + 14);
            if (fmt == 0xFFFE && avail >= 26) fmt = rd16(c + 24);
        } else if (!std::memcmp(&d[pos], "data", 4)) {
            data = c;
            data_len = avail;
        }
        pos += 8 + len + (len & 1);
    }
    if (!data || !ch || !sr) throw std::runtime_error("uszkodzony WAV (brak fmt/data)");
    if (fmt != 1 && fmt != 3) throw std::runtime_error("nieobslugiwany kodek WAV (format " + std::to_string(fmt) + ")");
    const int bps = bits / 8;
    const size_t n = data_len / (bps * ch);
    Audio a;
    a.fs = sr;
    a.channels = ch;
    a.bits = bits;
    a.x.assign(n, 0.0);
    size_t clip = 0;
    for (size_t i = 0; i < n; ++i) {
        double acc = 0;
        for (int c = 0; c < ch; ++c) {
            const unsigned char* p = data + (i * ch + c) * bps;
            double v;
            if (fmt == 3 && bits == 32) { float t; std::memcpy(&t, p, 4); v = t; }
            else if (fmt == 3 && bits == 64) { double t; std::memcpy(&t, p, 8); v = t; }
            else if (bits == 8) v = (p[0] - 128) / 128.0;
            else if (bits == 16) v = int16_t(rd16(p)) / 32768.0;
            else if (bits == 24) { int32_t t = (p[0] | (p[1] << 8) | (p[2] << 16)); if (t & 0x800000) t |= ~0xFFFFFF; v = t / 8388608.0; }
            else if (bits == 32) v = int32_t(rd32(p)) / 2147483648.0;
            else throw std::runtime_error("nieobslugiwana rozdzielczosc: " + std::to_string(bits));
            if (std::fabs(v) >= 0.999) ++clip;
            acc += v;
        }
        a.x[i] = acc / ch;
    }
    a.clip_fraction = n ? double(clip) / (n * ch) : 0;
    a.clipped = a.clip_fraction > 0.001;
    return a;
}

Audio load_audio(const std::string& path) {
    if (!fs::exists(path)) throw std::runtime_error("plik nie istnieje: " + path);
    std::string ext = fs::path(path).extension().string();
    std::transform(ext.begin(), ext.end(), ext.begin(), ::tolower);
    if (ext == ".wav" || ext == ".wave") return read_wav(path);
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    throw std::runtime_error("na urzadzeniach mobilnych obslugiwany jest tylko WAV");
#else
    std::mt19937 rng(std::random_device{}());
    const fs::path tmp = fs::temp_directory_path() / ("ekstraktor_" + std::to_string(rng()) + ".wav");
    const std::string cmd = "ffmpeg -nostdin -loglevel error -y -i \"" + path + "\" -vn -c:a pcm_f32le \"" +
                            tmp.string() + "\"";
    if (std::system(cmd.c_str()) != 0 || !fs::exists(tmp))
        throw std::runtime_error("format " + ext + " wymaga ffmpeg w PATH (albo zapisz nagranie jako WAV)");
    Audio a = read_wav(tmp.string());
    std::error_code ec;
    fs::remove(tmp, ec);
    return a;
#endif
}
