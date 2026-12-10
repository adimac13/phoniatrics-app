# Phoniatrics App

Cross-platform Flutter application for preliminary voice assessment, acoustic analysis and vocal rehabilitation.

## Features

- **Voice test**: Records a sustained `/a/` vowel (16 kHz mono WAV), validates recording quality, renders a Mel spectrogram and runs two analysis modes:
  - **Basic analysis**: Extracts 46 acoustic parameters (jitter, shimmer, HNR, CPPS, F0, formants F1-F4, bandwidths B1-B4 and MFCC 1-13) through the native `glos` C++/Praat library, computes a weighted 0-100 voice parameters score and checks values against reference ranges.
  - **Advanced analysis**: Combines basic acoustic analysis with an on-device ONNX 1D CNN classifier (`assets/ai_models/cnn_fold0.onnx`) using dual-threshold uncertainty gating.
  - **PDF report**: Exports test results and parameter values to a PDF document.
- **Vocal exercises**: Guided breathing, vocal, articulation and relaxation exercises with demonstration videos and completion tracking.
- **Prevention and history**: Tracks completed exercises and voice parameter score history on a calendar, with configurable daily reminder notifications.
- **Voice-care assistant**: Chat interface connected to a local RAG backend backed by Qdrant and Ollama.
- **Accessibility**: Supports Polish and English interfaces, customizable theme colors and standard/simplified display modes.

## Project Structure

```text
.
├── lib/                    # Flutter application source code
│   ├── app/                # Routing, theme, settings and notifications
│   ├── features/           # Home, voice_test, exercises, prevention, chat, information, settings
│   └── shared/             # Reusable UI widgets
├── assets/
│   ├── ai_models/          # Bundled ONNX models (cnn_fold0.onnx)
│   ├── google_fonts/       # Poppins font family
│   └── videos/             # Exercise demonstration videos
├── voice_features/         # Native C++ acoustic feature extractor (Praat 6.1.38 + dart:ffi)
├── llm_server/             # RAG backend (Python FastAPI service, Qdrant storage, PDF resources)
└── test/                   # Flutter widget and integration tests
```

## Requirements

- Flutter SDK (Dart SDK `^3.13.3`)
- CMake and a C++17 toolchain (Android NDK / Xcode / MSVC) for building the native `voice_features` library
- Optional: Python 3.11+, Docker (Qdrant) and Ollama if running the local chat backend

## Installing on a Smartphone (Releases)

Prebuilt packages are available on the repository **Releases** page.

### Android

1. Download the `.apk` file from **Releases** directly onto your Android device.
2. Open the downloaded file, allow installation from unknown sources if prompted and confirm **Install**.

### iOS (via Sideloadly)

Because the app is not distributed through the App Store, installing the `.ipa` file on iOS requires sideloading:

1. Download the `.ipa` file from **Releases** onto a Windows or macOS computer.
2. Install [Sideloadly](https://sideloadly.io/) on your computer. On Windows also install **iTunes** and **iCloud** using the standalone installers from Apple's website (not the Microsoft Store versions).
3. Connect your iPhone to the computer with a USB cable and tap **Trust** on the phone when prompted.
4. Open Sideloadly, verify that your iPhone is detected, drag the `.ipa` file into the IPA field, enter your Apple ID and click **Start** (complete the Apple ID password and two-factor authentication prompt if asked).
5. Once installation finishes, open **Settings -> General -> VPN & Device Management** on the iPhone, select your Apple ID profile and tap **Trust**.
6. On iOS 16 or newer, enable **Developer Mode** in **Settings -> Privacy & Security -> Developer Mode** and restart the phone when prompted.
7. Note: Apps signed with a free Apple ID expire after 7 days and must be re-signed via Sideloadly (Sideloadly can also refresh them automatically over Wi-Fi while running on your computer).

## Getting Started (Building from Source)

1. Clone the repository and initialize submodules (required for Praat sources):

```bash
git submodule update --init --recursive
```

2. Install Flutter dependencies:

```bash
flutter pub get
```

3. Run the application:

```bash
flutter run
```

4. Run the test suite:

```bash
flutter test
```

## Submodule Documentation

- Native acoustic analysis library: [voice_features/README.md](voice_features/README.md)
- Python RAG and FastAPI chat server: [llm_server/python/README.md](llm_server/python/README.md)

## Disclaimer and Media Notice

- **Generated media**: Exercise demonstration videos included in `assets/videos/` were generated using the **Gemini Omni 1.2 Flash** model.
- **Not a medical application**: This project is strictly a simple demonstrator created for educational and engineering purposes. It is not a medical device or medical application and must not be used for clinical diagnosis or as a substitute for consultation with a qualified physician or phoniatrist.
