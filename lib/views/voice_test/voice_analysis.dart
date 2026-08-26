import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AnalysisView extends StatefulWidget {
  final LanguageState? languageState;
  final String? recordingPath;
  const AnalysisView({super.key, this.languageState, this.recordingPath});

  @override
  State<AnalysisView> createState() => _AnalysisViewState();
}

class _AnalysisViewState extends State<AnalysisView> {
  late final PlayerController playerController;
  String path = "None";
  bool isReady = false;

  Future<String> _fetchQuoteFromPython() async {
      final url = Uri.parse('http://127.0.0.1:8080/quote');
      final payload = {'path' : widget.recordingPath!};

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload)
      );

      if (response.statusCode == 200) {
        // Successful connection
        final data = jsonDecode(response.body);
        return data['result'];

      } else {
        // HTTP error
        final error = jsonDecode(response.body)['error'];
        return "Error: ${error['code']} - ${error['message']}";
      }
    } catch (e) {
        return "Error: Connection refused by python server";
    }
  }

  Future <void> _initPlayer() async{
    playerController = PlayerController();
    await playerController.preparePlayer(path: widget.recordingPath!, shouldExtractWaveform: true);
    await playerController.setFinishMode(finishMode: FinishMode.pause);
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }
  
  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Badanie głosu", titleENG: "Voice test", languageState: widget.languageState),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: Center(
          child: Column(
            spacing: 20,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isPolish ? "To twój głos!" : "Here is your voice!",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                )),
              ElevatedButton(
                onPressed: () async{
                  final p = await _fetchQuoteFromPython();
                  await playerController.startPlayer();
                  setState(() {
                    path = p;
                  });
                }, 
                child: Text(isPolish ? "Odtwórz" : "Play")),
                Text("Path: $path")

            ],
          ),
        ),
      ),
    );
  }
}