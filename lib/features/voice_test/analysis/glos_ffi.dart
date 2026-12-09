/// FFI bindings to the native `glos` library for recording validation,
/// acoustic feature extraction and spectrogram generation.
library;

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';

/// Native signature for path-based analysis functions returning a JSON string.
typedef _AnalyzeNative = Pointer<Utf8> Function(Pointer<Utf8> path, Pointer<Utf8> options);
/// Native signature for freeing a JSON string allocated by the `glos` library.
typedef _FreeNative = Void Function(Pointer<Utf8> json);
/// Dart signature for freeing a JSON string allocated by the `glos` library.
typedef _Free = void Function(Pointer<Utf8> json);
/// Native signature for generating an RGBA spectrogram buffer and its dimensions.
typedef _SpectrogramNative = Pointer<Uint8> Function(
  Pointer<Utf8> path,
  Pointer<Int32> outW,
  Pointer<Int32> outH,
);
/// Native signature for freeing a byte buffer allocated by the `glos` library.
typedef _FreeBufNative = Void Function(Pointer<Uint8> buf);
/// Dart signature for freeing a byte buffer allocated by the `glos` library.
typedef _FreeBuf = void Function(Pointer<Uint8> buf);

/// Raw RGBA pixel buffer and dimensions of a generated voice spectrogram.
class SpectrogramRgba {
  final Uint8List rgba;
  final int width;
  final int height;

  /// Creates a spectrogram image from [rgba] pixel bytes, [width] and [height].
  const SpectrogramRgba(this.rgba, this.width, this.height);
}


/// Static FFI wrapper around the native `glos` voice-analysis library.
class GlosFfi {
  /// Opens the platform-specific native `glos` dynamic library.
  static DynamicLibrary _open() {
    if (Platform.isAndroid || Platform.isLinux) return DynamicLibrary.open('libglos.so');
    if (Platform.isWindows) return DynamicLibrary.open('glos.dll');
    if (Platform.isIOS) {
      try {
        return DynamicLibrary.open('glos.framework/glos');
      } on ArgumentError {
        return DynamicLibrary.process();
      }
    }
    if (Platform.isMacOS) return DynamicLibrary.process();
    throw UnsupportedError('Unsupported platform');
  }

  /// Invokes the native function [fnName] with [path] and [options],
  /// returning the raw JSON response and freeing native memory.
  static String _callPathFn(
    String fnName,
    String path, {
    String options = '',
  }) {
    final lib = _open();
    final fn = lib.lookupFunction<_AnalyzeNative, _AnalyzeNative>(fnName);
    final free = lib.lookupFunction<_FreeNative, _Free>('glos_zwolnij');
    final p = path.toNativeUtf8();
    final o = options.toNativeUtf8();
    try {
      final result = fn(p, o);
      final json = result.toDartString();
      free(result);
      return json;
    } finally {
      malloc.free(p);
      malloc.free(o);
    }
  }

  /// Synchronously validates the recording at [path] with optional [options],
  /// returning the raw JSON output from `glos_sprawdz_nagranie`.
  static String checkRecordingSync(
    String path, {
    String options = '',
  }) {
    return _callPathFn(
      'glos_sprawdz_nagranie',
      path,
      options: options,
    );
  }

  /// Optional test hook overriding [checkRecording] without calling FFI.
  static Future<Map<String, dynamic>> Function(String path, String options)?
      checkRecordingTestOverride;

  /// Optional test hook overriding [analyzeFile] without calling FFI.
  static Future<Map<String, dynamic>> Function(String path, String options)?
      analyzeFileTestOverride;

  /// Validates the recording at [path] in a background isolate and returns
  /// the decoded JSON result map.
  static Future<Map<String, dynamic>> checkRecording(
    String path, {
    String options = '',
  }) async {
    if (checkRecordingTestOverride != null) {
      return checkRecordingTestOverride!(path, options);
    }
    final json = await Isolate.run(
      () => checkRecordingSync(path, options: options),
    );
    return jsonDecode(json) as Map<String, dynamic>;
  }

  /// Synchronously analyzes the recording at [path] with optional [options],
  /// returning the raw JSON output from `glos_analizuj_plik`.
  static String analyzeFileSync(
    String path, {
    String options = '',
  }) {
    return _callPathFn(
      'glos_analizuj_plik',
      path,
      options: options,
    );
  }

  /// Analyzes the recording at [path] in a background isolate and returns
  /// the decoded JSON result map.
  static Future<Map<String, dynamic>> analyzeFile(
    String path, {
    String options = '',
  }) async {
    if (analyzeFileTestOverride != null) {
      return analyzeFileTestOverride!(path, options);
    }
    final json = await Isolate.run(
      () => analyzeFileSync(path, options: options),
    );
    return jsonDecode(json) as Map<String, dynamic>;
  }

  /// Synchronously computes an RGBA spectrogram for the audio file at [path],
  /// returning `null` if generation fails.
  static SpectrogramRgba? spectrogramSync(String path) {
    final lib = _open();
    final fn = lib.lookupFunction<_SpectrogramNative, _SpectrogramNative>('glos_spektrogram');
    final freeBuf = lib.lookupFunction<_FreeBufNative, _FreeBuf>('glos_zwolnij_bufor');
    final p = path.toNativeUtf8();
    final wPtr = calloc<Int32>();
    final hPtr = calloc<Int32>();
    try {
      final ptr = fn(p, wPtr, hPtr);
      if (ptr == nullptr) return null;
      final w = wPtr.value;
      final h = hPtr.value;
      try {
        if (w <= 0 || h <= 0) return null;
        final rgba = Uint8List.fromList(ptr.asTypedList(w * h * 4));
        return SpectrogramRgba(rgba, w, h);
      } finally {
        freeBuf(ptr);
      }
    } finally {
      malloc.free(p);
      calloc.free(wPtr);
      calloc.free(hPtr);
    }
  }

  /// Computes an RGBA spectrogram for the audio file at [path] in a
  /// background isolate, returning `null` if generation fails.
  static Future<SpectrogramRgba?> spectrogram(String path) {
    return Isolate.run(() => spectrogramSync(path));
  }

  /// Extracts numeric acoustic feature values for the first detected vowel
  /// from [analysisResult] or returns `null` if unavailable.
  static Map<String, double?>? extractFeatures(Map<String, dynamic> analysisResult) {
    final vowels = analysisResult['samogloski'];
    if (vowels is! Map || vowels.isEmpty) return null;
    final firstVowel = vowels.values.first;
    if (firstVowel is! Map) return null;
    final rawFeatures = firstVowel['cechy'];
    if (rawFeatures is! Map) return null;
    return {
      for (final entry in rawFeatures.entries)
        entry.key.toString(): (entry.value as num?)?.toDouble(),
    };
  }
}
