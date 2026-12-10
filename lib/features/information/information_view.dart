/// Informational screen listing expandable FAQ and project background cards.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/information/information_tile.dart';

/// Displays educational voice-health and ML model articles as [InformationTile]s.
class InformationView extends StatefulWidget {
  /// Creates an [InformationView].
  const InformationView({super.key});

  /// Creates the state for this [InformationView].
  @override
  State<InformationView> createState() => _InformationViewState();
}

/// State for [InformationView].
class _InformationViewState extends State<InformationView> {
  /// Builds the scrollable scaffold of [InformationTile] sections.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: 'Dowiedz się więcej',
        titleENG: 'Learn more',
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                InformationTile(
                  titlePL: 'Dlaczego temat chorób głosu jest tak ważny?',
                  titleENG: 'Why do voice disorders matter?',
                  textPL:
                      'W 2024 roku w Polsce stwierdzono 2711 przypadków chorób zawodowych, '
                      'z czego 375 dotyczyło przewlekłych chorób narządu głosu (13,8%). '
                      'Aż 372 z nich odnotowano w sektorze edukacji.\n\n'
                      'Głos jest więc narzędziem pracy, którego przeciążenie niesie faktyczne '
                      'skutki. Już krótkie nagranie pozwala przyjrzeć się zmianom w jego brzmieniu.',
                  textENG:
                      'In 2024, 2,711 cases of occupational disease were recorded in Poland, '
                      'of which 375 were chronic voice disorders (13.8%). The education '
                      'sector accounted for 372 of those cases.\n\n'
                      'For people who rely on their voice at work, vocal strain has '
                      'actual consequences. Even a short recording makes it possible '
                      'to examine changes in vocal quality.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL:
                      'Jakie parametry są brane pod uwagę podczas oceny głosu?',
                  titleENG: 'Which features are used to assess voice health?',
                  textPL:
                      'F₀ (częstotliwość podstawowa) określa, ile razy na sekundę drgają '
                      'fałdy głosowe – przykładowo wartość 200 Hz odpowiada 200 drganiom '
                      'w ciągu sekundy.\n\n'
                      'Jitter opisuje nieregularność odstępów czasowych pomiędzy kolejnymi '
                      'cyklami drgań, natomiast Shimmer mierzy wahania ich amplitudy, czyli '
                      'siły poszczególnych drgań.\n\n'
                      'Wskaźnik HNR porównuje energię regularnej składowej głosu z energią '
                      'szumu. Im wyższa jego wartość, tym wyraźniej czysty dźwięk dominuje '
                      'nad szumem.',
                  textENG:
                      'F₀ (fundamental frequency) indicates how many times the vocal folds '
                      'vibrate per second — for instance, a value of 200 Hz corresponds to '
                      '200 vibrations per second.\n\n'
                      'Jitter measures variations in the time intervals between successive '
                      'vibrations, whereas Shimmer captures fluctuations in their amplitude, '
                      'or strength.\n\n'
                      'HNR compares the energy of the regular part of the voice with the '
                      'energy of noise. A higher HNR means the regular tonal sound dominates '
                      'more clearly over noise.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'Jak telefon zapisuje głos w postaci liczb?',
                  titleENG: 'How does a phone convert voice into numbers?',
                  textPL:
                      'Mikrofon przekształca zmiany ciśnienia powietrza w sygnał '
                      'elektryczny. Podczas nagrywania smartfon mierzy wartość tego '
                      'sygnału w równych odstępach czasu.\n\n'
                      'W aplikacji zastosowano częstotliwość próbkowania równą 16 kHz. '
                      'Oznacza to rejestrację 16 000 próbek na sekundę, czyli 80 000 próbek '
                      'dla pełnego, 5-sekundowego nagrania.',
                  textENG:
                      'A microphone converts variations in air pressure into an electrical '
                      'signal. During recording, the smartphone samples this signal at regular '
                      'intervals.\n\n'
                      'The app uses a sampling rate of 16 kHz, capturing 16,000 samples per '
                      'second — which equals 80,000 samples in a full five-second recording.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'Co przedstawia spektrogram melowy?',
                  titleENG: 'What does a mel spectrogram show?',
                  textPL:
                      'Spektrogram obrazuje, jakie częstotliwości występują w nagraniu '
                      'oraz jak zmieniają się one w czasie. Oś pozioma (od lewej do prawej) '
                      'reprezentuje czas, oś pionowa (od dołu do góry) odpowiada rosnącej '
                      'częstotliwości, a kolor odzwierciedla energię dźwięku w danym punkcie.\n\n'
                      'Skala melowa zapewnia wyższą rozdzielczość w zakresie niskich '
                      'częstotliwości, naśladując sposób działania ludzkiego słuchu.',
                  textENG:
                      'A spectrogram visualises which frequencies are present in a recording '
                      'and how they evolve over time. Time runs from left to right, '
                      'frequency increases from bottom to top, and colour intensity '
                      'represents the sound energy at each point.\n\n'
                      'The mel scale provides finer resolution at lower frequencies, '
                      'closely reflecting human hearing.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'Na jakich nagraniach trenowano model?',
                  titleENG: 'Which recordings were used to train the model?',
                  textPL:
                      'Z bazy Saarbrücken Voice Database wyselekcjonowano 23 921 nagrań '
                      'samogłosek „a”, „i” oraz „u”, pochodzących od 1658 osób. Zbiór '
                      'obejmował 7990 próbek głosu zdrowego oraz 15 931 próbek głosu '
                      'z zaburzeniami.',
                  textENG:
                      'A total of 23,921 recordings of the vowels “a”, “i” and “u” '
                      'from 1,658 speakers were selected from the Saarbrücken Voice Database. '
                      'The dataset comprised 7,990 healthy voice recordings and 15,931 '
                      'recordings of voices with disorders.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'Jak sieć neuronowa analizuje nagranie?',
                  titleENG: 'How does the neural network analyse a recording?',
                  textPL:
                      'Moduł analizy rozszerzonej wykorzystuje splotową sieć neuronową (CNN). '
                      'Nagranie jest przycinane lub uzupełniane do długości 3 sekund, a następnie '
                      'przekształcane w spektrogram melowy.\n\n'
                      'Cztery bloki splotowe wyszukują na spektrogramie wzorce wyuczone '
                      'podczas treningu. Na ich podstawie model przypisuje nagranie do jednej '
                      'z dwóch klas: głosu zdrowego lub głosu patologicznego.',
                  textENG:
                      'The advanced analysis mode relies on a convolutional neural network '
                      '(CNN). Each recording is first trimmed or padded to three seconds '
                      'and converted into a mel spectrogram.\n\n'
                      'Four convolutional blocks extract patterns learned during training. '
                      'Based on these features, the model classifies the recording into '
                      'one of two categories: a healthy voice or a pathological voice.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL:
                      'Jaką skuteczność osiągnął model w badaniach testowych?',
                  titleENG: 'How well did the model perform in testing?',
                  textPL:
                      'Model poddano ewaluacji w 5-krotnej walidacji krzyżowej na całym '
                      'oczyszczonym zbiorze 23 921 nagrań (1658 osób). Na poziomie mówcy, '
                      'przy progu przesiewowym 0,4142, wykrył 845 z 998 osób z zaburzeniami '
                      'głosu, osiągając czułość 84,74% (ROC-AUC 0,87).\n\n'
                      'Spośród 660 osób ze zdrowym głosem poprawnie rozpoznał 456 '
                      '(swoistość 69,13%), natomiast pozostałe 204 oznaczył jako podejrzane. '
                      'Przedstawione rezultaty dotyczą nagrań studyjnych z bazy SVD.',
                  textENG:
                      'The model was evaluated using 5-fold cross-validation on the full '
                      'cleaned dataset of 23,921 recordings (1,658 speakers). At the speaker '
                      'level, using the screening threshold of 0.4142, it detected 845 out '
                      'of 998 speakers with voice disorders, achieving a sensitivity of '
                      '84.74% (ROC-AUC 0.87).\n\n'
                      'Among the 660 healthy speakers, it correctly identified 456 '
                      '(69.13% specificity), while the remaining 204 were flagged. These '
                      'results were obtained on studio recordings from the SVD database.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'Dlaczego próg decyzyjny ma znaczenie?',
                  titleENG: 'Why does the decision threshold matter?',
                  textPL:
                      'Model przypisuje każdemu nagraniu wartość od 0 do 1 – im jest ona '
                      'wyższa, tym silniej próbka kojarzona jest z klasą głosów z zaburzeniami. '
                      'Obniżenie progu pozwala wykryć więcej zaburzeń, ale zwiększa liczbę '
                      'fałszywych alarmów.\n\n'
                      'Aby ograniczyć ten efekt, w aplikacji zastosowano dwa progi decyzyjne: '
                      '0,3505 oraz 0,6350. Wynik poniżej dolnego progu oznacza brak wykrytych '
                      'odchyleń, powyżej górnego wskazuje na możliwe nieprawidłowości, '
                      'a wartości pośrednie klasyfikowane są jako niejednoznaczne.',
                  textENG:
                      'The model assigns each recording a score between 0 and 1 — the higher '
                      'the score, the more strongly the recording is associated with the '
                      'voice disorder class. Lowering the threshold detects more disorders, '
                      'though at the cost of more false alarms.\n\n'
                      'To reduce this effect, the app uses two decision thresholds: 0.3505 '
                      'and 0.6350. A score below the lower threshold indicates no detected '
                      'deviations, above the upper threshold points to possible abnormalities, '
                      'and values in between are classified as inconclusive.',
                ),
                SizedBox(height: 20),

                InformationTile(
                  titlePL: 'O autorach',
                  titleENG: 'About the authors',
                  textPL:
                      'Aplikację opracowaliśmy w ramach projektu inżynierskiego realizowanego '
                      'pod kierunkiem prof. dr hab. inż. Andrzeja Czyżewskiego, łącząc analizę sygnału '
                      'głosowego oraz uczenie maszynowe w aplikacji mobilnej.\n\n'
                      'Aplikację wzbogaciliśmy również o ćwiczenia głosowe oraz narzędzia do śledzenia ich regularności.',
                  textENG:
                      'We developed this app as part of an engineering project supervised '
                      'by Professor Andrzej Czyżewski, DSc, Eng., combining voice signal analysis, '
                      'and machine learning into a mobile app.\n\n'
                      'We also equipped the app with '
                      'voice exercises and tools for tracking how regularly they are practised.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
