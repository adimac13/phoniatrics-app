import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_test/countdown_view.dart';

class CheckingView extends StatefulWidget {
  final LanguageState? languageState;
  const CheckingView({super.key, this.languageState});

  @override
  State<CheckingView> createState() => _CheckingViewState();
}

class _CheckingViewState extends State<CheckingView> {

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';

    String textPL = 'Przed rozpoczęciem testu upewnij się, że spełnione są poniższe warunki.\n\n'
                                  '1. W pomieszczeniu panuje cisza.\n\n'
                                  '2. Znajdujesz się w odległości ok. 20 cm od głośnika.\n\n'
                                  '3. Nie masz połączonych słuchwek bluetooth z telefonem.\n\n';
    
    String textENG = 'Before starting the test, make sure the following conditions are met.\n\n'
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
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Heading1Text(textPL: textPL, textENG: textENG, isPolish: isPolish)
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CountdownView(
                            languageState: widget.languageState,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 77, 68, 68),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Heading1Text(
                      textPL: 'Rozpocznij test',
                      textENG: 'Start test',
                      isPolish: isPolish,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      )

    );
  }


}
