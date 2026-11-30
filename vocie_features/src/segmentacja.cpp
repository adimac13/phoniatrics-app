#include "segmentacja.hpp"

#include <algorithm>
#include <cmath>
#include <functional>

using dsp::Vec;

namespace {

std::vector<std::pair<int, int>> runs(const std::vector<bool>& m) {
    std::vector<std::pair<int, int>> r;
    int s = -1;
    for (int i = 0; i <= int(m.size()); ++i) {
        const bool v = i < int(m.size()) && m[i];
        if (v && s < 0) s = i;
        if (!v && s >= 0) { r.push_back({s, i}); s = -1; }
    }
    return r;
}

std::vector<bool> median_filter(const std::vector<bool>& m, int k) {
    std::vector<bool> out(m.size());
    for (int i = 0; i < int(m.size()); ++i) {
        int c = 0, n = 0;
        for (int j = std::max(0, i - k / 2); j <= std::min(int(m.size()) - 1, i + k / 2); ++j) { c += m[j]; ++n; }
        out[i] = 2 * c > n;
    }
    return out;
}

// Split point in [a, b) maximising the RMS distance (dB) between mean MFCCs of the w frames on each side.
std::pair<int, double> best_split(const std::vector<Vec>& M, int a, int b, int w) {
    const int D = int(M[0].size());
    int best_i = -1;
    double best = 0;
    for (int k = a + w; k <= b - w; ++k) {
        double dist = 0;
        for (int d = 1; d < D; ++d) {
            double l = 0, r = 0;
            for (int i = k - w; i < k; ++i) l += M[i][d];
            for (int i = k; i < k + w; ++i) r += M[i][d];
            const double z = (l - r) / w;
            dist += z * z;
        }
        dist = std::sqrt(dist / (D - 1));
        if (dist > best) { best = dist; best_i = k; }
    }
    return {best_i, best};
}

// Trims onset/offset (> 12 dB below peak) and edge_trim, then keeps the longest run with F0 within 2 st.
Segment make_segment(const dsp::FrameTrack& tr, int a, int b, size_t n_samples, double fs,
                     const SegmentationOptions& opt, bool split) {
    Segment g;
    g.split_from_longer = split;
    g.full_start = size_t(a * tr.hop_s * fs);
    g.full_end = std::min(n_samples, size_t(b * tr.hop_s * fs));
    double mx = -1e9;
    for (int i = a; i < b; ++i) mx = std::max(mx, tr.rms_db[i]);
    int sa = a, sb = b;
    while (sa < sb && tr.rms_db[sa] < mx - 12) ++sa;
    while (sb > sa && tr.rms_db[sb - 1] < mx - 12) --sb;
    const int cut = std::max(5, int(opt.edge_trim * (sb - sa)));
    if (sb - sa > 2 * cut + 20) { sa += cut; sb -= cut; }
    Vec f;
    for (int i = sa; i < sb; ++i)
        if (tr.f0[i] > 0) f.push_back(tr.f0[i]);
    const double fm = f.empty() ? 0 : dsp::median(f);
    if (fm > 0) {
        std::vector<bool> ok(sb - sa);
        for (int i = sa; i < sb; ++i) ok[i - sa] = tr.f0[i] > 0 && std::fabs(12 * std::log2(tr.f0[i] / fm)) < 2.0;
        ok = median_filter(ok, 5);
        auto rr = runs(ok);
        if (!rr.empty()) {
            auto best = *std::max_element(rr.begin(), rr.end(), [](auto p, auto q) {
                return p.second - p.first < q.second - q.first;
            });
            if ((best.second - best.first) * tr.hop_s >= 0.3) { sb = sa + best.second; sa = sa + best.first; }
        }
    }
    g.start = size_t(sa * tr.hop_s * fs);
    g.end = std::min(n_samples, size_t(sb * tr.hop_s * fs));
    g.f0_median = fm;
    Vec nc, lvl;
    for (int i = sa; i < sb; ++i) { nc.push_back(tr.nacf[i]); lvl.push_back(tr.rms_db[i]); }
    g.nacf_mean = dsp::mean(nc);
    g.level_db = dsp::median(lvl);
    return g;
}

}  // namespace

bool split_segment(SegmentationResult& res, size_t idx, double fs, size_t n_samples, double min_dist_db,
                   const SegmentationOptions& opt) {
    if (idx >= res.segments.size() || res.mfcc.empty()) return false;
    const auto& s = res.segments[idx];
    const double hop = res.track.hop_s;
    const int a = int(s.full_start / fs / hop), b = std::min(int(s.full_end / fs / hop), int(res.mfcc.size()));
    const int w = 20, t = 5, min_len = int(opt.min_dur_s / hop);
    if (b - a < 2 * w + 10) return false;
    auto [k, dist] = best_split(res.mfcc, a, b, w);
    if (k <= 0 || dist <= min_dist_db || k - t - a < min_len || b - (k + t) < min_len) return false;
    Segment l = make_segment(res.track, a, k - t, n_samples, fs, opt, true);
    Segment r = make_segment(res.track, k + t, b, n_samples, fs, opt, true);
    res.segments[idx] = l;
    res.segments.insert(res.segments.begin() + idx + 1, r);
    return true;
}

SegmentationResult segment_vowels(const Vec& x, double fs, const SegmentationOptions& opt) {
    SegmentationResult res;
    const auto tr = dsp::frame_track(x, fs, 0.01, 60.0, 700.0, opt.voicing_thr);
    res.hop_s = tr.hop_s;
    const int N = int(tr.rms_db.size());
    Vec lv;
    for (double v : tr.rms_db)
        if (v > -190) lv.push_back(v);
    if (lv.empty()) return res;
    res.noise_floor_db = dsp::percentile(lv, 10);
    res.peak_db = dsp::percentile(lv, 99);
    const double thr = std::max(res.noise_floor_db + 8.0, res.peak_db - 30.0);

    // Loud aperiodic frames count as phonation too, otherwise rough/breathy voices get dropped.
    std::vector<bool> act(N), noise(N);
    for (int i = 0; i < N; ++i) {
        act[i] = tr.rms_db[i] > thr &&
                 (tr.nacf[i] >= opt.voicing_thr || tr.rms_db[i] > res.noise_floor_db + opt.aperiodic_min_db);
        noise[i] = tr.rms_db[i] > -190 && tr.rms_db[i] < res.noise_floor_db + 6.0 && tr.nacf[i] < opt.voicing_thr;
    }
    act = median_filter(act, 5);
    const int gap = int(opt.max_gap_s / tr.hop_s);
    auto r0 = runs(act);
    for (size_t k = 1; k < r0.size(); ++k)
        if (r0[k].first - r0[k - 1].second <= gap)
            for (int i = r0[k - 1].second; i < r0[k].first; ++i) act[i] = true;
    for (int i = 0; i < N; ++i)
        if (act[i])
            for (int j = std::max(0, i - 10); j <= std::min(N - 1, i + 10); ++j) noise[j] = false;
    res.noise_frames = noise;

    const auto M = dsp::mfcc(x, fs, 12, 40, 8000.0, 0.025, 0.01);
    const int min_len = int(opt.min_dur_s / tr.hop_s);
    std::vector<std::pair<int, int>> segs;
    std::vector<bool> was_split;
    std::function<void(int, int, bool)> add = [&](int a, int b, bool sp) {
        const int w = 30;
        const int bb = std::min(b, int(M.size()));
        if ((b - a) * tr.hop_s >= opt.split_min_s && bb - a >= 2 * w + 10) {
            auto [k, dist] = best_split(M, a, bb, w);
            if (k > 0 && dist > opt.split_thr) {
                const int t = 5;  // skip the transition
                if (k - t - a >= min_len) add(a, k - t, true);
                if (b - (k + t) >= min_len) add(k + t, b, true);
                return;
            }
        }
        segs.push_back({a, b});
        was_split.push_back(sp);
    };
    for (auto [a, b] : runs(act))
        if (b - a >= min_len) add(a, b, false);

    Vec seg_levels;
    for (size_t s = 0; s < segs.size(); ++s) {
        Segment g = make_segment(tr, segs[s].first, segs[s].second, x.size(), fs, opt, was_split[s]);
        seg_levels.push_back(g.level_db);
        res.segments.push_back(g);
    }
    if (!seg_levels.empty()) res.snr_db = dsp::median(seg_levels) - res.noise_floor_db;
    res.track = tr;
    res.mfcc = M;
    return res;
}
