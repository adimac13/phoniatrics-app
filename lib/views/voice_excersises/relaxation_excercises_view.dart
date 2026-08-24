import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/excercise_V2_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class RelaxationExcercisesView extends StatelessWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const RelaxationExcercisesView({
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
                        title: isPolish ? 'Swobodne ziewanie' : 'Free Yawning',
                        subtitle: isPolish
                            ? 'Otwarcie przestrzeni gardła'
                            : 'Opening the throat space',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Opuść luźno żuchwę, rozluźnij czoło i zamknij oczy.\n\n'
                                  '2. Wywołaj sztuczne ziewnięcie, nabierając głęboko powietrza.\n\n'
                                  '3. Pozwól, aby na wydechu pojawił się zrelaksowany dźwięk.\n\n'
                                  '4. Poczuj, jak poszerza się przestrzeń z tyłu Twojego gardła.\n\n'
                                  '5. Powtórz kilka razy, aż ziewanie stanie się w pełni szczere.'
                            : '1. Drop your jaw loosely, relax your forehead, and close your eyes.\n\n'
                                  '2. Induce a fake yawn by taking a deep breath in.\n\n'
                                  '3. Allow a relaxed sound to emerge on the exhale.\n\n'
                                  '4. Feel how the space at the back of your throat widens.\n\n'
                                  '5. Repeat several times until the yawn becomes completely genuine.',
                        video: 'assets/videos/relaks_1.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Masaż obręczy barkowej'
                            : 'Shoulder Girdle Massage',
                        subtitle: isPolish
                            ? 'Uwalnianie napięć zewnętrznych'
                            : 'Releasing external tension',
                        time: '1,5 min',
                        instruction: isPolish
                            ? '1. Stań swobodnie i opuść barki maksymalnie w dół.\n\n'
                                  '2. Wykonuj powolne, obszerne krążenia ramion do tyłu.\n\n'
                                  '3. Użyj opuszków palców, aby delikatnie rozmasować kark.\n\n'
                                  '4. Wykonaj powolne półobroty głową od lewego do prawego ramienia.\n\n'
                                  '5. Weź wdech, a na wydechu luźno opuść głowę na klatkę piersiową.'
                            : '1. Stand comfortably and drop your shoulders down as far as possible.\n\n'
                                  '2. Do slow, wide arm circles backwards.\n\n'
                                  '3. Use your fingertips to gently massage the back of your neck.\n\n'
                                  '4. Perform slow head half-rolls from the left to the right shoulder.\n\n'
                                  '5. Take a breath in, and on the exhale, drop your head loosely onto your chest.',
                        video: 'assets/videos/relaks_2.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish ? 'Bezwładna żuchwa' : 'Loose Jaw',
                        subtitle: isPolish
                            ? 'Eliminacja zacisku szczęki'
                            : 'Eliminating jaw clenching',
                        time: '45 sec',
                        instruction: isPolish
                            ? '1. Połóż dłonie płasko na policzkach, czując stawy tuż przed uszami.\n\n'
                                  '2. Pozwól żuchwie opaść bezwładnie w dół pod wpływem grawitacji.\n\n'
                                  '3. Nie używaj mięśni, niech zadziała wyłącznie ciężar brody.\n\n'
                                  '4. Poruszaj bardzo delikatnie żuchwą na boki, szukając luzu.\n\n'
                                  '5. Utrzymaj tę pozycję i wydaj z siebie ciche, kojące "aaaa".'
                            : '1. Place your hands flat on your cheeks, feeling the joints just in front of your ears.\n\n'
                                  '2. Let your jaw drop limply downwards under the influence of gravity.\n\n'
                                  '3. Do not use your muscles; let only the weight of your chin do the work.\n\n'
                                  '4. Move your jaw very gently from side to side, looking for looseness.\n\n'
                                  '5. Maintain this position and let out a quiet, soothing "aaaa".',
                        video: 'assets/videos/relaks_3.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Pozycja szmacianej lalki'
                            : 'Ragdoll Position',
                        subtitle: isPolish
                            ? 'Całkowity reset ciała'
                            : 'Complete body reset',
                        time: '1,5 min',
                        instruction: isPolish
                            ? '1. Stań na lekko ugiętych kolanach, stopy na szerokość bioder.\n\n'
                                  '2. Zroluj kręgosłup powoli w dół, zaczynając od opuszczenia głowy.\n\n'
                                  '3. Opuść ręce i tułów całkowicie bezwładnie w stronę podłogi.\n\n'
                                  '4. Pooddychaj głęboko do pleców, czując jak rozszerzają się żebra.\n\n'
                                  '5. Bardzo powoli wróć do pionu, kręg po kręgu (głowa na końcu).'
                            : '1. Stand with slightly bent knees, feet hip-width apart.\n\n'
                                  '2. Slowly roll your spine down, starting by dropping your head.\n\n'
                                  '3. Let your arms and torso hang completely limply towards the floor.\n\n'
                                  '4. Breathe deeply into your back, feeling your ribs expand.\n\n'
                                  '5. Very slowly roll back up to a standing position, vertebra by vertebra (head comes up last).',
                        video: 'assets/videos/relaks_4.mp4',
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
