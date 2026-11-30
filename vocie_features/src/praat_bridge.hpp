#pragma once
#include <map>
#include <string>
#include <vector>

using Cechy = std::map<std::string, double>;

/// Praat measurements. Implemented natively in praat_native.cpp; praat_bridge_python.cpp is an
/// optional parselmouth backend used for validation on desktop.
class PraatBridge {
public:
    PraatBridge();
    ~PraatBridge();
    PraatBridge(const PraatBridge&) = delete;
    PraatBridge& operator=(const PraatBridge&) = delete;

    /// Median F1-F3 and F0, for vowel identification.
    Cechy formants(const std::vector<double>& x, double fs);
    /// Full feature set plus measurement quality (q_*).
    Cechy features(const std::vector<double>& x, double fs);

private:
    Cechy call(const char* fn, const std::vector<double>& x, double fs);
    void* module_ = nullptr;
};
