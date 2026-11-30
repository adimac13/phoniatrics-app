#pragma once
#include <string>
#include <vector>

struct Audio {
    std::vector<double> x;  // mono, [-1, 1]
    double fs = 0;
    int channels = 0;
    int bits = 0;
    bool clipped = false;
    double clip_fraction = 0;
};

/// Reads a WAV file (PCM 8/16/24/32-bit or float). Other formats go through ffmpeg (desktop only).
Audio load_audio(const std::string& path);
