import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class SpectrogramImage extends StatelessWidget {
  final bool isSpectrogramReady;
  const SpectrogramImage({super.key, required this.isSpectrogramReady});

  static String? _currentSpectrogramPath;

  @override
  Widget build(BuildContext context) {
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
              child: isSpectrogramReady
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: InteractiveViewer(
                        child: Image.asset(
                          _currentSpectrogramPath!,
                          fit: BoxFit.fill,
                        ),
                      ),
                    )
                  : Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              margin: EdgeInsets.only(top: 8),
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
    // TODO Implement spectrogram generation logic
    // Return:
    // true if spectrogram generation was successful
    // false if spectrogram generation failed
    // Set the currentSpectrogramPath to the generated spectrogram image
    _currentSpectrogramPath = 'assets/spectrograms_test/pathological.png';
    return true;
  }

  static String? get currentSpectrogramPath => _currentSpectrogramPath;

}
