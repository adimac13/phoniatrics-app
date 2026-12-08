import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_pdf_report.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameter.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_assessment_chart.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_parameter_chart.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_result_card.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceAnalysisReport extends StatelessWidget {
  final VoiceAnalysisResult voiceAnalysisResult;
  const VoiceAnalysisReport({super.key, required this.voiceAnalysisResult});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        VoiceResultCard(
          isHealthy: voiceAnalysisResult.isHealthy,
          confidence: voiceAnalysisResult.confidence,
          basicIsHealthy: voiceAnalysisResult.basicIsHealthy,
          advancedIsHealthy: voiceAnalysisResult.advancedIsHealthy,
        ),
        if (voiceAnalysisResult.subjectiveScore != null) ...[
          SizedBox(height: 25),
          VoiceAssessmentChart(
            subjectiveScore: voiceAnalysisResult.subjectiveScore!,
          ),
        ],

        for (VoiceAcousticParameter param in voiceAcousticParameters)
          if (voiceAnalysisResult.acousticParameters?[param] != null) ...[
            SizedBox(height: 20),
            VoiceParameterChart(
              param: param,
              value: voiceAnalysisResult.acousticParameters![param]!,
            ),
          ],

        VoicePdfReport(voiceAnalysisResult: voiceAnalysisResult),
        AppText.heading3(
          textPL: 'Jeśli interesuje Cię sposób działania modelu klasyfikującego, zerknij do sekcji "Dowiedz się więcej".',
          textENG: 'If you are interested in how the classification model works, check out the "Learn More" section.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
