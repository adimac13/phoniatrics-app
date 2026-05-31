import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/excercise_V2_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class BreathingView extends StatelessWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const BreathingView({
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
                        title: isPolish
                            ? 'Oddychanie przeponowe'
                            : 'Diaphragmatic Breathing',
                        subtitle: isPolish
                            ? 'Świadomy oddech torem brzusznym'
                            : 'Conscious abdominal breathing',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Połóż się wygodnie na plecach z ugiętymi kolanami.\n\n'
                                  '2. Umieść jedną dłoń na brzuchu, drugą na klatce piersiowej.\n\n'
                                  '3. Weź powolny wdech nosem — poczuj jak brzuch unosi dłoń.\n\n'
                                  '4. Zrób powolny wydech ustami; brzuch powinien swobodnie opadać.\n\n'
                                  '5. Klatka piersiowa powinna pozostawać nieruchoma przez cały czas.'
                            : '1. Lie down comfortably on your back with your knees bent.\n\n'
                                  '2. Place one hand on your stomach and the other on your chest.\n\n'
                                  '3. Take a slow breath in through your nose — feel how your stomach lifts your hand.\n\n'
                                  '4. Exhale slowly through your mouth; your stomach should fall naturally.\n\n'
                                  '5. Your chest should remain completely still the entire time.',
                        video: 'assets/videos/breath_1.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish ? 'Syczenie węża' : 'Snake Hiss',
                        subtitle: isPolish
                            ? 'Kontrola strumienia powietrza'
                            : 'Airflow control',
                        time: '1,5 min',
                        instruction: isPolish
                            ? '1. Stań prosto w luźnej, swobodnej postawie.\n\n'
                                  '2. Zrób głęboki wdech torem przeponowym (w dolne żebra).\n\n'
                                  '3. Wypuszczaj powietrze, wydając z siebie ciągłe, jednostajne "ssss".\n\n'
                                  '4. Pilnuj, aby dźwięk nie słabł i nie drżał pod koniec wydechu.\n\n'
                                  '5. Powtarzaj, starając się z każdym razem wydłużyć czas syczenia.'
                            : '1. Stand straight in a loose, relaxed posture.\n\n'
                                  '2. Take a deep diaphragmatic breath (into your lower ribs).\n\n'
                                  '3. Release the air while making a continuous, steady "ssss" sound.\n\n'
                                  '4. Make sure the sound doesn\'t weaken or tremble at the end of the exhale.\n\n'
                                  '5. Repeat, trying to extend the hissing time with each attempt.',
                        video: 'assets/videos/breath_2.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Staccato oddechowe'
                            : 'Breathing Staccato',
                        subtitle: isPolish
                            ? 'Krótkie i ostre wydechy'
                            : 'Short and sharp exhales',
                        time: '45 sec',
                        instruction: isPolish
                            ? '1. Połóż dłonie na talii, obejmując dolne żebra.\n\n'
                                  '2. Zrób szybki wdech i wydmuchuj powietrze krótkim "fff".\n\n'
                                  '3. Przy każdym "fff" powinieneś czuć wyraźny skurcz mięśni brzucha.\n\n'
                                  '4. Przyspieszaj stopniowo tempo: fff — fff — fff — fff.\n\n'
                                  '5. Pamiętaj o luźnej szyi — pracuje wyłącznie tłocznia brzuszna.'
                            : '1. Place your hands on your waist, embracing your lower ribs.\n\n'
                                  '2. Take a quick breath in and blow the air out with a short "fff".\n\n'
                                  '3. With each "fff," you should feel a distinct contraction of your abdominal muscles.\n\n'
                                  '4. Gradually increase the tempo: fff — fff — fff — fff.\n\n'
                                  '5. Remember to keep your neck loose — only the abdominal press should be working.',
                        video: 'assets/videos/breath_3.mp4',
                        icon: Icons.arrow_forward_ios,
                        languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        title: isPolish
                            ? 'Liczenie na wydechu'
                            : 'Counting on the Exhale',
                        subtitle: isPolish
                            ? 'Wydłużanie fazy wydechowej'
                            : 'Lengthening the expiratory phase',
                        time: '1 min',
                        instruction: isPolish
                            ? '1. Weź spokojny, głęboki wdech przez nos.\n\n'
                                  '2. Zacznij liczyć na głos w równym, umiarkowanym tempie (1, 2, 3...).\n\n'
                                  '3. Mów na jednym wydechu, dopóki czujesz pełen komfort.\n\n'
                                  '4. Nie dobieraj powietrza i nie zaciskaj gardła na końcu.\n\n'
                                  '5. Odpocznij i spróbuj poprawić swój wynik w kolejnej próbie.'
                            : '1. Take a calm, deep breath in through your nose.\n\n'
                                  '2. Start counting out loud at a steady, moderate pace (1, 2, 3...).\n\n'
                                  '3. Speak on a single exhale as long as you feel completely comfortable.\n\n'
                                  '4. Do not take in extra air or tighten your throat at the end.\n\n'
                                  '5. Rest and try to improve your score on the next attempt.',
                        video: 'assets/videos/breath_4.mp4',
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
