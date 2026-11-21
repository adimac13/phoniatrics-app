import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceParameterChart extends StatelessWidget {
  final String namePL;
  final String nameENG;
  final double min;
  final double max;
  final double refMin;
  final double refMax;
  final double value;

  const VoiceParameterChart({
    super.key,
    required this.namePL,
    required this.nameENG,
    required this.min,
    required this.max,
    required this.refMin,
    required this.refMax,
    required this.value,
  });

  static const _green = Color.fromARGB(255, 108, 157, 111);
  static const _red = Color.fromARGB(255, 227, 127, 125);

  bool get _isGood => value >= refMin && value <= refMax;

  double _fraction(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);

  String _fmt(double v) => v.toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final valueColor = _isGood ? _green : _red;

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
          AppText.heading1(textPL: namePL, textENG: nameENG),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final goodStart = _fraction(refMin) * w;
              final goodEnd = _fraction(refMax) * w;
              final valueX = _fraction(value) * w;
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
                            textPL: "${_fmt(refMin)} – ${_fmt(refMax)}",
                            textENG: "${_fmt(refMin)} – ${_fmt(refMax)}",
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
              Text(_fmt(min), style: TextStyle(color: Colors.grey.shade600)),
              Text(_fmt(max), style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ],
      ),
    );
  }
}
