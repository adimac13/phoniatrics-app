import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/excercises_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';

class ExcercisesView extends StatelessWidget {
  final LanguageState? languageState;
  const ExcercisesView({super.key, required this.languageState});

  @override
  Widget build(BuildContext context) {
    final isPolish = languageState?.locale.languageCode == 'pl';
    return Scaffold(
      appBar: AppBar(
        title: Text(isPolish ? 'Ćwiczenia' : 'Excercises'),
        actions: [
          IconButton(
            icon: CountryFlag.fromCountryCode(
              isPolish ? 'gb' : 'pl',
              theme: ImageTheme(width: 50, height: 25),
            ),
            onPressed: () {
              if (languageState?.locale.languageCode == 'pl') {
                languageState?.changeLanguage(Locale('en'));
              } else if (languageState?.locale.languageCode == 'en')
                languageState?.changeLanguage(Locale('pl'));
            },
            tooltip: isPolish ? 'Zmiana języka' : 'Change language',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  isPolish
                      ? 'Jakie ćwiczenia cię interesują?'
                      : 'What exercises are you interested in?',
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 40, width: 80),
                Expanded(
                  child: Column(
                    spacing: 20,
                    children: [
                      ExcercisesTile(
                        title: isPolish
                            ? 'Ćwiczenia oddechowe'
                            : 'Breathing Excercises',
                        subtitle: isPolish
                            ? 'Popraw kontrolę oddechu'
                            : 'Improve breath control',
                        progressText: isPolish
                            ? '5 z 8 ćwiczeń ukończonych'
                            : '5 of 8 exercises completed',
                        percentText: '65%',
                        progressValue: 0.65,
                        icon: Icons.air,
                        routeName: '/breathingRoute',
                      ),
                      ExcercisesTile(
                        title: isPolish
                            ? 'Rozgrzewka wokalna'
                            : 'Vocal Warm-ups',
                        subtitle: isPolish
                            ? 'Przygotuj swój głos do pracy'
                            : 'Prepare your voice for work',
                        progressText: isPolish
                            ? '2 z 10 ćwiczeń ukończonych'
                            : '2 of 10 exercises completed',
                        percentText: '20%',
                        progressValue: 0.2,
                        icon: Icons.music_note,
                        routeName: '/vocalRoute',
                      ),
                      ExcercisesTile(
                        title: isPolish ? 'Artykulacja' : 'Articulation',
                        subtitle: isPolish
                            ? 'Ćwicz wyraźną wymowę'
                            : 'Practice clear pronunciation',
                        progressText: isPolish
                            ? '0 z 5 ćwiczeń ukończonych'
                            : '0 of 5 exercises completed',
                        percentText: '0%',
                        progressValue: 0.0,
                        icon: Icons.theater_comedy,
                        routeName: '/articulationRoute',
                      ),
                      ExcercisesTile(
                        title: isPolish
                            ? 'Techniki relaksacyjne'
                            : 'Relaxation Techniques',
                        subtitle: isPolish
                            ? 'Zmniejsz napięcie mięśniowe'
                            : 'Reduce muscle tension',
                        progressText: isPolish
                            ? '4 z 4 ćwiczeń ukończonych'
                            : '4 of 4 exercises completed',
                        percentText: '100%',
                        progressValue: 1.0,
                        icon: Icons.self_improvement,
                        routeName: '/realxationRoute',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
