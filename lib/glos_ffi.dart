import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';

typedef _AnalyzeNative = Pointer<Utf8> Function(Pointer<Utf8> path, Pointer<Utf8> options);
typedef _FreeNative = Void Function(Pointer<Utf8> json);
typedef _Free = void Function(Pointer<Utf8> json);
typedef _SpectrogramNative = Pointer<Uint8> Function(
  Pointer<Utf8> path,
  Pointer<Int32> outW,
  Pointer<Int32> outH,
);
typedef _FreeBufNative = Void Function(Pointer<Uint8> buf);
typedef _FreeBuf = void Function(Pointer<Uint8> buf);

class SpectrogramRgba {
  final Uint8List rgba;
  final int width;
  final int height;
  const SpectrogramRgba(this.rgba, this.width, this.height);
}


class GlosFfi {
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

  static String _callPathFn(
    String fnName,
    String path, {
    String options = 'jedna_samogloska=true',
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

  static String sprawdzNagranieSync(
    String path, {
    String options = 'jedna_samogloska=true',
  }) {
    return _callPathFn(
      'glos_sprawdz_nagranie',
      path,
      options: options,
    );
  }

  static Future<Map<String, dynamic>> Function(String path, String options)?
      sprawdzNagranieTestOverride;
  static Future<Map<String, dynamic>> Function(String path, String options)?
      analizujPlikTestOverride;

  static Future<Map<String, dynamic>> sprawdzNagranie(
    String path, {
    String options = 'jedna_samogloska=true',
  }) async {
    if (sprawdzNagranieTestOverride != null) {
      return sprawdzNagranieTestOverride!(path, options);
    }
    final json = await Isolate.run(
      () => sprawdzNagranieSync(path, options: options),
    );
    return jsonDecode(json) as Map<String, dynamic>;
  }

  static String analizujPlikSync(
    String path, {
    String options = 'jedna_samogloska=true',
  }) {
    return _callPathFn(
      'glos_analizuj_plik',
      path,
      options: options,
    );
  }

  static Future<Map<String, dynamic>> analizujPlik(
    String path, {
    String options = 'jedna_samogloska=true',
  }) async {
    if (analizujPlikTestOverride != null) {
      return analizujPlikTestOverride!(path, options);
    }
    final json = await Isolate.run(
      () => analizujPlikSync(path, options: options),
    );
    return jsonDecode(json) as Map<String, dynamic>;
  }

  static SpectrogramRgba? spektrogramSync(String path) {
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

  static Future<SpectrogramRgba?> spektrogram(String path) {
    return Isolate.run(() => spektrogramSync(path));
  }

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
