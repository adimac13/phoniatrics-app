import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/audio_player_service.dart';
import 'package:phoniatrics_app/utilities/audio_recorder_service.dart';
import 'package:phoniatrics_app/utilities/audio_visualizer.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/views/countdown_view.dart';

class CheckingView extends StatefulWidget {
  final LanguageState? languageState;
  const CheckingView({super.key, this.languageState});

  @override
  State<CheckingView> createState() => _CheckingViewState();
}

class _CheckingViewState extends State<CheckingView> {

  final AudioRecorderService audioRecorderService = AudioRecorderService();
  final AudioPlayerService audioPlayerService = AudioPlayerService();

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';

    String text = isPolish
                                ? 'Przed rozpoczęciem testu upewnij się, że spełnione są poniższe warunki.\n\n'
                                  '1. W pomieszczeniu panuje cisza.\n\n'
                                  '2. Znajdujesz się w odległości ok. 20 cm od głośnika.\n\n'
                                  '3. Nie masz połączonych słuchwek bluetooth z telefonem.\n\n'
                            : 'Before starting the test, make sure the following conditions are met.\n\n'
                                  '1. The room is quiet.\n\n'
                                  '2. You are standing approximately 20 cm away from the speaker.\n\n'
                                  '3. You do not have any Bluetooth headphones connected to your phone.\n\n';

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
        child: SafeArea(child: Padding(padding: const EdgeInsets.all(20),
          child: Column(
            spacing: 20,
            children: [
              Text(text, style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                )),
              ElevatedButton(
                onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CountdownView(languageState: widget.languageState,))
                );
                }, 
                child: Text((isPolish ? 'Rozpocznij test.' : 'Start test.')))
            ],
          )
        ))
      )

    );
  }


}
