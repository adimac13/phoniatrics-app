import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';

typedef _AnalyzeNative = Pointer<Utf8> Function(Pointer<Utf8> path, Pointer<Utf8> options);
typedef _FreeNative = Void Function(Pointer<Utf8> json);
typedef _Free = void Function(Pointer<Utf8> json);

/// Bindings to libglos (src/glos_ffi.cpp).
class GlosFfi {
  static DynamicLibrary _open() {
    if (Platform.isAndroid || Platform.isLinux) return DynamicLibrary.open('libglos.so');
    if (Platform.isWindows) return DynamicLibrary.open('glos.dll');
    if (Platform.isIOS || Platform.isMacOS) return DynamicLibrary.process();
    throw UnsupportedError('Unsupported platform');
  }

  /// Blocking call; returns the raw JSON.
  static String analizujPlikSync(String path, {String options = ''}) {
    final lib = _open();
    final analyze = lib.lookupFunction<_AnalyzeNative, _AnalyzeNative>('glos_analizuj_plik');
    final free = lib.lookupFunction<_FreeNative, _Free>('glos_zwolnij');
    final p = path.toNativeUtf8();
    final o = options.toNativeUtf8();
    try {
      final result = analyze(p, o);
      final json = result.toDartString();
      free(result);
      return json;
    } finally {
      malloc.free(p);
      malloc.free(o);
    }
  }

  /// Runs the analysis in a background isolate. On failure the map has a 'blad' key.
  static Future<Map<String, dynamic>> analizujPlik(String path, {String options = ''}) async {
    final json = await Isolate.run(() => analizujPlikSync(path, options: options));
    return jsonDecode(json) as Map<String, dynamic>;
  }
}
