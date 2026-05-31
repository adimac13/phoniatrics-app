import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/excercise_V2_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class VocalView extends StatelessWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const VocalView({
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
                        title: isPolish ? 'Mruczando (Humming)' : 'Humming',
                        subtitle: isPolish
                            ? 'Delikatny masaż strun głosowych'
                            : 'Gentle massage of the vocal cords',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Zamknij usta, ale zęby trzymaj lekko rozchylone.\n\n'
                                  '2. Zacznij delikatnie mruczeć "mmm" w wygodnym, średnim rejestrze.\n\n'
                                  '3. Poczuj łaskotanie i wibracje na wargach oraz w okolicach nosa.\n\n'
                                  '4. Powoli moduluj wysokość dźwięku w górę i w dół.\n\n'
                                  '5. Jeśli czujesz napięcie w gardle, ścisz dźwięk i rozluźnij szczękę.'
                            : '1. Close your lips, but keep your teeth slightly apart.\n\n'
                                  '2. Begin to gently hum an "mmm" in a comfortable, middle register.\n\n'
                                  '3. Feel the tickling and vibrations on your lips and around your nose.\n\n'
                                  '4. Slowly modulate the pitch up and down.\n\n'
                                  '5. If you feel tension in your throat, lower the volume and relax your jaw.',
                        video: 'assets/videos/mowa_1.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish ? 'Trill wargowy' : 'Lip Trill',
                        subtitle: isPolish
                            ? 'Motorek wargami z fonacją'
                            : 'Motorboat sound with phonation',
                        time: '1 min',

                        instruction: isPolish
                            ? '1. Złącz luźno wargi i zrelaksuj policzki.\n\n'
                                  '2. Wypuść powietrze tak, aby wargi zaczęły równomiernie drżeć.\n\n'
                                  '3. Dodaj do tego dźwięk na wygodnej wysokości.\n\n'
                                  '4. Przechodź przez różne wysokości dźwięków płynnym ślizgiem.\n\n'
                                  '5. Jeśli wargi przestają drżeć, oprzyj palce delikatnie na policzkach.'
                            : '1. Bring your lips together loosely and relax your cheeks.\n\n'
                                  '2. Release air so that your lips begin to vibrate evenly.\n\n'
                                  '3. Add sound to this at a comfortable pitch.\n\n'
                                  '4. Slide smoothly through different pitches.\n\n'
                                  '5. If your lips stop vibrating, gently rest your fingers on your cheeks.',
                        video: 'assets/videos/mowa_2.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish ? 'Żucie dźwięku' : 'Sound Chewing',
                        subtitle: isPolish
                            ? 'Metoda żuciowa Fröschelsa'
                            : 'Fröschels\' chewing method',
                        time: '45 sec',
                        instruction: isPolish
                            ? '1. Wyobraź sobie, że żujesz ogromny kawałek twardej gumy.\n\n'
                                  '2. Wykonuj przesadne, powolne ruchy żucia całą szczęką.\n\n'
                                  '3. Dodaj swobodne, mruczące dźwięki (np. "mniam, mniaaam").\n\n'
                                  '4. Eksperymentuj z wysokością i głośnością, utrzymując żucie.\n\n'
                                  '5. Zwróć uwagę, jak swobodnie i naturalnie wydobywa się Twój głos.'
                            : '1. Imagine you are chewing a huge piece of hard gum.\n\n'
                                  '2. Make exaggerated, slow chewing movements with your entire jaw.\n\n'
                                  '3. Add relaxed, humming sounds (e.g., "yum, yuuuum").\n\n'
                                  '4. Experiment with pitch and volume while maintaining the chewing motion.\n\n'
                                  '5. Notice how freely and naturally your voice emerges.',
                        video: 'assets/videos/mowa_3.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Opadające westchnienia'
                            : 'Descending Sighs',
                        subtitle: isPolish
                            ? 'Łagodne zejścia w dół skali'
                            : 'Gentle downward slides along the scale',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Weź swobodny wdech nosem.\n\n'
                                  '2. Wydaj z siebie głośne, leniwe westchnienie na samogłosce "A".\n\n'
                                  '3. Zacznij na umiarkowanie wysokim tonie i opadaj w dół.\n\n'
                                  '4. Pozwól, aby dźwięk w naturalny sposób zgasł na samym dole.\n\n'
                                  '5. Nie kontroluj barwy ani głośności — liczy się maksymalny luz.'
                            : '1. Take a relaxed breath in through your nose.\n\n'
                                  '2. Let out a loud, lazy sigh on the vowel "A".\n\n'
                                  '3. Start on a moderately high pitch and slide downward.\n\n'
                                  '4. Allow the sound to naturally fade out at the very bottom.\n\n'
                                  '5. Do not control the timbre or volume — maximum relaxation is what counts.',
                        video: 'assets/videos/mowa_4.mp4',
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
