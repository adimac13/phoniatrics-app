#pragma once

struct VowelACheck {
    bool wykryto_a = false;
    double pewnosc = 0.0;  // P(/a/) in [0, 1]
    double vtln_k = 1.0;
};

/// Checks whether measured formants (F1, F2) match the vowel /a/ using VTLN-normalised Gaussian log-likelihood.
VowelACheck detect_vowel_a(double F1, double F2);

double vowel_a_loglik(double F1, double F2, double k);
