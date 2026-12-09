/// Semi-circular gauge chart displaying the voice parameters assessment score
/// and a dialog for customizing parameter weights.
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays [voiceParametersScore] (0–100) on a color-coded semi-circular gauge
/// with a settings button to edit scoring weights.
class VoiceAssessmentChart extends StatelessWidget {
  final int voiceParametersScore;

  /// Creates a [VoiceAssessmentChart] showing [voiceParametersScore].
  const VoiceAssessmentChart({
    super.key,
    required this.voiceParametersScore,
  });

  /// Opens the dialog allowing the user to adjust voice parameters score weights.
  Future<void> _showWeightsDialog(BuildContext context) async {
    final settings = SettingsScope.of(context);
    await showDialog<void>(
      context: context,
      builder: (_) => _WeightsDialog(settings: settings),
    );
  }

  /// Builds the assessment card with the gauge chart and healthy/pathological
  /// labels.
  @override
  Widget build(BuildContext context) {
    final score = voiceParametersScore.clamp(0, 100);
    final color = score < 40
        ? const Color.fromARGB(255, 254, 115, 105)
        : score < 70
        ? const Color.fromARGB(255, 248, 188, 98)
        : const Color.fromARGB(255, 100, 187, 103);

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.heading1(textPL: "Ocena parametrów głosu", textENG: "Voice parameters assessment"),
              Material(
                type: MaterialType.transparency,
                child: IconButton(
                  onPressed: () => _showWeightsDialog(context),
                  icon: Icon(
                    Icons.settings,
                    color: Theme.of(context).primaryColor.withAlpha(170),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Center(
            child: SizedBox(
              width: 260,
              height: 110,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 0.5,
                    child: SizedBox(
                      width: 260,
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          startDegreeOffset: 180,
                          centerSpaceRadius: 70,
                          sections: [
                            PieChartSectionData(
                              value: score.toDouble(),
                              color: color,
                              radius: 26,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 100 - score.toDouble(),
                              color: Colors.grey.shade300,
                              radius: 26,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 100,
                              color: Colors.transparent,
                              radius: 26,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppText.main(
                    textPL: score.toString(),
                    textENG: score.toString(),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.heading1(
                textPL: "Chory",
                textENG: "Pathological",
                color: Colors.red,
              ),
              AppText.heading1(
                textPL: "Zdrowy",
                textENG: "Healthy",
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dialog widget for editing the integer weights assigned to each acoustic
/// parameter in the voice parameters score calculation.
class _WeightsDialog extends StatefulWidget {
  final SettingsController settings;

  /// Creates a [_WeightsDialog] backed by [settings].
  const _WeightsDialog({required this.settings});

  /// Creates the mutable state for this dialog.
  @override
  State<_WeightsDialog> createState() => _WeightsDialogState();
}

/// State for [_WeightsDialog].
class _WeightsDialogState extends State<_WeightsDialog> {
  late final List<VoiceAcousticParameter> _parameters;
  late final List<TextEditingController> _controllers;
  bool _showError = false;

  /// Initializes a text controller for each reference-ranged parameter using
  /// the saved weights from [SettingsController.voiceParametersScoreWeights].
  @override
  void initState() {
    super.initState();
    _parameters = voiceParametersWithReferenceRanges;
    final List<int> currentWeights =
        widget.settings.voiceParametersScoreWeights;
    _controllers = List.generate(
      _parameters.length,
      (i) => TextEditingController(
        text: (i < currentWeights.length ? currentWeights[i] : 1).toString(),
      ),
    );
  }

  /// Disposes all weight input controllers.
  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Builds the weight editor dialog with validation and save/cancel actions.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: AppText.heading1(
        textPL: 'Wagi oceny głosu',
        textENG: 'Voice score weights',
      ),
      content: SingleChildScrollView(
        child: Column(
          children: [
            for (int i = 0; i < _parameters.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText.heading2(
                        textPL: _parameters[i].namePL,
                        textENG: _parameters[i].nameENG,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _controllers[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (_showError)
              AppText.heading3(
                textPL: 'Podaj poprawne wagi (suma > 0).',
                textENG: 'Enter valid weights (sum > 0).',
                color: const Color.fromARGB(255, 168, 2, 2),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: AppText.heading2(
            textPL: 'Anuluj',
            textENG: 'Cancel',
          ),
        ),
        TextButton(
          onPressed: () async {
            final parsed = _controllers
                .map((c) => int.tryParse(c.text.trim()))
                .toList();
            if (parsed.any((w) => w == null) ||
                parsed.fold<int>(0, (sum, w) => sum + w!) <= 0) {
              setState(() {
                _showError = true;
              });
              return;
            }

            final newWeights = parsed.cast<int>();
            await widget.settings.setVoiceParametersScoreWeights(newWeights);
            if (mounted) {
              Navigator.of(context).pop();
            }
          },
          child: AppText.heading2(
            textPL: 'Zapisz',
            textENG: 'Save',
          ),
        ),
      ],
    );
  }
}
