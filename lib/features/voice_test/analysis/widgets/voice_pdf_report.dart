import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/spectrogram_image.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoicePdfReport extends StatefulWidget {
  final VoiceAnalysisResult voiceAnalysisResult;

  const VoicePdfReport({super.key, required this.voiceAnalysisResult});

  @override
  State<VoicePdfReport> createState() => _VoicePdfReportState();
}

class _VoicePdfReportState extends State<VoicePdfReport> {
  bool _isGenerating = false;

  Future<void> _handlePdfAction(BuildContext context) async {
    setState(() {
      _isGenerating = true;
    });

    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

    try {
      final doc = pw.Document();
      final result = widget.voiceAnalysisResult;
      final statusText = result.isHealthy == null
          ? (isPolish ? 'Niejednoznaczny' : 'Inconclusive')
          : result.isHealthy!
              ? (isPolish ? 'Zdrowy' : 'Healthy')
              : (isPolish ? 'Patologiczny' : 'Pathological');
      final confidencePercent = result.confidence != null
          ? (result.confidence! * 100).toStringAsFixed(1)
          : null;

      final poppinsRegular = await PdfGoogleFonts.poppinsRegular();
      final poppinsBold = await PdfGoogleFonts.poppinsBold();

      final spectrogramPath = SpectrogramImage.currentSpectrogramPath;

      pw.MemoryImage? spectrogramImage;
      if (spectrogramPath != null) {
        try {
          final file = File(spectrogramPath);
          final imageBytes = await file.exists()
              ? await file.readAsBytes()
              : null;
          spectrogramImage = pw.MemoryImage(imageBytes!);
        } catch (e) {
          debugPrint('Could not load spectrogram image: $e');
        }
      }

      const bodyStyle = pw.TextStyle(fontSize: 9);

      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          theme: pw.ThemeData.withFont(base: poppinsRegular, bold: poppinsBold),
          build: (pw.Context pwContext) {
            return [
              pw.Text(
                isPolish ? 'Raport analizy głosu' : 'Voice Analysis Report',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'Date: ${DateTime.now().toString().split('.').first}',
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColors.grey700,
                ),
              ),
              pw.Divider(thickness: 1, height: 22),
              pw.Text(
                isPolish ? 'Podsumowanie' : 'Summary',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                isPolish ? 'Status głosu: $statusText' : 'Voice Status: $statusText',
                style: bodyStyle,
              ),
              if (confidencePercent != null) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  isPolish ? 'Pewność: $confidencePercent%' : 'Confidence: $confidencePercent%',
                  style: bodyStyle,
                ),
              ],
              if (result.subjectiveScore != null) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  isPolish ? 'Wynik subiektywnej oceny: ${result.subjectiveScore} / 100' : 'Subjective Assessment Score: ${result.subjectiveScore} / 100',
                  style: bodyStyle,
                ),
              ],
              pw.SizedBox(height: 20),
              if (spectrogramImage != null) ...[
                pw.Text(
                  isPolish ? 'Spektrogram Mel' : 'Mel Spectrogram',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  height: 250,
                  width: double.infinity,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400, width: 1),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(8),
                    ),
                  ),
                  child: pw.ClipRRect(
                    horizontalRadius: 8,
                    verticalRadius: 8,
                    child: pw.Image(spectrogramImage, fit: pw.BoxFit.cover),
                  ),
                ),
                pw.SizedBox(height: 20),
              ],
              pw.Text(
                isPolish ? 'Parametry akustyczne' : 'Acoustic Parameters',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              if (result.acousticParameters != null)
                ...voiceAcousticParameters
                    .where((p) => result.acousticParameters![p] != null)
                    .map((param) {
                      final name = isPolish ? param.namePL : param.nameENG;
                      final valueStr = result.acousticParameters![param]!
                          .toStringAsFixed(2);
                      final hasRef =
                          param.refMin != null && param.refMax != null;
                      final normSuffix = hasRef
                          ? (isPolish
                                ? ' (Norma: ${param.refMin} - ${param.refMax})'
                                : ' (Norm: ${param.refMin} - ${param.refMax})')
                          : '';
                      return pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2.0),
                        child: pw.Text('$name: $valueStr$normSuffix', style: bodyStyle),
                      );
                    }),
            ];
          },
        ),
      );

      final bytes = await doc.save();

      await Printing.layoutPdf(
        name: 'voice_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
        onLayout: (PdfPageFormat format) async => bytes,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating PDF: $e'),
            backgroundColor: Colors.red[700],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 25),
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isGenerating ? null : () => _handlePdfAction(context),
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.primaryColor, theme.primaryColor.withAlpha(200)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: theme.primaryColor.withAlpha(80),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isGenerating)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(40),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                const SizedBox(width: 14),

                AppText.title(
                  textPL: _isGenerating ? 'Generowanie PDF...' : 'Pobierz PDF',
                  textENG: _isGenerating ? 'Generating PDF...' : 'Download PDF',
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
