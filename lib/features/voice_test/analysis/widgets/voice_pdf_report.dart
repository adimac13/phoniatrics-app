/// Button widget that builds and opens a printable PDF report of the voice
/// analysis results.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/spectrogram_image.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_analysis_result.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/widgets/voice_result_card.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Renders an action button that generates and previews a PDF summary for
/// [voiceAnalysisResult].
class VoicePdfReport extends StatefulWidget {
  final VoiceAnalysisResult voiceAnalysisResult;

  /// Creates a [VoicePdfReport] for [voiceAnalysisResult].
  const VoicePdfReport({super.key, required this.voiceAnalysisResult});

  /// Creates the mutable state for this widget.
  @override
  State<VoicePdfReport> createState() => _VoicePdfReportState();
}

/// State for [VoicePdfReport].
class _VoicePdfReportState extends State<VoicePdfReport> {
  bool _isGenerating = false;

  /// Builds an A4 PDF containing the summary, spectrogram and
  /// acoustic parameters table, then opens it via [Printing.layoutPdf].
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
      final spectrogramDurationS =
          SpectrogramImage.currentSpectrogramDurationS;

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
              if (result.isHealthy == null) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  isPolish
                      ? 'Zaleca się powtórzenie nagrania.'
                      : 'It is recommended to repeat the recording.',
                  style: bodyStyle,
                ),
                if (VoiceResultCard.buildInconclusiveDetails(
                      result.basicIsHealthy,
                      result.advancedIsHealthy,
                    )
                    case final details?) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    isPolish ? details.pl : details.eng,
                    style: bodyStyle,
                  ),
                ],
              ],
              if (confidencePercent != null) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  isPolish ? 'Pewność: $confidencePercent%' : 'Confidence: $confidencePercent%',
                  style: bodyStyle,
                ),
              ],
              if (result.voiceParametersScore != null) ...[
                pw.SizedBox(height: 4),
                pw.Text(
                  isPolish ? 'Wynik oceny parametrów głosu: ${result.voiceParametersScore} / 100' : 'Assessment Score of voice parameters: ${result.voiceParametersScore} / 100',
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
                pw.SizedBox(height: 8),
                _buildSpectrogramWithScales(
                  spectrogramImage,
                  spectrogramDurationS,
                  isPolish,
                ),
                pw.SizedBox(height: 18),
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
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey300,
                    width: 0.6,
                  ),
                  columnWidths: const {
                    0: pw.FlexColumnWidth(2.6),
                    1: pw.FlexColumnWidth(1.2),
                    2: pw.FlexColumnWidth(1.5),
                  },
                  children: [
                    pw.TableRow(
                      repeat: true,
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey200,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          child: pw.Text(
                            isPolish ? 'Nazwa' : 'Name',
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          child: pw.Text(
                            isPolish ? 'Wartość' : 'Value',
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          child: pw.Text(
                            isPolish ? 'Norma' : 'Norm',
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 9.5,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    ...voiceAcousticParameters
                        .where((p) => result.acousticParameters![p] != null)
                        .toList()
                        .asMap()
                        .entries
                        .map((entry) {
                          final index = entry.key;
                          final param = entry.value;
                          final value = result.acousticParameters![param]!;
                          final name = isPolish ? param.namePL : param.nameENG;
                          final valueStr = value.toStringAsFixed(2);
                          final hasRef =
                              param.refMin != null && param.refMax != null;
                          final normText = hasRef
                              ? '${param.refMin} - ${param.refMax}'
                              : '-';
                          final inNorm =
                              hasRef &&
                              value >= param.refMin! &&
                              value <= param.refMax!;
                          final valueColor = !hasRef
                              ? PdfColors.black
                              : inNorm
                              ? PdfColors.green800
                              : PdfColors.red700;

                          return pw.TableRow(
                            decoration: pw.BoxDecoration(
                              color: index.isOdd
                                  ? PdfColors.grey100
                                  : PdfColors.white,
                            ),
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: pw.Text(name, style: bodyStyle),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: pw.Text(
                                  valueStr,
                                  textAlign: pw.TextAlign.right,
                                  style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: hasRef
                                        ? pw.FontWeight.bold
                                        : pw.FontWeight.normal,
                                    color: valueColor,
                                  ),
                                ),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                child: pw.Text(
                                  normText,
                                  textAlign: pw.TextAlign.center,
                                  style: bodyStyle,
                                ),
                              ),
                            ],
                          );
                        }),
                  ],
                ),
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

  /// Builds the gradient download button with a progress spinner while the PDF
  /// is being generated.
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

/// Builds a PDF spectrogram widget displaying [spectrogramImage] with a
/// Mel-scaled frequency axis, a time axis for [durationS] and a relative dB
/// colorbar.
pw.Widget _buildSpectrogramWithScales(
  pw.MemoryImage spectrogramImage,
  double? durationS,
  bool isPolish,
) {
  const double plotWidth = 445;
  const double plotHeight = 180;
  const double yAxisWidth = 34;
  const double rightWidth = 44;
  const tickStyle = pw.TextStyle(fontSize: 7.5, color: PdfColors.grey800);
  const labelStyle = pw.TextStyle(fontSize: 8, color: PdfColors.grey700);

  // Evenly spaced along the 0-8 kHz Mel axis (0%, 25%, 50%, 75%, 100%).
  const freqLabels = ['8.0k', '3.9k', '1.8k', '0.6k', '0'];
  const dbLabels = ['0', '-20', '-40', '-60', '-80'];
  const magmaColors = [
    PdfColor.fromInt(0xFFFCFDBF),
    PdfColor.fromInt(0xFFFE9F6D),
    PdfColor.fromInt(0xFFDE4968),
    PdfColor.fromInt(0xFF8C2981),
    PdfColor.fromInt(0xFF3B0F70),
    PdfColor.fromInt(0xFF000004),
  ];

  final timeLabels = (durationS != null && durationS > 0)
      ? List.generate(5, (i) => '${(durationS * i / 4).toStringAsFixed(1)}s')
      : const <String>[];

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Row(
        children: [
          pw.SizedBox(
            width: yAxisWidth,
            child: pw.Text('Hz', textAlign: pw.TextAlign.right, style: labelStyle),
          ),
          pw.SizedBox(width: plotWidth),
          pw.SizedBox(
            width: rightWidth,
            child: pw.Text('dB', textAlign: pw.TextAlign.right, style: labelStyle),
          ),
        ],
      ),
      pw.SizedBox(height: 2),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: yAxisWidth,
            height: plotHeight,
            child: pw.Padding(
              padding: const pw.EdgeInsets.only(right: 4),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [for (final f in freqLabels) pw.Text(f, style: tickStyle)],
              ),
            ),
          ),
          pw.Container(
            width: plotWidth,
            height: plotHeight,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600, width: 0.8),
            ),
            child: pw.ClipRect(
              child: pw.Image(
                spectrogramImage,
                width: plotWidth,
                height: plotHeight,
                fit: pw.BoxFit.fill,
              ),
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Container(
            width: 10,
            height: plotHeight,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600, width: 0.6),
              gradient: const pw.LinearGradient(
                begin: pw.Alignment.topCenter,
                end: pw.Alignment.bottomCenter,
                colors: magmaColors,
              ),
            ),
          ),
          pw.SizedBox(width: 4),
          pw.SizedBox(
            width: 22,
            height: plotHeight,
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [for (final db in dbLabels) pw.Text(db, style: tickStyle)],
            ),
          ),
        ],
      ),
      if (timeLabels.isNotEmpty) ...[
        pw.SizedBox(height: 3),
        pw.Row(
          children: [
            pw.SizedBox(width: yAxisWidth),
            pw.SizedBox(
              width: plotWidth,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [for (final t in timeLabels) pw.Text(t, style: tickStyle)],
              ),
            ),
          ],
        ),
      ],
      pw.SizedBox(height: 2),
      pw.Row(
        children: [
          pw.SizedBox(width: yAxisWidth),
          pw.SizedBox(
            width: plotWidth,
            child: pw.Text(
              isPolish ? 'Czas [s]' : 'Time [s]',
              textAlign: pw.TextAlign.center,
              style: labelStyle,
            ),
          ),
        ],
      ),
    ],
  );
}
