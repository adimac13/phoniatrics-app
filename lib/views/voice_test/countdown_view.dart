import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_test/voice_recording_view.dart';

class CountdownView extends StatefulWidget {
  final LanguageState? languageState;
  const CountdownView({required this.languageState, super.key});

  @override
  State<CountdownView> createState() => _CountdownViewState();
}

class _CountdownViewState extends State<CountdownView> {
  int seconds = 3;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t){
      if (seconds == 0){
        t.cancel();
          Navigator.pushReplacement(context, 
          MaterialPageRoute(builder: (_) => RecordingView(languageState: widget.languageState,))
        );
        return;
      }

      setState(() {
        seconds --;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    return Scaffold
    ( 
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
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 20,
          children: [
                    TitleText(
                      textPL: "Przygotuj się!",
                      textENG: "Get ready!",
                      isPolish: isPolish,
                      color: Colors.black,
                    ),

                    Text(seconds.toString(), style: GoogleFonts.poppins(
                      color: Colors.red,
                      fontSize: 80.0,
                      fontWeight: FontWeight.w600,
                  ),
                )
          ],
         )
         
        )
      )
    
    );
  }
}