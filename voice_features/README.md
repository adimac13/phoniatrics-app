# Voice feature extractor

Native module that takes a WAV recording of sustained /a/, /i/, /u/ (any order) and returns acoustic
features per vowel as JSON. Praat 6.1.38 is compiled in; no Python at runtime.

## Pipeline

1. Segmentation of sustained phonation (energy + periodicity, handles vowels without pauses).
2. Vowel identification: channel-normalised MFCC model + VTLN formant model.
3. Filter variants: none, high-pass, mains-hum notch, spectral subtraction. The most reliable one is
   reported per vowel (`wariant`, `powod_wyboru`).
4. Features: Praat (jitter, shimmer, HNR, CPPS, GNE, LTAS, formants, H1-H2, voice breaks, ...),
   MFCC/spectral stats, and the in-house perturbation algorithm (`wlasny_*`).

## Setup

```
git submodule update --init --recursive
```

## Build

Desktop (CLI):
```
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build
build/ekstraktor_glosu recording.wav --json out.json
```

Android: `libglos.so` is built by default when `ANDROID` is set. In the app's `build.gradle(.kts)`:
```kotlin
android {
    ndkVersion = "28.2.13676358"
    defaultConfig { externalNativeBuild { cmake { arguments += listOf("-DANDROID_STL=c++_shared") } } }
    externalNativeBuild { cmake { path = file("<path>/CMakeLists.txt"); version = "3.22.1" } }
}
```

## Flutter usage

Add `ffi: ^2.1.0` to `pubspec.yaml` and import `package:phoniatrics_app/glos_ffi.dart` (`lib/glos_ffi.dart`).
```dart
final result = await GlosFfi.analizujPlik('/path/recording.wav');
if (result.containsKey('blad')) { /* error */ }
final features = result['samogloski']['a']['cechy'];  // Map<String, num?>
```
Analysis takes a few seconds and runs in a background isolate.

## C API

```c
char* glos_analizuj_plik(const char* wav_path, const char* options);
char* glos_analizuj_probki(const float* samples, int n, int sample_rate, const char* options);
void  glos_zwolnij(char* json);
```
Options: `"key=value;..."` with `wszystkie_warianty`, `odszumianie`, `hp`, `snr_odszumiania`,
`tylko_segmentacja`.

## Recording tips

WAV, 44.1/48 kHz, quiet room, phone 15-30 cm from the mouth, each vowel held for 2+ s,
system noise suppression/AGC off if possible.

## License

GPL-3.0 (Praat and Parselmouth are GPL-3.0).
