import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/menu_title.dart';

class HomeMenuView extends StatelessWidget {
  final LanguageState? languageState;
  const HomeMenuView({super.key, required this.languageState});

  @override
  Widget build(BuildContext context) {
    final isPolish = languageState?.locale.languageCode == 'pl';

    return Scaffold(
      appBar: AppBar(
        title: Text(isPolish ? 'Zdrowie głosu' : 'Voice Health'),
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
                  isPolish ? 'Na co masz ochotę?' : 'What do you want to do?',
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontSize: 40.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      MenuTile(
                        title: isPolish ? 'Badanie głosu' : 'Voice test',
                        icon: Icons.record_voice_over_outlined,
                        routeName: '/checking',
                      ),
                      MenuTile(
                        title: isPolish
                            ? 'Ćwiczenia głosowe'
                            : 'Voice excersises',
                        icon: Icons.fitness_center,
                        routeName: '/exerciseRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Profilaktyka' : 'Prevention',
                        icon: Icons.health_and_safety,
                        routeName: '/preventionRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Nagrywanie' : 'Voice recording',
                        icon: Icons.mic,
                        routeName: '/recordingRoute',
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
