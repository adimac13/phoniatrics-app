#pragma once
#include <map>
#include <string>

#include "dsp.hpp"

/// Port of perturbation.py: jitter/shimmer from waveform-matched cycles, Boersma HNR.
namespace perturbacja {

constexpr double FMIN = 75.0, FMAX = 500.0, PERIOD_FACTOR = 1.3, AMP_FACTOR = 1.6;

/// Returns an empty map when fewer than `min_cycles` cycles are found.
std::map<std::string, double> extracting_shimmer_jitter(const dsp::Vec& signal, double sr, double f0,
                                                        double trim = 0.2, int min_cycles = 30);

dsp::Vec find_pulses(const dsp::Vec& y, double T0);
double hnr_boersma(const dsp::Vec& y, double sr, double f0, double periods_per_window = 4.5,
                   double step_s = 0.01, double voicing_thr = 0.45, double tol = 0.2);

}  // namespace perturbacja
