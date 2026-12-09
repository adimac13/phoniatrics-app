/// Predefined articulation exercise definitions.
library;

import 'package:phoniatrics_app/features/exercises/exercise.dart';

/// Articulation exercises.
const articulationExercises = [
  Exercise(
    id: 200,
    titlePL: 'Korkociąg',
    titleENG: 'The Corkscrew',
    subtitlePL: 'Ćwiczenie z przeszkodą',
    subtitleENG: 'Obstacle exercise',
    instructionPL:
        '1. Umieść czysty korek (lub kłykieć palca) między przednimi zębami.\n\n'
        '2. Przeczytaj na głos dowolny, krótki tekst.\n\n'
        '3. Staraj się wymawiać słowa maksymalnie wyraźnie, mimo przeszkody.\n\n'
        '4. Wyjmij korek po kilkudziesięciu sekundach pracy.\n\n'
        '5. Przeczytaj tekst ponownie — poczuj niesamowitą lekkość wymowy.',
    instructionENG:
        '1. Place a clean cork (or your knuckle) between your front teeth.\n\n'
        '2. Read any short text out loud.\n\n'
        '3. Try to pronounce the words as clearly as possible, despite the obstacle.\n\n'
        '4. Remove the cork after several dozen seconds of work.\n\n'
        '5. Read the text again — feel the incredible lightness of your pronunciation.',
    time: '1 min',
    requiresLanguage: true,
  ),
  Exercise(
    id: 201,
    titlePL: 'Gimnastyka języka',
    titleENG: 'Tongue Gymnastics',
    subtitlePL: 'Zwiększenie ruchomości narządu',
    subtitleENG: 'Increasing organ mobility',
    instructionPL:
        '1. Otwórz szeroko usta, nie ruszając przy tym żuchwą.\n\n'
        '2. Wysuń język maksymalnie w dół, w stronę brody.\n\n'
        '3. Skieruj czubek języka maksymalnie w górę, w stronę nosa.\n\n'
        '4. Oblizuj wargi dookoła ruchem okrężnym, powoli i dokładnie.\n\n'
        '5. Wypychaj językiem od wewnątrz na przemian lewy i prawy policzek.',
    instructionENG:
        '1. Open your mouth wide without moving your jaw.\n\n'
        '2. Stick your tongue out downwards as far as possible, towards your chin.\n\n'
        '3. Point the tip of your tongue upwards as far as possible, towards your nose.\n\n'
        '4. Lick your lips around in a circular motion, slowly and thoroughly.\n\n'
        '5. Push against your left and right cheek alternately from the inside with your tongue.',
    time: '45 sec',
  ),
  Exercise(
    id: 202,
    titlePL: 'Przesadne samogłoski',
    titleENG: 'Exaggerated Vowels',
    subtitlePL: 'Formowanie A-E-I-O-U',
    subtitleENG: 'Forming A-E-I-O-U',
    instructionPL:
        '1. Stań przed lustrem, aby kontrolować ruchy swojej twarzy.\n\n'
        '2. Wymawiaj bezgłośnie, z maksymalnym przesadzeniem: A-E-I-O-U.\n\n'
        '3. Przy "A" otwórz usta najszerzej jak potrafisz.\n\n'
        '4. Przy "U" zwiń wargi w ciasny, wysunięty do przodu dzióbek.\n\n'
        '5. Dodaj dźwięk i powtarzaj, pilnując wyraźnych zmian układu ust.',
    instructionENG:
        '1. Stand in front of a mirror to monitor your facial movements.\n\n'
        '2. Pronounce silently, with maximum exaggeration: A-E-I-O-U.\n\n'
        '3. On "A", open your mouth as wide as you can.\n\n'
        '4. On "U", purse your lips into a tight, forward-pointing pout.\n\n'
        '5. Add sound and repeat, ensuring clear changes in your mouth shape.',
    time: '1 min',
  ),
  Exercise(
    id: 203,
    titlePL: 'Spółgłoskowe staccato',
    titleENG: 'Consonant Staccato',
    subtitlePL: 'Wybuchowe P, T, K',
    subtitleENG: 'Plosives P, T, K',
    instructionPL:
        '1. Weź głęboki wdech przeponowy.\n\n'
        '2. Wymawiaj twardo i krótko ciąg sylab: pa-pa-pa, ta-ta-ta, ka-ka-ka.\n\n'
        '3. Skup się na mocnym, sprężystym ruchu warg (P) i języka (T, K).\n\n'
        '4. Zmieniaj tempo od wolnego do bardzo szybkiego.\n\n'
        '5. Zakończ wypowiadaniem trudnych zlepków, np.: ptka, bdga, czta.',
    instructionENG:
        '1. Take a deep diaphragmatic breath.\n\n'
        '2. Pronounce the following sequence of syllables firmly and shortly: pa-pa-pa, ta-ta-ta, ka-ka-ka.\n\n'
        '3. Focus on the strong, bouncy movement of your lips (P) and tongue (T, K).\n\n'
        '4. Change the tempo from slow to very fast.\n\n'
        '5. Finish by pronouncing difficult clusters, e.g.: ptka, bdga, czta.',
    time: '45 sec',
  ),
  Exercise(
    id: 204,
    titlePL: 'Ćwiczenie maseczki',
    titleENG: 'Mask Resonance',
    subtitlePL: 'Rezonans przodowy',
    subtitleENG: 'Forward facial resonance',
    instructionPL:
        '1. Dotknij palcami policzków i nosa.\n\n'
        '2. Zanucaj "mmmm" — poczuj wibracje.\n\n'
        '3. Otwórz usta: "mmmaaaaa" — zachowaj wibracje.\n\n'
        '4. Czytaj zdania, kierując głos ku masce.\n\n'
        '5. Cel: słyszalny bez wysiłku na 10 metrów.',
    instructionENG:
        '1. Touch your cheeks and nose with your fingertips.\n\n'
        '2. Hum "mmmm" — feel the vibration.\n\n'
        '3. Open your mouth: "mmmaaaaa" — keep the vibration.\n\n'
        '4. Read sentences directing your voice into the mask of the face.\n\n'
        '5. Goal: effortless audibility up to 10 meters.',
    time: '1,5 min',
  ),
  Exercise(
    id: 205,
    titlePL: 'Fonacja staccato',
    titleENG: 'Staccato Phonation',
    subtitlePL: 'Miękki napad głosowy',
    subtitleENG: 'Soft vocal onset',
    instructionPL:
        '1. Ćwicz "ha-ha-ha" — krótkie wyraźne ataki.\n\n'
        '2. Przejdź do "haaaaa" z łagodnym startem.\n\n'
        '3. Porównaj odczucie — miękki start nie boli.\n\n'
        '4. Ćwicz zmianę: twardy→miękki→twardy.\n\n'
        '5. Cel: wyłącznie miękki napad w codziennej mowie.',
    instructionENG:
        '1. Practice "ha-ha-ha" — short, clear onsets.\n\n'
        '2. Transition to "haaaaa" with a gentle start.\n\n'
        '3. Compare the sensation — a soft onset does not hurt.\n\n'
        '4. Practice switching: hard→soft→hard.\n\n'
        '5. Goal: exclusively soft vocal onset in everyday speech.',
    time: '1,5 min',
  ),
];
