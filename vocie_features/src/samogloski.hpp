#pragma once
#include <array>
#include <string>
#include <vector>

struct VowelCandidate {
    double F1 = 0, F2 = 0, F3 = 0, f0 = 0;
    double duration_s = 0, periodicity = 0;
    std::array<double, 12> cep{};  // mean MFCC c1..c12
    bool has_cep = false;
};

struct VowelAssignment {
    std::array<int, 3> index{-1, -1, -1};  // candidate index for a, i, u; -1 if missing
    std::array<double, 3> confidence{0, 0, 0};
    double vtln_k = 1.0;
    double posterior = 0;
    std::string method;
    static constexpr const char* names[3] = {"a", "i", "u"};
};

struct VowelOptions {
    double formant_weight = 0.5;
};

/// Labels candidates as /a/, /i/, /u/ regardless of order. Uses a channel-normalised MFCC model
/// (model_samoglosek.hpp) plus a VTLN-normalised F1/F2 model; formants only when < 3 candidates.
VowelAssignment assign_vowels(const std::vector<VowelCandidate>& c, const VowelOptions& opt = {});

double vowel_loglik(const VowelCandidate& c, int v, double k);
