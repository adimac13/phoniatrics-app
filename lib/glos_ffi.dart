import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'package:ffi/ffi.dart';

typedef _AnalyzeNative = Pointer<Utf8> Function(Pointer<Utf8> path, Pointer<Utf8> options);
typedef _FreeNative = Void Function(Pointer<Utf8> json);
typedef _Free = void Function(Pointer<Utf8> json);


class GlosFfi {
  static DynamicLibrary _open() {
    if (Platform.isAndroid || Platform.isLinux) return DynamicLibrary.open('libglos.so');
    if (Platform.isWindows) return DynamicLibrary.open('glos.dll');
    if (Platform.isIOS || Platform.isMacOS) return DynamicLibrary.process();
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

  static Future<Map<String, dynamic>> sprawdzNagranie(
    String path, {
    String options = 'jedna_samogloska=true',
  }) async {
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
    final json = await Isolate.run(
      () => analizujPlikSync(path, options: options),
    );
    return jsonDecode(json) as Map<String, dynamic>;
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
