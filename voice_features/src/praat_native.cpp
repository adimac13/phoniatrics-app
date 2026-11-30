#include "praat_bridge.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <mutex>
#include <vector>

#include "dsp.hpp"

#include "Formant.h"
#include "Harmonicity.h"
#include "Pitch.h"
#include "Pitch_to_PointProcess.h"
#include "PointProcess.h"
#include "PowerCepstrogram.h"
#include "Sound.h"
#include "Sound_to_Formant.h"
#include "Sound_to_Harmonicity.h"
#include "Sound_to_Pitch.h"
#include "VoiceAnalysis.h"
#include "praat.h"

// Parameters mirror the Praat commands previously called through parselmouth
// (praat_bridge_python.cpp), so both backends give the same numbers.

namespace {

const double NaN = std::numeric_limits<double>::quiet_NaN();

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
    for (int k = 1; k <= n; ++k) {
        out["F" + std::to_string(k)] = NaN;
        out["B" + std::to_string(k)] = NaN;
    }
    const double ceiling = (std::isfinite(f0) && f0 >= 160) ? 5500.0 : 5000.0;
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

void init_perturbation_nan(Cechy& o) {
    o["jitter_local_%"] = NaN;
    o["jitter_local_abs_us"] = NaN;
    o["jitter_rap_%"] = NaN;
    o["jitter_ppq5_%"] = NaN;
    o["shimmer_local_%"] = NaN;
    o["shimmer_local_db"] = NaN;
    o["shimmer_apq11_%"] = NaN;
}

void add_perturbation(PointProcess pp, Sound s, Cechy& o) {
    const double t0 = 0, t1 = 0, pmin = 0.0001, pmax = 0.02, pf = 1.3, af = 1.6;
    o["jitter_local_%"] = safe([&] { return PointProcess_getJitter_local(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["jitter_local_abs_us"] = safe([&] { return PointProcess_getJitter_local_absolute(pp, t0, t1, pmin, pmax, pf); }) * 1e6;
    o["jitter_rap_%"] = safe([&] { return PointProcess_getJitter_rap(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["jitter_ppq5_%"] = safe([&] { return PointProcess_getJitter_ppq5(pp, t0, t1, pmin, pmax, pf); }) * 100;
    o["shimmer_local_%"] = safe([&] { return PointProcess_Sound_getShimmer_local(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
    o["shimmer_local_db"] = safe([&] { return PointProcess_Sound_getShimmer_local_dB(pp, s, t0, t1, pmin, pmax, pf, af); });
    o["shimmer_apq11_%"] = safe([&] { return PointProcess_Sound_getShimmer_apq11(pp, s, t0, t1, pmin, pmax, pf, af); }) * 100;
}

void add_hnr(Sound s, double floor, Cechy& o) {
    auto mean_voiced = [](Harmonicity h) {
        double sum = 0;
        int n = 0;
        for (integer i = 1; i <= h->nx; ++i)
            if (h->z[1][i] > -199) { sum += h->z[1][i]; ++n; }
        return n ? sum / n : NaN;
    };
    o["hnr_cc_db"] = safe([&] {
        auto h = Sound_to_Harmonicity_cc(s, 0.01, floor, 0.1, 4.5);
        return mean_voiced(h.get());
    });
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
    autoSound snd = make_sound(x, fs);
    Sound s = snd.get();
    TwoPass tp = pitch_two_pass(s);
    const auto fv = tp.pitch ? voiced_f0(tp.pitch.get()) : std::vector<double>{};
    Pitch pitch = tp.pitch.get();
    double med = NaN;

    if (!fv.empty()) {
        med = dsp::median(fv);
        o["f0_srednia_hz"] = dsp::mean(fv);
        o["f0_min_hz"] = *std::min_element(fv.begin(), fv.end());
        o["f0_max_hz"] = *std::max_element(fv.begin(), fv.end());

        autoPointProcess ppo;
        try {
            ppo = Sound_Pitch_to_PointProcess_cc(s, pitch);
        } catch (MelderError) {
            Melder_clearError();
        }
        if (ppo) {
            add_perturbation(ppo.get(), s, o);
        } else {
            init_perturbation_nan(o);
        }
        add_hnr(s, tp.floor, o);
    } else {
        o["f0_srednia_hz"] = NaN;
        o["f0_min_hz"] = NaN;
        o["f0_max_hz"] = NaN;
        init_perturbation_nan(o);
        o["hnr_cc_db"] = NaN;
    }

    o["cpps_db"] = safe([&] {
        autoPowerCepstrogram pc = Sound_to_PowerCepstrogram(s, 60, 0.002, 5000, 50);
        return PowerCepstrogram_getCPPS(pc.get(), false, 0.01, 0.001, 60, 330, 0.05, kVector_peakInterpolation::PARABOLIC,
                                        0.001, 0.0, kCepstrumTrendType::LINEAR, kCepstrumTrendFit::ROBUST_FAST);
    });

    add_formants(s, pitch, med, 4, o);
    return o;
}
