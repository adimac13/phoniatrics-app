#include "perturbacja.hpp"

#include <algorithm>
#include <cmath>
#include <complex>
#include <optional>

using dsp::Vec;

namespace perturbacja {

static double parabola(const Vec& v, int i) {
    if (i <= 0 || i >= int(v.size()) - 1) return double(i);
    const double a = v[i - 1], b = v[i], c = v[i + 1], d = a - 2 * b + c;
    return i + (d != 0 ? 0.5 * (a - c) / d : 0.0);
}

Vec find_pulses(const Vec& y, double T0) {
    const int n = int(y.size());
    const int half = int(0.5 * T0), rng = int(0.3 * T0), T = int(std::lround(T0));
    const int L = std::max(1, int(0.1 * T0));
    // moving average, same as np.convolve(y, ones(L) / L, 'same')
    Vec sm(n, 0.0);
    {
        Vec cs(n + 1, 0.0);
        for (int i = 0; i < n; ++i) cs[i + 1] = cs[i] + y[i];
        const int off = (L - 1) / 2;
        for (int i = 0; i < n; ++i) {
            const int j = i + off;
            const int lo = std::max(0, j - L + 1), hi = std::min(n - 1, j);
            sm[i] = hi >= lo ? (cs[hi + 1] - cs[lo]) / L : 0.0;
        }
    }
    const int margin = int(2 * T0);
    if (n - 2 * margin <= 0) return {};
    const double start = double(std::max_element(sm.begin() + margin, sm.end() - margin) - sm.begin());

    auto step = [&](double pf, int dir) -> std::optional<double> {
        const int p = int(std::lround(pf));
        const int a = p - half;
        if (a < 0 || p + half >= n) return std::nullopt;
        const int pred = p + dir * T;
        Vec cc(2 * rng + 1, -1.0);
        double tt = 0;
        for (int i = 0; i < 2 * half; ++i) tt += y[a + i] * y[a + i];
        for (int k = 0; k <= 2 * rng; ++k) {
            const int s = pred + (k - rng) - half;
            if (s < 0 || s + 2 * half > n) continue;
            double xx = 0, tx = 0;
            for (int i = 0; i < 2 * half; ++i) { xx += y[s + i] * y[s + i]; tx += y[a + i] * y[s + i]; }
            const double den = std::sqrt(tt * xx);
            if (den > 0) cc[k] = tx / den;
        }
        const int k = int(std::max_element(cc.begin(), cc.end()) - cc.begin());
        return pf + (pred - p) + (parabola(cc, k) - rng);
    };

    Vec fwd{start};
    double p = start;
    while (true) {
        auto nx = step(p, +1);
        if (!nx || *nx >= n - half) break;
        fwd.push_back(*nx);
        p = *nx;
    }
    Vec bwd;
    p = start;
    while (true) {
        auto nx = step(p, -1);
        if (!nx || *nx <= half) break;
        bwd.push_back(*nx);
        p = *nx;
    }
    std::reverse(bwd.begin(), bwd.end());
    bwd.insert(bwd.end(), fwd.begin(), fwd.end());
    return bwd;
}

static Vec peak_to_peak(const Vec& y, const Vec& pulses, double T0) {
    const int h = int(0.5 * T0);
    Vec out;
    for (double p : pulses) {
        const int a = int(p) - h, b = int(p) + h;
        if (a >= 0 && b <= int(y.size()) && b > a) {
            auto [mn, mx] = std::minmax_element(y.begin() + a, y.begin() + b);
            out.push_back(*mx - *mn);
        } else {
            out.push_back(NAN);
        }
    }
    return out;
}

// |centre - mean| over k-point windows whose pairs are all valid
static Vec windows(const Vec& x, const std::vector<bool>& ok, int k) {
    Vec r;
    for (int i = 0; i + k <= int(x.size()); ++i) {
        bool all = true;
        for (int j = i; j < i + k - 1; ++j) all = all && ok[j];
        if (!all) continue;
        double m = 0;
        for (int j = i; j < i + k; ++j) m += x[j];
        m /= k;
        r.push_back(std::fabs(x[i + k / 2] - m));
    }
    return r;
}

static double mean_or_nan(const Vec& v) { return v.empty() ? NAN : dsp::mean(v); }

static std::map<std::string, double> perturbation_from_cycles(const Vec& T, const Vec& A) {
    std::map<std::string, double> o;
    const size_t nT = T.size();
    std::vector<bool> okT(nT);
    double sT = 0;
    int cT = 0;
    for (size_t i = 0; i < nT; ++i) {
        okT[i] = T[i] > 1 / FMAX && T[i] < 1 / FMIN;
        if (okT[i]) { sT += T[i]; ++cT; }
    }
    const double mT = cT ? sT / cT : NAN;
    double sA = 0;
    int cA = 0;
    for (double a : A)
        if (!std::isnan(a)) { sA += a; ++cA; }
    const double mA = cA ? sA / cA : NAN;
    auto ratio_ok = [](double a, double b, double f) {
        const double r = std::max(a, b) / std::min(a, b);
        return r <= f;
    };
    std::vector<bool> pOK(nT ? nT - 1 : 0), aOK(A.size() ? A.size() - 1 : 0);
    Vec dT, dA, dAdb;
    int npok = 0;
    for (size_t i = 0; i + 1 < nT; ++i) {
        pOK[i] = ratio_ok(T[i + 1], T[i], PERIOD_FACTOR) && okT[i + 1] && okT[i];
        if (pOK[i]) { dT.push_back(std::fabs(T[i + 1] - T[i])); ++npok; }
    }
    for (size_t i = 0; i + 1 < A.size(); ++i) {
        aOK[i] = ratio_ok(A[i + 1], A[i], AMP_FACTOR);
        if (aOK[i]) {
            dA.push_back(std::fabs(A[i + 1] - A[i]));
            dAdb.push_back(std::fabs(20 * std::log10(A[i + 1] / A[i])));
        }
    }
    o["jitta_s"] = mean_or_nan(dT);
    o["jitt_%"] = mean_or_nan(dT) / mT * 100;
    o["rap_%"] = mean_or_nan(windows(T, pOK, 3)) / mT * 100;
    o["ppq5_%"] = mean_or_nan(windows(T, pOK, 5)) / mT * 100;
    o["shim_%"] = mean_or_nan(dA) / mA * 100;
    o["shimdB"] = mean_or_nan(dAdb);
    o["apq3_%"] = mean_or_nan(windows(A, aOK, 3)) / mA * 100;
    o["apq5_%"] = mean_or_nan(windows(A, aOK, 5)) / mA * 100;
    o["f0"] = 1 / mT;
    o["n_cykli"] = npok + 1;
    return o;
}

static Vec autocorr(const Vec& x, int nfft) {
    std::vector<std::complex<double>> b(nfft, 0.0);
    for (size_t i = 0; i < x.size(); ++i) b[i] = x[i];
    dsp::fft(b);
    for (auto& v : b) v = std::norm(v);
    dsp::fft(b, true);
    Vec r(x.size());
    for (size_t i = 0; i < x.size(); ++i) r[i] = b[i].real();
    return r;
}

double hnr_boersma(const Vec& y, double sr, double f0, double ppw, double step_s, double thr, double tol) {
    const int n = int(ppw / FMIN * sr);
    if (int(y.size()) <= n) return NAN;
    const int nfft = dsp::next_pow2(2 * n);
    Vec w(n);
    for (int i = 0; i < n; ++i) w[i] = 0.5 - 0.5 * std::cos(2 * 3.14159265358979323846 * i / (n - 1));
    Vec rw = autocorr(w, nfft);
    const double rw0 = rw[0];
    for (auto& v : rw) v /= rw0;
    const double T0 = sr / f0;
    const int lo = std::max(int(T0 * (1 - tol)), int(sr / FMAX));
    const int hi = std::min(int(T0 * (1 + tol)) + 1, int(sr / FMIN));
    Vec vals;
    const int step = std::max(1, int(step_s * sr));
    Vec x(n);
    for (int s = 0; s < int(y.size()) - n; s += step) {
        double m = 0;
        for (int i = 0; i < n; ++i) m += y[s + i];
        m /= n;
        for (int i = 0; i < n; ++i) x[i] = (y[s + i] - m) * w[i];
        Vec rx = autocorr(x, nfft);
        if (rx[0] <= 1e-12) continue;
        double rmax = -1e9;
        for (int l = lo; l < hi && l < n; ++l) rmax = std::max(rmax, rx[l] / rx[0] / std::max(rw[l], 1e-3));
        if (rmax > thr) {
            rmax = std::min(rmax, 0.99999);
            vals.push_back(10 * std::log10(rmax / (1 - rmax)));
        }
    }
    return vals.empty() ? NAN : dsp::mean(vals);
}

std::map<std::string, double> extracting_shimmer_jitter(const Vec& signal, double sr, double f0, double trim,
                                                        int min_cycles) {
    if (!(f0 > 0)) return {};
    const size_t n = signal.size();
    Vec y(signal.begin() + size_t(trim * n), signal.begin() + size_t((1 - trim) * n));
    const double T0 = sr / f0;
    Vec pulses = find_pulses(y, T0);
    Vec A = peak_to_peak(y, pulses, T0);
    Vec P2, A2;
    for (size_t i = 0; i < pulses.size(); ++i)
        if (!std::isnan(A[i])) { P2.push_back(pulses[i]); A2.push_back(A[i]); }
    if (int(P2.size()) < min_cycles) return {};
    Vec T(P2.size() - 1);
    for (size_t i = 0; i + 1 < P2.size(); ++i) T[i] = (P2[i + 1] - P2[i]) / sr;
    auto out = perturbation_from_cycles(T, A2);
    out["HNR_dB"] = hnr_boersma(y, sr, f0);
    return out;
}

}  // namespace perturbacja
