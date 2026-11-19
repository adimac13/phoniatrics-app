import 'package:phoniatrics_app/features/exercises/exercise.dart';

const breathingExercises = [
  Exercise(
    id: 1,
    titlePL: 'Oddychanie przeponowe',
    titleENG: 'Diaphragmatic Breathing',
    subtitlePL: 'Świadomy oddech torem brzusznym',
    subtitleENG: 'Conscious abdominal breathing',
    instructionPL:
        '1. Połóż się wygodnie na plecach z ugiętymi kolanami.\n\n'
        '2. Umieść jedną dłoń na brzuchu, drugą na klatce piersiowej.\n\n'
        '3. Weź powolny wdech nosem — poczuj jak brzuch unosi dłoń.\n\n'
        '4. Zrób powolny wydech ustami; brzuch powinien swobodnie opadać.\n\n'
        '5. Klatka piersiowa powinna pozostawać nieruchoma przez cały czas.',
    instructionENG:
        '1. Lie down comfortably on your back with your knees bent.\n\n'
        '2. Place one hand on your stomach and the other on your chest.\n\n'
        '3. Take a slow breath in through your nose — feel how your stomach lifts your hand.\n\n'
        '4. Exhale slowly through your mouth; your stomach should fall naturally.\n\n'
        '5. Your chest should remain completely still the entire time.',
    time: '1 min',
    video: 'assets/videos/breath_1.mp4',
  ),
  Exercise(
    id: 2,
    titlePL: 'Syczenie węża',
    titleENG: 'Snake Hiss',
    subtitlePL: 'Kontrola strumienia powietrza',
    subtitleENG: 'Airflow control',
    instructionPL:
        '1. Stań prosto w luźnej, swobodnej postawie.\n\n'
        '2. Zrób głęboki wdech torem przeponowym (w dolne żebra).\n\n'
        '3. Wypuszczaj powietrze, wydając z siebie ciągłe, jednostajne "ssss".\n\n'
        '4. Pilnuj, aby dźwięk nie słabł i nie drżał pod koniec wydechu.\n\n'
        '5. Powtarzaj, starając się z każdym razem wydłużyć czas syczenia.',
    instructionENG:
        '1. Stand straight in a loose, relaxed posture.\n\n'
        '2. Take a deep diaphragmatic breath (into your lower ribs).\n\n'
        '3. Release the air while making a continuous, steady "ssss" sound.\n\n'
        '4. Make sure the sound doesn\'t weaken or tremble at the end of the exhale.\n\n'
        '5. Repeat, trying to extend the hissing time with each attempt.',
    time: '1,5 min',
    video: 'assets/videos/breath_2.mp4',
  ),
  Exercise(
    id: 3,
    titlePL: 'Staccato oddechowe',
    titleENG: 'Breathing Staccato',
    subtitlePL: 'Krótkie i ostre wydechy',
    subtitleENG: 'Short and sharp exhales',
    instructionPL:
        '1. Połóż dłonie na talii, obejmując dolne żebra.\n\n'
        '2. Zrób szybki wdech i wydmuchuj powietrze krótkim "fff".\n\n'
        '3. Przy każdym "fff" powinieneś czuć wyraźny skurcz mięśni brzucha.\n\n'
        '4. Przyspieszaj stopniowo tempo: fff — fff — fff — fff.\n\n'
        '5. Pamiętaj o luźnej szyi — pracuje wyłącznie tłocznia brzuszna.',
    instructionENG:
        '1. Place your hands on your waist, embracing your lower ribs.\n\n'
        '2. Take a quick breath in and blow the air out with a short "fff".\n\n'
        '3. With each "fff," you should feel a distinct contraction of your abdominal muscles.\n\n'
        '4. Gradually increase the tempo: fff — fff — fff — fff.\n\n'
        '5. Remember to keep your neck loose — only the abdominal press should be working.',
    time: '45 sec',
    video: 'assets/videos/breath_3.mp4',
  ),
  Exercise(
    id: 4,
    titlePL: 'Liczenie na wydechu',
    titleENG: 'Counting on the Exhale',
    subtitlePL: 'Wydłużanie fazy wydechowej',
    subtitleENG: 'Lengthening the expiratory phase',
    instructionPL:
        '1. Weź spokojny, głęboki wdech przez nos.\n\n'
        '2. Zacznij liczyć na głos w równym, umiarkowanym tempie (1, 2, 3...).\n\n'
        '3. Mów na jednym wydechu, dopóki czujesz pełen komfort.\n\n'
        '4. Nie dobieraj powietrza i nie zaciskaj gardła na końcu.\n\n'
        '5. Odpocznij i spróbuj poprawić swój wynik w kolejnej próbie.',
    instructionENG:
        '1. Take a calm, deep breath in through your nose.\n\n'
        '2. Start counting out loud at a steady, moderate pace (1, 2, 3...).\n\n'
        '3. Speak on a single exhale as long as you feel completely comfortable.\n\n'
        '4. Do not take in extra air or tighten your throat at the end.\n\n'
        '5. Rest and try to improve your score on the next attempt.',
    time: '1 min',
    video: 'assets/videos/breath_4.mp4',
  ),
  Exercise(
    id: 5,
    titlePL: 'Podtrzymanie samogłosek',
    titleENG: 'Sustaining vowels',
    subtitlePL: 'Podstawowe ćwiczenie oceny i treningu jakości fonacji',
    subtitleENG: 'Basic exercise for assessing and training voice quality',
    instructionPL:
        '1. Weź głęboki oddech przeponowy.\n\n'
        '2. Wydaj "aaaa" przez 10-15 sekund jednostajnie.\n\n'
        '3. Po krótkiej przerwie powtórz "eeee".\n\n'
        '4. Kontynuuj dla i-o-u.\n\n'
        '5. Utrzymuj stałą głośność przez cały czas.',
    instructionENG:
        '1. Take a deep diaphragmatic breath.\n\n'
        '2. Say "aaaa" steadily for 10–15 seconds.\n\n'
        '3. After a short pause, repeat "eeee".\n\n'
        '4. Continue with i-o-u.\n\n'
        '5. Maintain a constant volume throughout.',
    time: '1 min',
    video: '',
  ),
];
