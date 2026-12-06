#include "samogloski.hpp"

#include <cmath>
#include <limits>

namespace {
// Adult male /a/ formant prototype [Hz] and log-scale spread.
constexpr double PROTO_F1_A = 700.0;
constexpr double PROTO_F2_A = 1400.0;
constexpr double SD_F1_A = 0.20;
constexpr double SD_F2_A = 0.14;
// Competing "not /a/" log-likelihood threshold (~2.27 sigma in (ln F1, ln F2, ln k)).
constexpr double NOT_A_THRESHOLD = 1.0;
}  // namespace

double vowel_a_loglik(double F1, double F2, double k) {
    if (!std::isfinite(F1) || !std::isfinite(F2) || !(F1 > 0.0) || !(F2 > 0.0)) return -1e6;
    const double z1 = (std::log(F1 / k) - std::log(PROTO_F1_A)) / SD_F1_A;
    const double z2 = (std::log(F2 / k) - std::log(PROTO_F2_A)) / SD_F2_A;
    return -0.5 * (z1 * z1 + z2 * z2) - std::log(SD_F1_A * SD_F2_A);
}

VowelACheck detect_vowel_a(double F1, double F2) {
    VowelACheck res;
    if (!std::isfinite(F1) || !std::isfinite(F2) || !(F1 > 0.0) || !(F2 > 0.0)) return res;

    double best_s = -std::numeric_limits<double>::infinity();
    double best_k = 1.0;
    for (double k = 0.85; k <= 1.451; k += 0.02) {
        const double prior = -0.5 * std::pow(std::log(k / 1.1) / 0.15, 2);  // weak prior on k
        const double s = prior + vowel_a_loglik(F1, F2, k);
        if (s > best_s) {
            best_s = s;
            best_k = k;
        }
    }

    const double diff = best_s - NOT_A_THRESHOLD;
    const double prob = diff >= 0.0
                            ? 1.0 / (1.0 + std::exp(-diff))
                            : std::exp(diff) / (1.0 + std::exp(diff));
    res.pewnosc = prob;
    res.wykryto_a = prob > 0.5;
    res.vtln_k = best_k;
    return res;
}
