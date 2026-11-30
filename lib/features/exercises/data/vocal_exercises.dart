import 'package:phoniatrics_app/features/exercises/exercise.dart';

const vocalExercises = [
  Exercise(
    id: 100,
    titlePL: 'Mruczando (Humming)',
    titleENG: 'Humming',
    subtitlePL: 'Delikatny masaż strun głosowych',
    subtitleENG: 'Gentle massage of the vocal cords',
    instructionPL:
        '1. Zamknij usta, ale zęby trzymaj lekko rozchylone.\n\n'
        '2. Zacznij delikatnie mruczeć "mmm" w wygodnym, średnim rejestrze.\n\n'
        '3. Poczuj łaskotanie i wibracje na wargach oraz w okolicach nosa.\n\n'
        '4. Powoli moduluj wysokość dźwięku w górę i w dół.\n\n'
        '5. Jeśli czujesz napięcie w gardle, ścisz dźwięk i rozluźnij szczękę.',
    instructionENG:
        '1. Close your lips, but keep your teeth slightly apart.\n\n'
        '2. Begin to gently hum an "mmm" in a comfortable, middle register.\n\n'
        '3. Feel the tickling and vibrations on your lips and around your nose.\n\n'
        '4. Slowly modulate the pitch up and down.\n\n'
        '5. If you feel tension in your throat, lower the volume and relax your jaw.',
    time: '1 min',
    video: 'assets/videos/mowa_1.mp4',
  ),
  Exercise(
    id: 101,
    titlePL: 'Trill wargowy',
    titleENG: 'Lip Trill',
    subtitlePL: 'Motorek wargami z fonacją',
    subtitleENG: 'Motorboat sound with phonation',
    instructionPL:
        '1. Złącz luźno wargi i zrelaksuj policzki.\n\n'
        '2. Wypuść powietrze tak, aby wargi zaczęły równomiernie drżeć.\n\n'
        '3. Dodaj do tego dźwięk na wygodnej wysokości.\n\n'
        '4. Przechodź przez różne wysokości dźwięków płynnym ślizgiem.\n\n'
        '5. Jeśli wargi przestają drżeć, oprzyj palce delikatnie na policzkach.',
    instructionENG:
        '1. Bring your lips together loosely and relax your cheeks.\n\n'
        '2. Release air so that your lips begin to vibrate evenly.\n\n'
        '3. Add sound to this at a comfortable pitch.\n\n'
        '4. Slide smoothly through different pitches.\n\n'
        '5. If your lips stop vibrating, gently rest your fingers on your cheeks.',
    time: '1 min',
    video: 'assets/videos/mowa_2.mp4',
  ),
  // Exercise(
  //   id: 102,
  //   titlePL: 'Żucie dźwięku',
  //   titleENG: 'Sound Chewing',
  //   subtitlePL: 'Metoda żuciowa Fröschelsa',
  //   subtitleENG: 'Fröschels\' chewing method',
  //   instructionPL:
  //       '1. Wyobraź sobie, że żujesz ogromny kawałek twardej gumy.\n\n'
  //       '2. Wykonuj przesadne, powolne ruchy żucia całą szczęką.\n\n'
  //       '3. Dodaj swobodne, mruczące dźwięki (np. "mniam, mniaaam").\n\n'
  //       '4. Eksperymentuj z wysokością i głośnością, utrzymując żucie.\n\n'
  //       '5. Zwróć uwagę, jak swobodnie i naturalnie wydobywa się Twój głos.',
  //   instructionENG:
  //       '1. Imagine you are chewing a huge piece of hard gum.\n\n'
  //       '2. Make exaggerated, slow chewing movements with your entire jaw.\n\n'
  //       '3. Add relaxed, humming sounds (e.g., "yum, yuuuum").\n\n'
  //       '4. Experiment with pitch and volume while maintaining the chewing motion.\n\n'
  //       '5. Notice how freely and naturally your voice emerges.',
  //   time: '45 sec',
  //   video: 'assets/videos/mowa_3.mp4',
  // ), Commented out as it was doubled in relaxation exercises
  Exercise(
    id: 103,
    titlePL: 'Opadające westchnienia',
    titleENG: 'Descending Sighs',
    subtitlePL: 'Łagodne zejścia w dół skali',
    subtitleENG: 'Gentle downward slides along the scale',
    instructionPL:
        '1. Weź swobodny wdech nosem.\n\n'
        '2. Wydaj z siebie głośne, leniwe westchnienie na samogłosce "A".\n\n'
        '3. Zacznij na umiarkowanie wysokim tonie i opadaj w dół.\n\n'
        '4. Pozwól, aby dźwięk w naturalny sposób zgasł na samym dole.\n\n'
        '5. Nie kontroluj barwy ani głośności — liczy się maksymalny luz.',
    instructionENG:
        '1. Take a relaxed breath in through your nose.\n\n'
        '2. Let out a loud, lazy sigh on the vowel "A".\n\n'
        '3. Start on a moderately high pitch and slide downward.\n\n'
        '4. Allow the sound to naturally fade out at the very bottom.\n\n'
        '5. Do not control the timbre or volume — maximum relaxation is what counts.',
    time: '1 min',
    video: 'assets/videos/mowa_4.mp4',
  ),
  Exercise(
    id: 104,
    titlePL: 'Glissando – portamento',
    titleENG: 'Glissando – portamento',
    subtitlePL: 'Płynne przejście tonu',
    subtitleENG: 'Smooth pitch glide',
    instructionPL:
        '1. Zacznij od wygodnego niskiego tonu.\n\n'
        '2. Płynnie podnoś ton na "iii" bez skoków.\n\n'
        '3. Dotrzyj do górnej granicy zakresu.\n\n'
        '4. Zejdź równie płynnie z powrotem.\n\n'
        '5. Nie forsuj — zatrzymaj się przed bólem.',
    instructionENG:
        '1. Start on a comfortable low pitch.\n\n'
        '2. Smoothly glide upward on "eee" without pitch jumps.\n\n'
        '3. Reach the top of your comfortable vocal range.\n\n'
        '4. Glide back down just as smoothly.\n\n'
        '5. Do not strain — stop before feeling any pain or discomfort.',
    time: '1 min',
    video: '',
  ),
  Exercise(
    id: 105,
    titlePL: 'Ćwiczenie syreny',
    titleENG: 'Siren Exercise',
    subtitlePL: 'Naśladowanie karetki',
    subtitleENG: 'Ambulance sound imitation',
    instructionPL:
        '1. Zacznij od środkowego tonu zakresu.\n\n'
        '2. Wydaj "niii" i podjedź do góry jak syrena.\n\n'
        '3. Zejdź do "naaaa" przy schodzeniu w dół.\n\n'
        '4. Zwiększaj zakres stopniowo.\n\n'
        '5. 10 powtórzeń — idealna rozgrzewka.',
    instructionENG:
        '1. Start at a comfortable middle pitch.\n\n'
        '2. Make a "neee" sound and glide upwards like a siren.\n\n'
        '3. Switch to "naaa" as you glide back down.\n\n'
        '4. Gradually widen the pitch range.\n\n'
        '5. 10 repetitions — an ideal warm-up.',
    time: '1 min',
    video: '',
  ),
];
