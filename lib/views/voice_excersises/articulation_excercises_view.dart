import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/excercise_v2_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class ArticulationExcercisesView extends StatelessWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const ArticulationExcercisesView({
    super.key,
    required this.languageState,
    required this.progresState,
  });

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
                  isPolish ? 'Wybierz ćwiczenie?' : 'Choose excercise?',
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
                      Excercisesv2Tile(
                        title: isPolish ? 'Korkociąg' : 'The Corkscrew',
                        subtitle: isPolish
                            ? 'Ćwiczenie z przeszkodą'
                            : 'Obstacle exercise',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Umieść czysty korek (lub kłykieć palca) między przednimi zębami.\n\n'
                                  '2. Przeczytaj na głos dowolny, krótki tekst.\n\n'
                                  '3. Staraj się wymawiać słowa maksymalnie wyraźnie, mimo przeszkody.\n\n'
                                  '4. Wyjmij korek po kilkudziesięciu sekundach pracy.\n\n'
                                  '5. Przeczytaj tekst ponownie — poczuj niesamowitą lekkość wymowy.'
                            : '1. Place a clean cork (or your knuckle) between your front teeth.\n\n'
                                  '2. Read any short text out loud.\n\n'
                                  '3. Try to pronounce the words as clearly as possible, despite the obstacle.\n\n'
                                  '4. Remove the cork after several dozen seconds of work.\n\n'
                                  '5. Read the text again — feel the incredible lightness of your pronunciation.',
                        video: 'assets/videos/artykulacja_1.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Gimnastyka języka'
                            : 'Tongue Gymnastics',
                        subtitle: isPolish
                            ? 'Zwiększenie ruchomości narządu'
                            : 'Increasing organ mobility',
                        time: '45 sec',
                        instruction: isPolish
                            ? '1. Otwórz szeroko usta, nie ruszając przy tym żuchwą.\n\n'
                                  '2. Wysuń język maksymalnie w dół, w stronę brody.\n\n'
                                  '3. Skieruj czubek języka maksymalnie w górę, w stronę nosa.\n\n'
                                  '4. Oblizuj wargi dookoła ruchem okrężnym, powoli i dokładnie.\n\n'
                                  '5. Wypychaj językiem od wewnątrz na przemian lewy i prawy policzek.'
                            : '1. Open your mouth wide without moving your jaw.\n\n'
                                  '2. Stick your tongue out downwards as far as possible, towards your chin.\n\n'
                                  '3. Point the tip of your tongue upwards as far as possible, towards your nose.\n\n'
                                  '4. Lick your lips around in a circular motion, slowly and thoroughly.\n\n'
                                  '5. Push against your left and right cheek alternately from the inside with your tongue.',
                        video: 'assets/videos/artykulacja_2.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Przesadne samogłoski'
                            : 'Exaggerated Vowels',
                        subtitle: isPolish
                            ? 'Formowanie A-E-I-O-U'
                            : 'Forming A-E-I-O-U',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Stań przed lustrem, aby kontrolować ruchy swojej twarzy.\n\n'
                                  '2. Wymawiaj bezgłośnie, z maksymalnym przesadzeniem: A-E-I-O-U.\n\n'
                                  '3. Przy "A" otwórz usta najszerzej jak potrafisz.\n\n'
                                  '4. Przy "U" zwiń wargi w ciasny, wysunięty do przodu dzióbek.\n\n'
                                  '5. Dodaj dźwięk i powtarzaj, pilnując wyraźnych zmian układu ust.'
                            : '1. Stand in front of a mirror to monitor your facial movements.\n\n'
                                  '2. Pronounce silently, with maximum exaggeration: A-E-I-O-U.\n\n'
                                  '3. On "A", open your mouth as wide as you can.\n\n'
                                  '4. On "U", purse your lips into a tight, forward-pointing pout.\n\n'
                                  '5. Add sound and repeat, ensuring clear changes in your mouth shape.',
                        video: 'assets/videos/artykulacja_3.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Spółgłoskowe staccato'
                            : 'Consonant Staccato',
                        subtitle: isPolish
                            ? 'Wybuchowe P, T, K'
                            : 'Plosives P, T, K',
                        time: '45 sec',
                        instruction: isPolish
                            ? '1. Weź głęboki wdech przeponowy.\n\n'
                                  '2. Wymawiaj twardo i krótko ciąg sylab: pa-pa-pa, ta-ta-ta, ka-ka-ka.\n\n'
                                  '3. Skup się na mocnym, sprężystym ruchu warg (P) i języka (T, K).\n\n'
                                  '4. Zmieniaj tempo od wolnego do bardzo szybkiego.\n\n'
                                  '5. Zakończ wypowiadaniem trudnych zlepków, np.: ptka, bdga, czta.'
                            : '1. Take a deep diaphragmatic breath.\n\n'
                                  '2. Pronounce the following sequence of syllables firmly and shortly: pa-pa-pa, ta-ta-ta, ka-ka-ka.\n\n'
                                  '3. Focus on the strong, bouncy movement of your lips (P) and tongue (T, K).\n\n'
                                  '4. Change the tempo from slow to very fast.\n\n'
                                  '5. Finish by pronouncing difficult clusters, e.g.: ptka, bdga, czta.',
                        video: 'assets/videos/artykulacja_4.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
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
