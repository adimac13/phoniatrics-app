#pragma once
#include <map>
#include <string>
#include <vector>

using Cechy = std::map<std::string, double>;

/// Praat measurements implemented natively in praat_native.cpp.
class PraatBridge {
public:
    PraatBridge();
    ~PraatBridge();
    PraatBridge(const PraatBridge&) = delete;
    PraatBridge& operator=(const PraatBridge&) = delete;

    /// Median F1-F3 and F0, for vowel identification.
    Cechy formants(const std::vector<double>& x, double fs);
    /// Trimmed feature set (F0, jitter/shimmer, CPPS, F1-F4, B1-B4).
    Cechy features(const std::vector<double>& x, double fs);
};
