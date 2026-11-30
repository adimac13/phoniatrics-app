#pragma once
#include <vector>

#include "dsp.hpp"

struct Segment {
    size_t full_start = 0, full_end = 0;  // whole voiced run, samples
    size_t start = 0, end = 0;            // stable part used for analysis
    double f0_median = 0;
    double nacf_mean = 0;
    double level_db = 0;
    bool split_from_longer = false;
};

struct SegmentationResult {
    std::vector<Segment> segments;
    std::vector<bool> noise_frames;
    double hop_s = 0.01;
    double noise_floor_db = 0, peak_db = 0;
    double snr_db = 0;
    dsp::FrameTrack track;
    std::vector<dsp::Vec> mfcc;
};

struct SegmentationOptions {
    double min_dur_s = 0.25;
    double max_gap_s = 0.08;
    double voicing_thr = 0.45;
    double aperiodic_min_db = 15;  // keep aperiodic frames this far above the noise floor
    double split_min_s = 1.0;
    double split_thr = 8.0;        // MFCC mean distance [dB] that marks a vowel change
    double edge_trim = 0.10;
};

/// Finds sustained phonation segments (vowel candidates).
SegmentationResult segment_vowels(const dsp::Vec& x, double fs, const SegmentationOptions& opt = {});

/// Splits segment `idx` at the largest spectral change if it exceeds `min_dist_db`.
bool split_segment(SegmentationResult& res, size_t idx, double fs, size_t n_samples, double min_dist_db,
                   const SegmentationOptions& opt = {});
