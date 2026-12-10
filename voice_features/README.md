# Voice Features (`glos`)

Native C++17 library for validating voice recordings, extracting acoustic parameters and generating Mel spectrograms. Praat 6.1.38 is compiled directly into the library through the Parselmouth submodule so no Python runtime is required on target devices.

## Processing Pipeline

1. **Preprocessing**: Loads a WAV file, removes DC offset and applies a 4th-order 50 Hz Butterworth high-pass filter.
2. **Segmentation**: Detects sustained phonation segments and estimates SNR and background noise floor.
3. **Vowel validation**: Extracts formants (F1-F3) on the longest sustained segment and verifies whether the sustained vowel `/a/` is present.
4. **Feature extraction**:
   - **Praat 6.1.38 (`src/praat_native.cpp`)**: Two-pass cross-correlation pitch estimation (mean/min/max F0), jitter (local %, local absolute us, RAP %, PPQ5 %), shimmer (local %, local dB, APQ11 %), HNR (cc), CPPS, formants F1-F4 and bandwidths B1-B4.
   - **C++ DSP (`src/dsp.cpp`)**: MFCC 1-13 (mean and standard deviation) and RGBA Mel spectrogram generation.

## Setup

Initialize the Parselmouth/Praat git submodule before building:

```bash
git submodule update --init --recursive
```

## Building

### Shared library for Flutter (`dart:ffi`)

The `EKSTRAKTOR_FFI` option is enabled automatically for Android and iOS builds. On desktop platforms, enable it explicitly:

```bash
cmake -S voice_features -B build/glos -DEKSTRAKTOR_FFI=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build/glos --config Release --target glos
```

- **Android**: Built via `externalNativeBuild` in `android/app/build.gradle.kts` as `libglos.so`.
- **iOS**: Built as `glos.framework` (see `build_ios_framework.sh`).
- **Windows / Linux**: Built as `glos.dll` / `libglos.so`.

## C API (`src/glos_ffi.cpp`)


```c
char*    glos_sprawdz_nagranie(const char* wav_path, const char* options);
char*    glos_analizuj_plik(const char* wav_path, const char* options);
uint8_t* glos_spektrogram(const char* wav_path, int* out_w, int* out_h);
void     glos_zwolnij(char* json);
void     glos_zwolnij_bufor(uint8_t* buf);
```

- `glos_sprawdz_nagranie`: Validates recording duration, clipping, SNR and `/a/` vowel presence, caching the preprocessed audio for the next call.
- `glos_analizuj_plik`: Extracts all acoustic parameters and returns them as JSON under `samogloski["a"]["cechy"]`.
- `glos_spektrogram`: Renders an RGBA Mel spectrogram buffer and writes its width and height to `out_w` and `out_h`.

## Flutter Usage

Dart bindings are provided in `lib/features/voice_test/analysis/glos_ffi.dart` and execute in background isolates:

```dart
final check = await GlosFfi.checkRecording('/path/to/recording.wav');
final result = await GlosFfi.analyzeFile('/path/to/recording.wav');
final features = GlosFfi.extractFeatures(result);
final spectrogram = await GlosFfi.spectrogram('/path/to/recording.wav');
```

## Recording Guidelines

- Format: Mono WAV (16 kHz or higher)
- Environment: Quiet room, microphone 15-30 cm from the mouth
- Phonation: Sustained vowel `/a/` held steadily for at least 1-2 seconds without clipping

## License

GPL-3.0 (Praat and Parselmouth are licensed under GPL-3.0).
