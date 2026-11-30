#include "praat_bridge.hpp"

#include <algorithm>
#include <cmath>
#include <complex>
#include <limits>
#include <mutex>
#include <vector>

#include "dsp.hpp"

#include "Formant.h"
#include "Harmonicity.h"
#include "Intensity.h"
#include "Ltas.h"
#include "Matrix.h"
#include "Pitch.h"
#include "Pitch_to_PointProcess.h"
#include "PointProcess.h"
#include "PowerCepstrogram.h"
#include "Sound.h"
#include "Sound_to_Formant.h"
#include "Sound_to_Harmonicity.h"
#include "Sound_to_Intensity.h"
#include "Sound_to_Pitch.h"
#include "VoiceAnalysis.h"
#include "praat.h"

// Parameters mirror the Praat commands previously called through parselmouth
// (praat_bridge_python.cpp), so both backends give the same numbers.

namespace {

const double NaN = std::numeric_limits<double>::quiet_NaN();
constexpr double PI = 3.14159265358979323846;

double fin(double v) { return std::isfinite(v) ? v : NaN; }

template <class F>
double safe(F&& f) {
    try {
        return fin(f());
    } catch (MelderError) {
        Melder_clearError();
        return NaN;
    }
}

autoSound make_sound(const std::vector<double>& x, double fs) {
    const integer n = integer(x.size());
    autoSound s = Sound_create(1, 0.0, n / fs, n, 1.0 / fs, 0.5 / fs);
    const double m = n ? dsp::mean(x) : 0.0;
    for (integer i = 1; i <= n; ++i) s->z[1][i] = x[size_t(i - 1)] - m;
    return s;
}

autoPitch to_pitch_cc(Sound s, double floor, double octave_cost, double ceiling) {
    return Sound_to_Pitch_cc(s, 0.0, floor, 1.0, 15, false, 0.03, 0.45, octave_cost, 0.35, 0.14, ceiling);
}

std::vector<double> voiced_f0(Pitch p, std::vector<double>* times = nullptr) {
    std::vector<double> f;
    for (integer i = 1; i <= p->nx; ++i) {
        const double v = p->frames[i].candidates[1].frequency;
        if (v > 0 && v < p->ceiling) {
            f.push_back(v);
            if (times) times->push_back(Sampled_indexToX(p, i));
        }
    }
    return f;
}

double pct(std::vector<double> v, double p) { return dsp::percentile(std::move(v), p); }

struct TwoPass {
    autoPitch pitch;
    double floor = NaN, ceiling = NaN;
};

// First pass with a higher octave cost sets a speaker-specific range (robust to subharmonics),
// second pass is standard Praat inside [0.75 * Q15, 1.5 * Q85].
TwoPass pitch_two_pass(Sound s) {
    TwoPass r;
    try {
        autoPitch p1 = to_pitch_cc(s, 60, 0.05, 700);
        auto f = voiced_f0(p1.get());
        if (f.size() < 5) return r;
        r.floor = std::max(50.0, 0.75 * pct(f, 15));
        r.ceiling = std::min(900.0, 1.5 * pct(f, 85));
        r.pitch = to_pitch_cc(s, r.floor, 0.01, r.ceiling);
    } catch (MelderError) {
        Melder_clearError();
        r.pitch.reset();
    }
    return r;
}

void add_formants(Sound s, Pitch pitch, double f0, int n, Cechy& out) {
    const double ceiling = (f0 >= 160) ? 5500.0 : 5000.0;
    try {
        autoFormant fm = Sound_to_Formant_burg(s, 0.0, 5.0, ceiling, 0.025, 50.0);
        std::vector<double> t;
        if (pitch) voiced_f0(pitch, &t);
        if (t.size() < 5) {  // no F0: sample the whole segment
            t.clear();
            const double dur = s->xmax - s->xmin;
            const int k = std::max(5, int(dur / 0.01));
            for (int i = 0; i < k; ++i) t.push_back(0.05 + (dur - 0.1) * i / std::max(1, k - 1));
        }
        for (int k = 1; k <= n; ++k) {
            std::vector<double> v, b;
            for (size_t i = 0; i < t.size(); i += 2) {
                const double fv = Formant_getValueAtTime(fm.get(), k, t[i], kFormant_unit::HERTZ);
                const double bv = Formant_getBandwidthAtTime(fm.get(), k, t[i], kFormant_unit::HERTZ);
                if (std::isfinite(fv)) v.push_back(fv);
                if (std::isfinite(bv)) b.push_back(bv);
            }
            out["F" + std::to_string(k)] = v.empty() ? NaN : dsp::median(v);
            out["B" + std::to_string(k)] = b.empty() ? NaN : dsp::median(b);
        }
    } catch (MelderError) {
        Melder_clearError();
    }
}

// H1-H2, H1-H4, H1-A1, H1-A3 from an averaged spectrum (Hann window of ~8 periods, 50% overlap).
void add_harmonics(const std::vector<double>& y, double fs, double f0, double F1, double F3, Cechy& out) {
    const int nper = int(std::pow(2.0, std::ceil(std::log2(8 * fs / f0))));
    if (int(y.size()) < nper) return;
    std::vector<double> w(nper), P(nper / 2 + 1, 0.0);
    for (int i = 0; i < nper; ++i) w[i] = 0.5 - 0.5 * std::cos(2 * PI * i / (nper - 1));
    std::vector<std::complex<double>> buf(nper);
    int frames = 0;
    for (size_t s = 0; s + nper <= y.size(); s += nper / 2) {
        for (int i = 0; i < nper; ++i) buf[i] = y[s + i] * w[i];
        dsp::fft(buf);
        for (int i = 0; i <= nper / 2; ++i) P[i] += std::norm(buf[i]);
        ++frames;
    }
    auto peak = [&](double lo, double hi) {
        double m = -std::numeric_limits<double>::infinity();
        for (int i = 0; i <= nper / 2; ++i) {
            const double f = i * fs / nper;
            if (f >= lo && f <= hi) m = std::max(m, 10 * std::log10(P[i] / frames + 1e-20));
        }
        return std::isfinite(m) ? m : NaN;
    };
    auto h = [&](int n) { return peak(n * f0 * 0.9, n * f0 * 1.1); };
    const double h1 = h(1);
    out["h1_h2_db"] = h1 - h(2);
    out["h1_h4_db"] = h1 - h(4);
    if (std::isfinite(F1)) out["h1_a1_db"] = h1 - peak(F1 * 0.85, F1 * 1.15);
    if (std::isfinite(F3)) out["h1_a3_db"] = h1 - peak(F3 * 0.9, F3 * 1.1);
}

// Entropy of F0 deviations (semitones) from a 9-frame moving average, 30 bins over +-3 st.
double pitch_period_entropy(const std::vector<double>& st) {
    const int n = int(st.size());
    int hist[30] = {0}, total = 0;
    for (int i = 0; i < n; ++i) {
        double trend = 0;
        for (int j = i - 4; j <= i + 4; ++j) trend += st[std::clamp(j, 0, n - 1)];
        const double r = st[i] - trend / 9;
        if (r >= -3 && r <= 3) {
            ++hist[std::min(29, int((r + 3) / 6 * 30))];
            ++total;
        }
    }
    double e = 0;
    for (int c : hist)
        if (c) {
            const double p = double(c) / total;
            e -= p * std::log2(p);
        }
    return e / std::log2(30.0);
}

void add_f0_stats(const std::vector<double>& fv, Cechy& o) {
    const double med = dsp::median(fv);
    std::vector<double> st(fv.size());
    for (size_t i = 0; i < fv.size(); ++i) st[i] = 12 * std::log2(fv[i] / med);
    o["f0_srednia_hz"] = dsp::mean(fv);
    o["f0_mediana_hz"] = med;
    o["f0_min_hz"] = *std::min_element(fv.begin(), fv.end());
    o["f0_max_hz"] = *std::max_element(fv.begin(), fv.end());
    o["f0_sd_hz"] = dsp::stdev(fv);
    o["f0_sd_st"] = dsp::stdev(st);
    o["f0_zakres_st"] = 12 * std::log2(pct(fv, 95) / pct(fv, 5));
    if (fv.size() >= 20) o["ppe"] = pitch_period_entropy(st);
}

// Share of period pairs passing Praat's 1.3 ratio test (q_okresy) and the octave-jump rate (q_oktawy).
void add_quality(const std::vector<double>& fv, Pitch pitch, PointProcess pp, double floor, double ceil, Cechy& o) {
    o["q_dzwiecznosc"] = double(fv.size()) / pitch->nx;
    int jumps = 0;
    for (size_t i = 1; i < fv.size(); ++i)
        if (std::fabs(12 * std::log2(fv[i] / fv[i - 1])) > 4) ++jumps;
    o["q_oktawy"] = fv.size() > 1 ? 1.0 - double(jumps) / (fv.size() - 1) : 1.0;

    std::vector<double> T;
    for (integer i = 2; i <= pp->nt; ++i) T.push_back(pp->t[i] - pp->t[i - 1]);
    auto in_range = [&](double t) { return t > 1 / ceil / 1.25 && t < 1 / floor * 1.25; };
    if (T.size() > 2) {
        int good = 0, nT = 0;
        double sumT = 0;
        for (size_t i = 0; i + 1 < T.size(); ++i) {
            const double r = std::max(T[i], T[i + 1]) / std::min(T[i], T[i + 1]);
            if (r <= 1.3 && in_range(T[i]) && in_range(T[i + 1])) ++good;
        }
        for (double t : T)
            if (in_range(t)) { sumT += t; ++nT; }
        o["q_okresy"] = double(good) / (T.size() - 1);
        o["liczba_okresow"] = double(T.size());
        o["okres_sredni_ms"] = nT ? sumT / nT * 1000 : NaN;
    } else {
        o["q_okresy"] = 0.0;
    }
    o["q_jakosc"] = o["q_dzwiecznosc"] * o["q_okresy"] * o["q_oktawy"];
}

void add_perturbation(PointProcess pp, Sound s, Cechy& o) {
    const double t0 = 0, t1 = 0, pmin = 0.0001, pmax = 0.02, pf = 1.3, af = 1.6;
    o["jitter_local_%"] = safe([&] { return PointProcess_getJitter_local(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["jitter_local_abs_us"] = safe([&] { return PointProcess_getJitter_local_absolute(pp, t0, t1, pmin, pmax, pf); }) * 1e6;
    o["jitter_rap_%"] = safe([&] { return PointProcess_getJitter_rap(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["jitter_ppq5_%"] = safe([&] { return PointProcess_getJitter_ppq5(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["jitter_ddp_%"] = safe([&] { return PointProcess_getJitter_ddp(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["shimmer_local_%"] = safe([&] { return PointProcess_Sound_getShimmer_local(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
    o["shimmer_local_db"] = safe([&] { return PointProcess_Sound_getShimmer_local_dB(pp, s, t0, t1, pmin, pmax, pf, af); });
    o["shimmer_apq3_%"] = safe([&] { return PointProcess_Sound_getShimmer_apq3(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
    o["shimmer_apq5_%"] = safe([&] { return PointProcess_Sound_getShimmer_apq5(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
    o["shimmer_apq11_%"] = safe([&] { return PointProcess_Sound_getShimmer_apq11(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
    o["shimmer_dda_%"] = safe([&] { return PointProcess_Sound_getShimmer_dda(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
}

// The voicing and harmonicity lines of Praat's voice report.
void add_voice_report(Sound s, Pitch pitch, PointProcess pp, double floor, double ceil, Cechy& o) {
    try {
        const double tmin = s->xmin, tmax = s->xmax;
        const MelderFraction uv = Pitch_getFractionOfLocallyUnvoicedFrames(pitch, tmin, tmax, ceil, 0.03, 0.45);
        const MelderCountAndFraction br = PointProcess_getCountAndFractionOfVoiceBreaks(pp, tmin, tmax, 1.25 / floor);
        o["frakcja_bezdzw_%"] = fin(uv.get()) * 100;
        o["liczba_przerw"] = double(br.count);
        o["przerwy_fonacji_%"] = fin(br.getFraction()) * 100;
        o["autokorelacja_srednia"] = fin(Pitch_getMeanStrength(pitch, tmin, tmax, Pitch_STRENGTH_UNIT_AUTOCORRELATION));
        o["nhr"] = fin(Pitch_getMeanStrength(pitch, tmin, tmax, Pitch_STRENGTH_UNIT_NOISE_HARMONICS_RATIO));
    } catch (MelderError) {
        Melder_clearError();
    }
}

void add_hnr(Sound s, double floor, Cechy& o) {
    auto mean_voiced = [](Harmonicity h) {
        double sum = 0;
        int n = 0;
        for (integer i = 1; i <= h->nx; ++i)
            if (h->z[1][i] > -199) { sum += h->z[1][i]; ++n; }
        return n ? sum / n : NaN;
    };
    o["hnr_cc_db"] = safe([&] { auto h = Sound_to_Harmonicity_cc(s, 0.01, floor, 0.1, 4.5); return mean_voiced(h.get()); });
    o["hnr_ac_db"] = safe([&] { auto h = Sound_to_Harmonicity_ac(s, 0.01, floor, 0.1, 4.5); return mean_voiced(h.get()); });
}

void add_spectral(Sound s, double fs, Cechy& o) {
    o["cpps_db"] = safe([&] {
        autoPowerCepstrogram pc = Sound_to_PowerCepstrogram(s, 60, 0.002, 5000, 50);
        return PowerCepstrogram_getCPPS(pc.get(), false, 0.01, 0.001, 60, 330, 0.05, kVector_peakInterpolation::PARABOLIC,
                                        0.001, 0.0, kCepstrumTrendType::LINEAR, kCepstrumTrendFit::ROBUST_FAST);
    });

    const double nyq = fs / 2, hi = std::min(10000.0, nyq), mid = std::min(5000.0, nyq);
    try {
        autoLtas ltas = Sound_to_Ltas(s, 1.0);
        Ltas L = ltas.get();
        auto mean_energy = [&](double a, double b) {
            return safe([&] { return Sampled_getMean_standardUnit(L, a, b, 0, 1, false); });
        };
        auto max_db = [&](double a, double b) {
            return safe([&] { return Vector_getMaximum(L, a, b, kVector_peakInterpolation::NONE); });
        };
        o["ltas_slope_db"] = safe([&] { return Ltas_getSlope(L, 0, 1000, 1000, hi, 1); });
        o["ltas_tilt_db"] = safe([&] {
            autoLtas trend = Ltas_computeTrendLine(L, 1, hi);
            return Ltas_getSlope(trend.get(), 0, 1000, 1000, hi, 1);
        });
        o["ltas_hi_lo_db"] = mean_energy(4000, hi) - mean_energy(0, 4000);
        o["alpha_ratio_db"] = mean_energy(1000, mid) - mean_energy(50, 1000);
        o["hammarberg_db"] = max_db(0, 2000) - max_db(2000, mid);
    } catch (MelderError) {
        Melder_clearError();
    }

    o["gne"] = safe([&] {
        autoMatrix g = Sound_to_Harmonicity_GNE(s, 500, std::min(4500.0, nyq - 100), 1000, 80);
        double mn = NaN, mx = NaN;
        Matrix_getWindowExtrema(g.get(), 0, 0, 0, 0, &mn, &mx);
        return mx;
    });
}

void add_intensity(Sound s, double floor, Cechy& o) {
    try {
        autoIntensity it = Sound_to_Intensity(s, floor, 0.0, true);
        o["intensywnosc_wzgl_db"] = safe([&] { return Sampled_getMean_standardUnit(it.get(), 0, 0, 0, 1, true); });
        o["intensywnosc_sd_db"] = safe([&] { return Vector_getStandardDeviation(it.get(), 0, 0, 1); });
    } catch (MelderError) {
        Melder_clearError();
    }
}

std::once_flag g_init;

}  // namespace

PraatBridge::PraatBridge() {
    std::call_once(g_init, [] { praatlib_init(); });
}

PraatBridge::~PraatBridge() = default;

Cechy PraatBridge::formants(const std::vector<double>& x, double fs) {
    Cechy out;
    autoSound s = make_sound(x, fs);
    TwoPass tp = pitch_two_pass(s.get());
    double f0 = NaN;
    if (tp.pitch) {
        auto f = voiced_f0(tp.pitch.get());
        if (!f.empty()) f0 = dsp::median(f);
    }
    add_formants(s.get(), tp.pitch.get(), f0, 3, out);
    out["ok"] = 1.0;
    if (std::isfinite(f0)) out["f0"] = f0;
    return out;
}

Cechy PraatBridge::features(const std::vector<double>& x, double fs) {
    Cechy o;
    o["czas_s"] = x.size() / fs;
    autoSound snd = make_sound(x, fs);
    Sound s = snd.get();
    TwoPass tp = pitch_two_pass(s);
    const auto fv = tp.pitch ? voiced_f0(tp.pitch.get()) : std::vector<double>{};
    if (fv.empty()) {
        o["ok"] = 0.0;
        return o;
    }
    Pitch pitch = tp.pitch.get();
    const double floor = tp.floor, ceil = tp.ceiling, med = dsp::median(fv);
    add_f0_stats(fv, o);
    o["pitch_floor_hz"] = floor;
    o["pitch_ceiling_hz"] = ceil;

    autoPointProcess ppo;
    try {
        ppo = Sound_Pitch_to_PointProcess_cc(s, pitch);
    } catch (MelderError) {
        Melder_clearError();
        o["ok"] = 0.0;
        return o;
    }
    PointProcess pp = ppo.get();
    add_quality(fv, pitch, pp, floor, ceil, o);
    add_perturbation(pp, s, o);
    add_voice_report(s, pitch, pp, floor, ceil, o);
    add_hnr(s, floor, o);
    add_spectral(s, fs, o);
    add_intensity(s, floor, o);

    Cechy fm;
    add_formants(s, pitch, med, 4, fm);
    o.insert(fm.begin(), fm.end());
    auto formant = [&](const char* k) { auto it = fm.find(k); return it != fm.end() ? it->second : NaN; };
    const double F1 = formant("F1"), F3 = formant("F3"), F4 = formant("F4");
    if (std::isfinite(F4) && std::isfinite(F1)) o["dyspersja_formantow_hz"] = (F4 - F1) / 3;

    std::vector<double> y(x.size());
    const double m = dsp::mean(x);
    for (size_t i = 0; i < x.size(); ++i) y[i] = x[i] - m;
    add_harmonics(y, fs, med, F1, F3, o);
    o["ok"] = 1.0;
    return o;
}
