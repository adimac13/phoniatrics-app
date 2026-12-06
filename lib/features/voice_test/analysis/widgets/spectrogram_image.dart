import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/glos_ffi.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class SpectrogramImage extends StatelessWidget {
  final bool isSpectrogramReady;
  const SpectrogramImage({super.key, required this.isSpectrogramReady});

  static String? _currentSpectrogramPath;

  @override
  Widget build(BuildContext context) {
    final path = _currentSpectrogramPath;
    final hasFile = path != null && File(path).existsSync();

    return Center(
      child: FractionallySizedBox(
        widthFactor: 1.0,
        child: Column(
          children: [
            Container(
              height: 230,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: isSpectrogramReady && hasFile
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: InteractiveViewer(
                        child: Image.file(
                          File(path),
                          key: ValueKey(path),
                          fit: BoxFit.fill,
                        ),
                      ),
                    )
                  : Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Theme.of(context).primaryColor,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade300, width: 0.8),
              ),
              child: AppText.heading2(
                textPL: "Spektrogram Mela",
                textENG: "Mel Spectrogram",
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<bool?> generate(String recordingPath) async {
    try {
      final file = File(recordingPath);
      for (int i = 0; i < 6; i++) {
        if (await file.exists() && await file.length() > 44) break;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      if (!await file.exists()) {
        _currentSpectrogramPath = null;
        return false;
      }

      final pixels = await GlosFfi.spectrogram(recordingPath);
      if (pixels == null) {
        _currentSpectrogramPath = null;
        return false;
      }

      final pngBytes = await _encodeRgbaToPng(
        pixels.rgba,
        pixels.width,
        pixels.height,
      );
      if (pngBytes == null) {
        _currentSpectrogramPath = null;
        return false;
      }

      final previousPath = _currentSpectrogramPath;
      final outPath =
          '${Directory.systemTemp.path}${Platform.pathSeparator}mel_spectrogram_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(outPath).writeAsBytes(pngBytes, flush: true);
      _currentSpectrogramPath = outPath;

      if (previousPath != null && previousPath != outPath) {
        final prevFile = File(previousPath);
        if (await prevFile.exists()) {
          await prevFile.delete().catchError((_) => prevFile);
        }
      }
      return true;
    } catch (e) {
      debugPrint('[SpectrogramImage] Failed to generate spectrogram: $e');
      _currentSpectrogramPath = null;
      return false;
    }
  }

  static String? get currentSpectrogramPath => _currentSpectrogramPath;
}

Future<Uint8List?> _encodeRgbaToPng(Uint8List rgba, int width, int height) async {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    rgba,
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  final image = await completer.future;
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
