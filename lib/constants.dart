import 'package:phoniatrics_app/utilities/exercise.dart';

// Constants for prevention view
const daysPL = ['Pn', 'Wt', 'Śr', 'Czw', 'Pt', 'Sob', 'Nd'];
const daysEN = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// Constants for voice analysis view
const maxSamples = 80000; // max 5 seconds at 16kHz

// Constants for exercises view
// The exercises' id is beginning with multiple of hundred for each category to
// enable the scalability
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
  Exercise(
    id: 102,
    titlePL: 'Żucie dźwięku',
    titleENG: 'Sound Chewing',
    subtitlePL: 'Metoda żuciowa Fröschelsa',
    subtitleENG: 'Fröschels\' chewing method',
    instructionPL:
        '1. Wyobraź sobie, że żujesz ogromny kawałek twardej gumy.\n\n'
        '2. Wykonuj przesadne, powolne ruchy żucia całą szczęką.\n\n'
        '3. Dodaj swobodne, mruczące dźwięki (np. "mniam, mniaaam").\n\n'
        '4. Eksperymentuj z wysokością i głośnością, utrzymując żucie.\n\n'
        '5. Zwróć uwagę, jak swobodnie i naturalnie wydobywa się Twój głos.',
    instructionENG:
        '1. Imagine you are chewing a huge piece of hard gum.\n\n'
        '2. Make exaggerated, slow chewing movements with your entire jaw.\n\n'
        '3. Add relaxed, humming sounds (e.g., "yum, yuuuum").\n\n'
        '4. Experiment with pitch and volume while maintaining the chewing motion.\n\n'
        '5. Notice how freely and naturally your voice emerges.',
    time: '45 sec',
    video: 'assets/videos/mowa_3.mp4',
  ),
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
    video: 'assets/videos/artykulacja_1.mp4',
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
    video: 'assets/videos/artykulacja_2.mp4',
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
    video: 'assets/videos/artykulacja_3.mp4',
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
    video: 'assets/videos/artykulacja_4.mp4',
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
    video: '',
  ),
];

const relaxationExercises = [
  Exercise(
    id: 300,
    titlePL: 'Swobodne ziewanie',
    titleENG: 'Free Yawning',
    subtitlePL: 'Otwarcie przestrzeni gardła',
    subtitleENG: 'Opening the throat space',
    instructionPL:
        '1. Opuść luźno żuchwę, rozluźnij czoło i zamknij oczy.\n\n'
        '2. Wywołaj sztuczne ziewnięcie, nabierając głęboko powietrza.\n\n'
        '3. Pozwól, aby na wydechu pojawił się zrelaksowany dźwięk.\n\n'
        '4. Poczuj, jak poszerza się przestrzeń z tyłu Twojego gardła.\n\n'
        '5. Powtórz kilka razy, aż ziewanie stanie się w pełni szczere.',
    instructionENG:
        '1. Drop your jaw loosely, relax your forehead, and close your eyes.\n\n'
        '2. Induce a fake yawn by taking a deep breath in.\n\n'
        '3. Allow a relaxed sound to emerge on the exhale.\n\n'
        '4. Feel how the space at the back of your throat widens.\n\n'
        '5. Repeat several times until the yawn becomes completely genuine.',
    time: '1 min',
    video: 'assets/videos/relaks_1.mp4',
  ),
  Exercise(
    id: 301,
    titlePL: 'Masaż obręczy barkowej',
    titleENG: 'Shoulder Girdle Massage',
    subtitlePL: 'Uwalnianie napięć zewnętrznych',
    subtitleENG: 'Releasing external tension',
    instructionPL:
        '1. Stań swobodnie i opuść barki maksymalnie w dół.\n\n'
        '2. Wykonuj powolne, obszerne krążenia ramion do tyłu.\n\n'
        '3. Użyj opuszków palców, aby delikatnie rozmasować kark.\n\n'
        '4. Wykonaj powolne półobroty głową od lewego do prawego ramienia.\n\n'
        '5. Weź wdech, a na wydechu luźno opuść głowę na klatkę piersiową.',
    instructionENG:
        '1. Stand comfortably and drop your shoulders down as far as possible.\n\n'
        '2. Do slow, wide arm circles backwards.\n\n'
        '3. Use your fingertips to gently massage the back of your neck.\n\n'
        '4. Perform slow head half-rolls from the left to the right shoulder.\n\n'
        '5. Take a breath in, and on the exhale, drop your head loosely onto your chest.',
    time: '1,5 min',
    video: 'assets/videos/relaks_2.mp4',
  ),
  Exercise(
    id: 302,
    titlePL: 'Bezwładna żuchwa',
    titleENG: 'Loose Jaw',
    subtitlePL: 'Eliminacja zacisku szczęki',
    subtitleENG: 'Eliminating jaw clenching',
    instructionPL:
        '1. Połóż dłonie płasko na policzkach, czując stawy tuż przed uszami.\n\n'
        '2. Pozwól żuchwie opaść bezwładnie w dół pod wpływem grawitacji.\n\n'
        '3. Nie używaj mięśni, niech zadziała wyłącznie ciężar brody.\n\n'
        '4. Poruszaj bardzo delikatnie żuchwą na boki, szukając luzu.\n\n'
        '5. Utrzymaj tę pozycję i wydaj z siebie ciche, kojące "aaaa".',
    instructionENG:
        '1. Place your hands flat on your cheeks, feeling the joints just in front of your ears.\n\n'
        '2. Let your jaw drop limply downwards under the influence of gravity.\n\n'
        '3. Do not use your muscles; let only the weight of your chin do the work.\n\n'
        '4. Move your jaw very gently from side to side, looking for looseness.\n\n'
        '5. Maintain this position and let out a quiet, soothing "aaaa".',
    time: '45 sec',
    video: 'assets/videos/relaks_3.mp4',
  ),
  Exercise(
    id: 303,
    titlePL: 'Pozycja szmacianej lalki',
    titleENG: 'Ragdoll Position',
    subtitlePL: 'Całkowity reset ciała',
    subtitleENG: 'Complete body reset',
    instructionPL:
        '1. Stań na lekko ugiętych kolanach, stopy na szerokość bioder.\n\n'
        '2. Zroluj kręgosłup powoli w dół, zaczynając od opuszczenia głowy.\n\n'
        '3. Opuść ręce i tułów całkowicie bezwładnie w stronę podłogi.\n\n'
        '4. Pooddychaj głęboko do pleców, czując jak rozszerzają się żebra.\n\n'
        '5. Bardzo powoli wróć do pionu, kręg po kręgu (głowa na końcu).',
    instructionENG:
        '1. Stand with slightly bent knees, feet hip-width apart.\n\n'
        '2. Slowly roll your spine down, starting by dropping your head.\n\n'
        '3. Let your arms and torso hang completely limply towards the floor.\n\n'
        '4. Breathe deeply into your back, feeling your ribs expand.\n\n'
        '5. Very slowly roll back up to a standing position, vertebra by vertebra (head comes up last).',
    time: '1,5 min',
    video: 'assets/videos/relaks_4.mp4',
  ),
  Exercise(
    id: 304,
    titlePL: 'Metoda żuciowa Fröschelsa',
    titleENG: 'Fröschels\' Chewing Method',
    subtitlePL: 'Naturalny rezonans ustny',
    subtitleENG: 'Natural oral resonance',
    instructionPL:
        '1. Zacznij żuć jak gdybyś jadł kanapkę.\n\n'
        '2. Dodaj głos — tworzą się przypadkowe dźwięki.\n\n'
        '3. Przekształcaj to w ciągły dźwięk.\n\n'
        '4. Mów "jum-jum-jum" z przesadzonymi ruchami.\n\n'
        '5. Powtarzaj w zdaniach dla utrwalenia swobody.',
    instructionENG:
        '1. Start chewing as if you were eating a sandwich.\n\n'
        '2. Add voice — random sounds will form.\n\n'
        '3. Transform this into a continuous sound.\n\n'
        '4. Say "yum-yum-yum" with exaggerated movements.\n\n'
        '5. Repeat in sentences to reinforce ease and freedom.',
    time: '1 min',
    video: '',
  ),
];

// Constants for settings view

const funfactPL = [
  "Twój głos jest tak samo unikalny jak linie papilarne.",
  "Fałdy głosowe mogą drgać ponad tysiąc razy na sekundę.",
  "Szepty obciążają struny głosowe bardziej niż normalna mowa.",
  "Własny głos brzmi inaczej na nagraniach przez przewodnictwo kostne.",
  "Ziewanie naturalnie rozluźnia napięte mięśnie krtani.",
  "Męski głos jest niższy przez dłuższe i grubsze fałdy głosowe.",
  "Kobiety mówią średnio o pełną oktawę wyżej niż mężczyźni.",
  "Odwodnienie organizmu natychmiast pogarsza elastyczność głosu.",
  "Chrząkanie jest szkodliwe, bo gwałtownie uderza o siebie fałdy głosowe.",
  "Stres i emocje natychmiast zaciskają mięśnie wokół krtani.",
  "Uśmiech podczas mówienia jest wyraźnie słyszalny w barwie głosu.",
  "Głos brzmi najniżej rano przez nocny lekki obrzęk tkanek.",
  "Jabłko Adama to po prostu chroniąca struny chrząstka tarczowata.",
  "Śpiewacy operowi potrafią przebić się przez głośność całej orkiestry.",
  "Siła głosu zależy od pracy przepony, a nie od gardła.",
  "Mruczenie to jedno z najszybszych ćwiczeń rozgrzewających aparat mowy.",
  "Ludzkie fałdy głosowe mają zaledwie kilkanaście milimetrów długości.",
  "Mutacja u nastolatków wynika z gwałtownego wzrostu samej krtani.",
  "Głos traci elastyczność i siłę wraz ze starzeniem się mięśni.",
];

const funfactENG = [
  "Your voice is as unique as your fingerprints.",
  "Vocal folds can vibrate over a thousand times per second.",
  "Whispering strains vocal cords more than normal speech.",
  "Your voice sounds different on recordings due to bone conduction.",
  "Yawning naturally relaxes tense laryngeal muscles.",
  "Male voices are deeper due to longer, thicker vocal folds.",
  "Women speak about an octave higher than men on average.",
  "Dehydration immediately impairs vocal cord flexibility.",
  "Throat clearing is harmful as it slams the vocal folds together.",
  "Stress and emotion immediately tighten the muscles around the larynx.",
  "Smiling while speaking is audibly detectable in vocal tone.",
  "The voice is lowest in the morning due to mild overnight tissue swelling.",
  "The Adam's apple is simply the thyroid cartilage protecting the cords.",
  "Opera singers can acoustically project over an entire orchestra.",
  "Voice strength depends on the work of the diaphragm, not the throat itself.",
  "Humming is one of the fastest vocal warm-up exercises.",
  "Human vocal folds are only around ten to twenty millimeters long.",
  "Teenage voice cracking occurs due to rapid growth of the larynx.",
  "The voice loses elasticity and power as vocal muscles age.",
];
