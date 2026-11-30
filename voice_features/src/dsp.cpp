#include "dsp.hpp"

#include <algorithm>
#include <cmath>
#include <numeric>
#include <stdexcept>

namespace dsp {

static const double PI = 3.14159265358979323846;

int next_pow2(int n) {
    int p = 1;
    while (p < n) p <<= 1;
    return p;
}

void fft(std::vector<std::complex<double>>& a, bool inverse) {
    const size_t n = a.size();
    if (n == 0 || (n & (n - 1))) throw std::runtime_error("fft: rozmiar nie jest potega 2");
    for (size_t i = 1, j = 0; i < n; ++i) {
        size_t bit = n >> 1;
        for (; j & bit; bit >>= 1) j ^= bit;
        j ^= bit;
        if (i < j) std::swap(a[i], a[j]);
    }
    for (size_t len = 2; len <= n; len <<= 1) {
        const double ang = 2 * PI / double(len) * (inverse ? 1 : -1);
        const std::complex<double> wl(std::cos(ang), std::sin(ang));
        for (size_t i = 0; i < n; i += len) {
            std::complex<double> w(1);
            for (size_t k = 0; k < len / 2; ++k) {
                auto u = a[i + k], v = a[i + k + len / 2] * w;
                a[i + k] = u + v;
                a[i + k + len / 2] = u - v;
                w *= wl;
            }
        }
    }
    if (inverse)
        for (auto& v : a) v /= double(n);
}

static Biquad rbj(double fc, double q, double fs, int type) {  // RBJ cookbook; type: 0 LP, 1 HP, 2 notch
    const double w0 = 2 * PI * fc / fs, c = std::cos(w0), alpha = std::sin(w0) / (2 * q);
    double b0, b1, b2;
    if (type == 0) { b0 = (1 - c) / 2; b1 = 1 - c; b2 = (1 - c) / 2; }
    else if (type == 1) { b0 = (1 + c) / 2; b1 = -(1 + c); b2 = (1 + c) / 2; }
    else { b0 = 1; b1 = -2 * c; b2 = 1; }
    const double a0 = 1 + alpha;
    return {b0 / a0, b1 / a0, b2 / a0, -2 * c / a0, (1 - alpha) / a0};
}

static std::vector<Biquad> butter(int order, double fc, double fs, int type) {
    if (order % 2) throw std::runtime_error("butter: rzad musi byc parzysty");
    std::vector<Biquad> s;
    for (int k = 1; k <= order / 2; ++k) {
        const double q = 1.0 / (2 * std::cos(PI * (2 * k - 1) / (2.0 * order)));
        s.push_back(rbj(fc, q, fs, type));
    }
    return s;
}

std::vector<Biquad> butter_highpass(int order, double fc, double fs) { return butter(order, fc, fs, 1); }
Biquad notch(double f0, double q, double fs) { return rbj(f0, q, fs, 2); }

static void run_sos(const std::vector<Biquad>& sos, Vec& x) {
    for (const auto& b : sos) {
        double z1 = 0, z2 = 0;
        for (auto& v : x) {
            const double y = b.b0 * v + z1;
            z1 = b.b1 * v - b.a1 * y + z2;
            z2 = b.b2 * v - b.a2 * y;
            v = y;
        }
    }
}

Vec filtfilt(const std::vector<Biquad>& sos, const Vec& x) {
    const size_t n = x.size();
    if (n < 4) return x;
    const size_t pad = std::min<size_t>(n - 1, 8192);
    Vec e(n + 2 * pad);
    for (size_t i = 0; i < pad; ++i) e[i] = 2 * x[0] - x[pad - i];
    std::copy(x.begin(), x.end(), e.begin() + pad);
    for (size_t i = 0; i < pad; ++i) e[pad + n + i] = 2 * x[n - 1] - x[n - 2 - i];
    run_sos(sos, e);
    std::reverse(e.begin(), e.end());
    run_sos(sos, e);
    std::reverse(e.begin(), e.end());
    return Vec(e.begin() + pad, e.begin() + pad + n);
}

void remove_dc(Vec& x) {
    if (x.empty()) return;
    const double m = mean(x);
    for (auto& v : x) v -= m;
}

static Vec noise_psd(const Vec& x, double fs, const std::vector<bool>& noise, double hop_s, int nfft,
                     int& n_frames) {
    const int hop = nfft / 4;
    Vec w(nfft), psd(nfft / 2 + 1, 0.0);
    for (int i = 0; i < nfft; ++i) w[i] = 0.5 - 0.5 * std::cos(2 * PI * i / nfft);
    n_frames = 0;
    std::vector<std::complex<double>> buf(nfft);
    for (size_t s = 0; s + nfft <= x.size(); s += hop) {
        const double tc = (s + nfft / 2.0) / fs;
        const size_t a = size_t(std::max(0.0, (tc - 0.5 * nfft / fs) / hop_s));
        const size_t b = std::min(noise.size(), size_t((tc + 0.5 * nfft / fs) / hop_s) + 1);
        if (a >= b) continue;
        bool all = true;
        for (size_t k = a; k < b; ++k) all = all && noise[k];
        if (!all) continue;
        for (int i = 0; i < nfft; ++i) buf[i] = x[s + i] * w[i];
        fft(buf);
        for (int i = 0; i <= nfft / 2; ++i) psd[i] += std::norm(buf[i]);
        ++n_frames;
    }
    if (n_frames)
        for (auto& v : psd) v /= n_frames;
    return psd;
}

double detect_hum(const Vec& x, double fs, const std::vector<bool>& noise_frames, double hop_s) {
    const int nfft = next_pow2(int(0.5 * fs));
    int nf = 0;
    Vec psd = noise_psd(x, fs, noise_frames, hop_s, nfft, nf);
    if (nf < 2) return 0.0;
    const double df = fs / nfft;
    auto level = [&](double f) {
        const int i = int(std::round(f / df));
        double m = 0;
        for (int k = std::max(0, i - 1); k <= i + 1; ++k) m = std::max(m, psd[k]);
        return 10 * std::log10(m + 1e-30);
    };
    auto background = [&](double f) {
        Vec v;
        for (double g = f - 15; g <= f + 15; g += df)
            if (std::fabs(g - f) > 4 && g > 0) v.push_back(10 * std::log10(psd[int(std::round(g / df))] + 1e-30));
        return median(v);
    };
    double best = 0, best_f = 0;
    for (double f : {50.0, 60.0}) {
        double prom = 0;
        for (int h = 1; h <= 3; ++h) prom += level(h * f) - background(h * f);
        prom /= 3;
        if (prom > best) { best = prom; best_f = f; }
    }
    return best > 10.0 ? best_f : 0.0;
}

Vec remove_hum(const Vec& x, double fs, double hum_f0, double max_f) {
    std::vector<Biquad> sos;
    for (double f = hum_f0; f <= max_f && f < fs / 2; f += hum_f0) sos.push_back(notch(f, 30.0, fs));
    return filtfilt(sos, x);
}

Vec spectral_subtraction(const Vec& x, double fs, const std::vector<bool>& noise_frames, double hop_s,
                         double alpha, double floor_gain, double min_noise_s) {
    const int nfft = next_pow2(int(0.032 * fs)), hop = nfft / 4;
    int nf = 0;
    Vec npsd = noise_psd(x, fs, noise_frames, hop_s, nfft, nf);
    if (nf * hop / fs < min_noise_s) return {};
    Vec w(nfft);
    for (int i = 0; i < nfft; ++i) w[i] = 0.5 - 0.5 * std::cos(2 * PI * i / nfft);
    const size_t n = x.size();
    Vec xp(n + 2 * nfft, 0.0), y(n + 2 * nfft, 0.0), norm(n + 2 * nfft, 0.0);
    std::copy(x.begin(), x.end(), xp.begin() + nfft);
    std::vector<std::complex<double>> buf(nfft);
    for (size_t s = 0; s + nfft <= xp.size(); s += hop) {
        for (int i = 0; i < nfft; ++i) buf[i] = xp[s + i] * w[i];
        fft(buf);
        for (int i = 0; i < nfft; ++i) {
            const int k = i <= nfft / 2 ? i : nfft - i;
            const double p = std::norm(buf[i]);
            const double g2 = p > 0 ? std::max(1.0 - alpha * npsd[k] / p, floor_gain * floor_gain) : 1.0;
            buf[i] *= std::sqrt(g2);
        }
        fft(buf, true);
        for (int i = 0; i < nfft; ++i) {
            y[s + i] += buf[i].real() * w[i];
            norm[s + i] += w[i] * w[i];
        }
    }
    Vec out(n);
    for (size_t i = 0; i < n; ++i) out[i] = norm[i + nfft] > 1e-9 ? y[i + nfft] / norm[i + nfft] : 0.0;
    return out;
}

FrameTrack frame_track(const Vec& x, double fs, double hop_s, double fmin, double fmax, double voicing_thr) {
    FrameTrack t;
    t.hop_s = hop_s;
    const int win = int(0.04 * fs), hop = std::max(1, int(hop_s * fs));
    const int nfft = next_pow2(2 * win);
    Vec w(win);
    for (int i = 0; i < win; ++i) w[i] = 0.5 - 0.5 * std::cos(2 * PI * (i + 0.5) / win);
    // window autocorrelation for Boersma's correction
    std::vector<std::complex<double>> wb(nfft, 0.0);
    for (int i = 0; i < win; ++i) wb[i] = w[i];
    fft(wb);
    for (auto& v : wb) v = std::norm(v);
    fft(wb, true);
    const double rw0 = wb[0].real();
    const int lag_lo = std::max(2, int(fs / fmax)), lag_hi = std::min(win - 2, int(fs / fmin));
    const size_t n_frames = x.size() >= size_t(win) ? (x.size() - win) / hop + 1 : 0;
    std::vector<std::complex<double>> buf(nfft);
    // pad the front so that frame i is centred at i * hop_s
    const int lead = win / 2 / hop;
    for (int i = 0; i < lead; ++i) { t.rms_db.push_back(-200); t.nacf.push_back(0); t.f0.push_back(0); }
    for (size_t f = 0; f < n_frames; ++f) {
        const size_t s = f * hop;
        double m = 0;
        for (int i = 0; i < win; ++i) m += x[s + i];
        m /= win;
        double e = 0;
        for (int i = 0; i < win; ++i) {
            const double v = x[s + i] - m;
            e += v * v;
            buf[i] = v * w[i];
        }
        for (int i = win; i < nfft; ++i) buf[i] = 0.0;
        t.rms_db.push_back(10 * std::log10(e / win + 1e-20));
        fft(buf);
        for (auto& v : buf) v = std::norm(v);
        fft(buf, true);
        const double r0 = buf[0].real();
        double best = 0;
        int bl = 0;
        if (r0 > 1e-20) {
            // shortest lag within 90% of the best peak, so subharmonics do not win
            std::vector<std::pair<int, double>> peaks;
            for (int l = lag_lo; l <= lag_hi; ++l) {
                if (buf[l].real() >= buf[l - 1].real() && buf[l].real() >= buf[l + 1].real()) {
                    const double r = buf[l].real() / r0 / std::max(wb[l].real() / rw0, 1e-3);
                    peaks.push_back({l, r});
                    best = std::max(best, r);
                }
            }
            for (const auto& [l, r] : peaks)
                if (r >= 0.9 * best) { bl = l; best = r; break; }
        }
        double f0 = 0;
        if (bl > 0) {
            const double a = buf[bl - 1].real(), b = buf[bl].real(), c = buf[bl + 1].real();
            const double d = a - 2 * b + c;
            const double lag = bl + (d != 0 ? 0.5 * (a - c) / d : 0.0);
            f0 = fs / lag;
        }
        best = std::min(best, 1.0);
        t.nacf.push_back(best);
        t.f0.push_back(best >= voicing_thr ? f0 : 0.0);
    }
    return t;
}

static double hz2mel(double f) { return 2595.0 * std::log10(1.0 + f / 700.0); }
static double mel2hz(double m) { return 700.0 * (std::pow(10.0, m / 2595.0) - 1.0); }

std::vector<Vec> mfcc(const Vec& x, double fs, int n_mfcc, int n_mels, double fmax, double win_s, double hop_s) {
    const int win = int(win_s * fs), hop = int(hop_s * fs), nfft = next_pow2(win);
    fmax = std::min(fmax, fs / 2);
    std::vector<Vec> fb(n_mels, Vec(nfft / 2 + 1, 0.0));
    const double mlo = hz2mel(0), mhi = hz2mel(fmax);
    Vec edges(n_mels + 2);
    for (int i = 0; i < n_mels + 2; ++i) edges[i] = mel2hz(mlo + (mhi - mlo) * i / (n_mels + 1));
    for (int m = 0; m < n_mels; ++m)
        for (int k = 0; k <= nfft / 2; ++k) {
            const double f = k * fs / nfft;
            double v = 0;
            if (f > edges[m] && f <= edges[m + 1]) v = (f - edges[m]) / (edges[m + 1] - edges[m]);
            else if (f > edges[m + 1] && f < edges[m + 2]) v = (edges[m + 2] - f) / (edges[m + 2] - edges[m + 1]);
            fb[m][k] = v;
        }
    Vec w(win);
    for (int i = 0; i < win; ++i) w[i] = 0.54 - 0.46 * std::cos(2 * PI * i / (win - 1));
    std::vector<Vec> out;
    std::vector<std::complex<double>> buf(nfft);
    Vec logm(n_mels);
    for (size_t s = 0; s + win <= x.size(); s += hop) {
        for (int i = 0; i < nfft; ++i) buf[i] = i < win ? x[s + i] * w[i] : 0.0;
        fft(buf);
        for (int m = 0; m < n_mels; ++m) {
            double e = 0;
            for (int k = 0; k <= nfft / 2; ++k) e += fb[m][k] * std::norm(buf[k]);
            logm[m] = 10 * std::log10(std::max(e, 1e-12));
        }
        Vec c(n_mfcc + 1);
        for (int q = 0; q <= n_mfcc; ++q) {
            double acc = 0;
            for (int m = 0; m < n_mels; ++m) acc += logm[m] * std::cos(PI * q * (m + 0.5) / n_mels);
            c[q] = acc * std::sqrt((q == 0 ? 1.0 : 2.0) / n_mels);
        }
        out.push_back(c);
    }
    return out;
}

MelSpectrogram mel_spectrogram_rgba(const Vec& x, double fs, int n_mels, double fmax, double win_s, double hop_s,
                                    double top_db) {
    MelSpectrogram img;
    if (x.empty() || fs <= 0 || n_mels <= 0) return img;
    const int win = std::clamp(int(std::round(win_s * fs)), 64, int(x.size()));
    const int hop = std::max(1, int(std::round(hop_s * fs)));
    const int nfft = next_pow2(win);
    const int n_bins = nfft / 2 + 1;
    if (int(x.size()) < win) return img;
    const int n_frames = int((x.size() - win) / hop + 1);
    if (n_frames <= 0) return img;

    fmax = std::min(fmax, fs / 2.0);
    const double mlo = hz2mel(0.0), mhi = hz2mel(fmax);
    Vec edges(n_mels + 2);
    for (int i = 0; i < n_mels + 2; ++i) edges[i] = mel2hz(mlo + (mhi - mlo) * i / (n_mels + 1));

    std::vector<Vec> fb(n_mels, Vec(n_bins, 0.0));
    std::vector<int> b_start(n_mels, n_bins), b_end(n_mels, -1);
    for (int m = 0; m < n_mels; ++m) {
        for (int k = 0; k < n_bins; ++k) {
            const double f = k * fs / nfft;
            double v = 0.0;
            if (f > edges[m] && f <= edges[m + 1]) v = (f - edges[m]) / (edges[m + 1] - edges[m]);
            else if (f > edges[m + 1] && f < edges[m + 2]) v = (edges[m + 2] - f) / (edges[m + 2] - edges[m + 1]);
            if (v > 0.0) {
                fb[m][k] = v;
                b_start[m] = std::min(b_start[m], k);
                b_end[m] = std::max(b_end[m], k);
            }
        }
    }

    Vec w(win);
    for (int i = 0; i < win; ++i) w[i] = 0.5 - 0.5 * std::cos(2.0 * PI * i / (win - 1));

    std::vector<std::complex<double>> buf(nfft);
    Vec power(n_bins), mel_db(size_t(n_frames) * n_mels);
    double max_db = -1e9;

    for (int t = 0; t < n_frames; ++t) {
        const size_t s = size_t(t) * hop;
        for (int i = 0; i < win; ++i) buf[i] = x[s + i] * w[i];
        for (int i = win; i < nfft; ++i) buf[i] = 0.0;
        fft(buf);
        for (int k = 0; k < n_bins; ++k) power[k] = std::norm(buf[k]);
        for (int m = 0; m < n_mels; ++m) {
            double e = 0.0;
            for (int k = b_start[m]; k <= b_end[m]; ++k) e += fb[m][k] * power[k];
            const double db = 10.0 * std::log10(std::max(e, 1e-12));
            mel_db[size_t(t) * n_mels + m] = db;
            if (db > max_db) max_db = db;
        }
    }

    static constexpr int PALETTE[6][3] = {
        {0, 0, 4}, {59, 15, 112}, {140, 41, 129}, {222, 73, 104}, {254, 159, 109}, {252, 253, 191},
    };
    const double min_db = max_db - top_db;
    img.width = n_frames;
    img.height = n_mels;
    img.rgba.resize(size_t(n_frames) * n_mels * 4);

    for (int m = 0; m < n_mels; ++m) {
        const int y = n_mels - 1 - m;
        for (int t = 0; t < n_frames; ++t) {
            const double norm = std::clamp((mel_db[size_t(t) * n_mels + m] - min_db) / top_db, 0.0, 1.0);
            const double scaled = norm * 5.0;
            const int i = std::clamp(int(scaled), 0, 4);
            const double fr = scaled - i;
            const size_t off = (size_t(y) * n_frames + t) * 4;
            img.rgba[off + 0] = uint8_t(std::round(PALETTE[i][0] + (PALETTE[i + 1][0] - PALETTE[i][0]) * fr));
            img.rgba[off + 1] = uint8_t(std::round(PALETTE[i][1] + (PALETTE[i + 1][1] - PALETTE[i][1]) * fr));
            img.rgba[off + 2] = uint8_t(std::round(PALETTE[i][2] + (PALETTE[i + 1][2] - PALETTE[i][2]) * fr));
            img.rgba[off + 3] = 255;
        }
    }
    return img;
}

double median(Vec v) { return percentile(std::move(v), 50.0); }

double percentile(Vec v, double p) {
    if (v.empty()) return NAN;
    std::sort(v.begin(), v.end());
    const double pos = p / 100.0 * (v.size() - 1);
    const size_t i = size_t(pos);
    const double fr = pos - i;
    return i + 1 < v.size() ? v[i] * (1 - fr) + v[i + 1] * fr : v[i];
}

double mean(const Vec& v) {
    return v.empty() ? NAN : std::accumulate(v.begin(), v.end(), 0.0) / v.size();
}

double stdev(const Vec& v) {
    if (v.size() < 2) return NAN;
    const double m = mean(v);
    double s = 0;
    for (double a : v) s += (a - m) * (a - m);
    return std::sqrt(s / v.size());
}

}  // namespace dsp
