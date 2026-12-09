/// Card widget visualizing a single measured acoustic parameter against its
/// reference range when available.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays a measured [value] for an acoustic [param], either on a range bar
/// with reference bounds or as a plain numeric badge.
class VoiceParameterChart extends StatelessWidget {
  final VoiceAcousticParameter param;
  final double value;

  /// Creates a [VoiceParameterChart] for [param] and its measured [value].
  const VoiceParameterChart({
    super.key,
    required this.param,
    required this.value,
  });

  static const _green = Color.fromARGB(255, 108, 157, 111);
  static const _red = Color.fromARGB(255, 227, 127, 125);

  /// Formats [v] to two decimal places.
  String _fmt(double v) => v.toStringAsFixed(2);

  /// Builds the parameter card, choosing the range bar layout when reference
  /// bounds are defined.
  @override
  Widget build(BuildContext context) {
    final hasRefVals =
        param.min != null &&
        param.max != null &&
        param.refMin != null &&
        param.refMax != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hasRefVals
              ? buildVoiceParameterChartWithRefVals()
              : buildVoiceParameterChartWithoutRefVals(),
        ],
      ),
    );
  }

  /// Builds the horizontal range bar highlighting the normal reference interval
  /// and pointing to the measured [value].
  Widget buildVoiceParameterChartWithRefVals() {
    final isGood = value >= param.refMin! && value <= param.refMax!;

    double fraction(double v) =>
        ((v - param.min!) / (param.max! - param.min!)).clamp(0.0, 1.0);

    final valueColor = isGood ? _green : _red;
    return Column(
      children: [
        AppText.heading1(textPL: param.namePL, textENG: param.nameENG),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final goodStart = fraction(param.refMin!) * w;
            final goodEnd = fraction(param.refMax!) * w;
            final valueX = fraction(value) * w;
            final goodCenter = (goodStart + goodEnd) / 2;

            const labelW = 90.0;
            const arrowSize = 32.0;
            const barTop = 50.0;
            const barH = 18.0;

            double labelLeft(double x) =>
                (x - labelW / 2).clamp(0.0, w - labelW);

            return SizedBox(
              height: 125,
              width: w,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // colored bar
                  Positioned(
                    top: barTop,
                    left: 0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Row(
                        children: [
                          Container(
                            width: goodStart,
                            height: barH,
                            color: _red,
                          ),
                          Container(
                            width: goodEnd - goodStart,
                            height: barH,
                            color: _green,
                          ),
                          Container(
                            width: w - goodEnd,
                            height: barH,
                            color: _red,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // measured value
                  Positioned(
                    top: 0,
                    left: labelLeft(valueX),
                    width: labelW,
                    child: Column(
                      children: [
                        AppText.heading1(
                          textPL: _fmt(value),
                          textENG: _fmt(value),
                          color: valueColor,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: barTop - arrowSize + 4,
                    left: valueX - arrowSize / 2,
                    child: Icon(
                      Icons.arrow_drop_down_rounded,
                      size: arrowSize,
                      color: valueColor,
                    ),
                  ),

                  // good range
                  Positioned(
                    top: barTop + barH - 4,
                    left: goodCenter - arrowSize / 2,
                    child: const Icon(
                      Icons.arrow_drop_up_rounded,
                      size: arrowSize,
                      color: _green,
                    ),
                  ),
                  Positioned(
                    top: barTop + barH + 26,
                    left: labelLeft(goodCenter) - 15,
                    width: labelW + 30,
                    child: Column(
                      children: [
                        AppText.heading2(
                          textPL: "Norma",
                          textENG: "Normal range",
                          color: _green,
                        ),
                        AppText.heading3(
                          textPL:
                              "${_fmt(param.refMin!)} – ${_fmt(param.refMax!)}",
                          textENG:
                              "${_fmt(param.refMin!)} – ${_fmt(param.refMax!)}",
                          color: _green,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        // min - max labels
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _fmt(param.min!),
              style: TextStyle(color: Colors.grey.shade600),
            ),
            Text(
              _fmt(param.max!),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds a compact row showing the parameter name and formatted [value] when
  /// no reference range is defined.
  Widget buildVoiceParameterChartWithoutRefVals() {
    final formattedValue = _fmt(value);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading1(textPL: param.namePL, textENG: param.nameENG),
              const SizedBox(height: 4),
              AppText.heading3(
                textPL: "Brak zakresu referencyjnego",
                textENG: "No reference range",
                color: Colors.grey.shade600,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: AppText.heading1(
            textPL: formattedValue,
            textENG: formattedValue,
          ),
        ),
      ],
    );
  }
}
