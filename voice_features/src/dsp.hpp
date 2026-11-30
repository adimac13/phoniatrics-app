#pragma once
#include <complex>
#include <cstdint>
#include <vector>

namespace dsp {

using Vec = std::vector<double>;

/// In-place radix-2 FFT; size must be a power of two. The inverse is scaled by 1/n.
void fft(std::vector<std::complex<double>>& a, bool inverse = false);
int next_pow2(int n);

struct Biquad {
    double b0, b1, b2, a1, a2;
};
std::vector<Biquad> butter_highpass(int order, double fc, double fs);
Biquad notch(double f0, double q, double fs);
/// Zero-phase filtering with odd reflection at the edges.
Vec filtfilt(const std::vector<Biquad>& sos, const Vec& x);

void remove_dc(Vec& x);

/// Mains hum frequency (50 or 60) found in silent frames, or 0.
double detect_hum(const Vec& x, double fs, const std::vector<bool>& noise_frames, double hop_s);
Vec remove_hum(const Vec& x, double fs, double hum_f0, double max_f = 400.0);

/// Wiener-style spectral subtraction with the noise spectrum taken from silent frames.
/// Returns an empty vector if there is less than `min_noise_s` of silence.
Vec spectral_subtraction(const Vec& x, double fs, const std::vector<bool>& noise_frames, double hop_s,
                         double alpha = 1.0, double floor_gain = 0.15, double min_noise_s = 0.25);

struct FrameTrack {
    double hop_s = 0.01;
    Vec rms_db;
    Vec nacf;
    Vec f0;  // 0 = unvoiced
};
/// 40 ms frames: level, normalised autocorrelation peak and F0.
FrameTrack frame_track(const Vec& x, double fs, double hop_s = 0.01, double fmin = 60.0, double fmax = 700.0,
                       double voicing_thr = 0.5);

/// Rows are frames, columns c0..c<n_mfcc> (HTK mel bank, 10*log10, orthonormal DCT-II).
std::vector<Vec> mfcc(const Vec& x, double fs, int n_mfcc = 13, int n_mels = 40, double fmax = 8000.0,
                      double win_s = 0.025, double hop_s = 0.01);

struct MelSpectrogram {
    std::vector<uint8_t> rgba;
    int width = 0;
    int height = 0;
};

/// Computes an RGBA Mel spectrogram image (width = frames, height = n_mels, low frequencies at bottom).
MelSpectrogram mel_spectrogram_rgba(const Vec& x, double fs, int n_mels = 80, double fmax = 8000.0,
                                    double win_s = 0.025, double hop_s = 0.01, double top_db = 80.0);

double median(Vec v);
double percentile(Vec v, double p);
double mean(const Vec& v);
double stdev(const Vec& v);

}  // namespace dsp
