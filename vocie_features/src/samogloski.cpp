#include "samogloski.hpp"

#include <algorithm>
#include <cmath>
#include <limits>

#include "model_samoglosek.hpp"

namespace {
// Adult male formant prototypes [Hz] and log-scale spread.
constexpr double PROTO_F1[3] = {700.0, 290.0, 330.0};
constexpr double PROTO_F2[3] = {1250.0, 2200.0, 780.0};
constexpr double SD_F1[3] = {0.20, 0.22, 0.22};
constexpr double SD_F2[3] = {0.14, 0.13, 0.22};
constexpr double MISS_PENALTY = -9.0;
constexpr double DUR_WEIGHT = 1.5;

double bonus(const VowelCandidate& c) {
    return DUR_WEIGHT * std::log(std::max(0.2, c.duration_s)) + 2.0 * c.periodicity;
}

double formant_score(const std::vector<VowelCandidate>& c, const std::array<int, 3>& idx, double& best_k) {
    double bs = -std::numeric_limits<double>::infinity();
    for (double k = 0.85; k <= 1.451; k += 0.02) {
        double s = -0.5 * std::pow(std::log(k / 1.1) / 0.15, 2);  // weak prior on k
        for (int v = 0; v < 3; ++v) s += idx[v] >= 0 ? vowel_loglik(c[idx[v]], v, k) : MISS_PENALTY;
        if (s > bs) { bs = s; best_k = k; }
    }
    return bs;
}

double cep_score(const std::vector<VowelCandidate>& c, const std::array<int, 3>& idx) {
    using namespace model_samoglosek;
    double mu[D];
    for (int j = 0; j < D; ++j) mu[j] = (c[idx[0]].cep[j] + c[idx[1]].cep[j] + c[idx[2]].cep[j]) / 3.0;
    double s = 0;
    for (int v = 0; v < 3; ++v) {
        double d[D];
        for (int j = 0; j < D; ++j) d[j] = c[idx[v]].cep[j] - mu[j] - MU[v][j];
        double q = 0;
        for (int i = 0; i < D; ++i)
            for (int j = 0; j < D; ++j) q += d[i] * PREC[v][i][j] * d[j];
        s += -0.5 * q - 0.5 * LOGDET[v];
    }
    return s;
}
}  // namespace

double vowel_loglik(const VowelCandidate& c, int v, double k) {
    if (!(c.F1 > 0) || !(c.F2 > 0)) return -1e6;
    const double z1 = (std::log(c.F1 / k) - std::log(PROTO_F1[v])) / SD_F1[v];
    const double z2 = (std::log(c.F2 / k) - std::log(PROTO_F2[v])) / SD_F2[v];
    return -0.5 * (z1 * z1 + z2 * z2) - std::log(SD_F1[v] * SD_F2[v]);
}

VowelAssignment assign_vowels(const std::vector<VowelCandidate>& c, const VowelOptions& opt) {
    VowelAssignment best;
    const int n = int(c.size());
    const bool use_cep = n >= 3 && std::all_of(c.begin(), c.end(), [](const VowelCandidate& x) { return x.has_cep; });
    best.method = use_cep ? "widmo+formanty" : "formanty";
    struct Cand { std::array<int, 3> idx; double score; double k; };
    std::vector<Cand> all;
    const int lo = use_cep ? 0 : -1;  // the MFCC model needs all three vowels
    for (int ia = lo; ia < n; ++ia)
        for (int ii = lo; ii < n; ++ii)
            for (int iu = lo; iu < n; ++iu) {
                if ((ia >= 0 && (ia == ii || ia == iu)) || (ii >= 0 && ii == iu)) continue;
                const std::array<int, 3> idx{ia, ii, iu};
                double k = 1.0;
                const double fs = formant_score(c, idx, k);
                double s = use_cep ? cep_score(c, idx) + opt.formant_weight * fs : fs;
                for (int v = 0; v < 3; ++v)
                    if (idx[v] >= 0) s += bonus(c[idx[v]]);
                all.push_back({idx, s, k});
            }
    if (all.empty()) return best;
    const auto it = std::max_element(all.begin(), all.end(), [](const Cand& a, const Cand& b) { return a.score < b.score; });
    best.index = it->idx;
    best.vtln_k = it->k;
    double z = 0;
    for (const auto& a : all) z += std::exp(a.score - it->score);
    best.posterior = 1.0 / z;
    for (int v = 0; v < 3; ++v) {
        double p = 0;
        for (const auto& a : all)
            if (a.idx[v] == it->idx[v]) p += std::exp(a.score - it->score);
        best.confidence[v] = p / z;
    }
    return best;
}
