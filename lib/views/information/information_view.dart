import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/views/information/information_tile.dart';

class InformationView extends StatefulWidget {
  const InformationView({super.key});

  @override
  State<InformationView> createState() => _InformationViewState();
}

class _InformationViewState extends State<InformationView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: 'Dowiedz się więcej',
        titleENG: 'Learn more',
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              SettingsScope.of(context).color1.color,
              SettingsScope.of(context).color2.color,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const InformationTile(
                  titlePL: "Dlaczego temat chorób głosu jest taki ważny?",
                  titleENG: "Why is the topic of voice disorders so important?",
                  textPL: "Zaburzenia głosu dotykają około 17–30% społeczeństwa i nawet 46% osób zawodowo wykorzystujących głos, takich jak nauczyciele i wokaliści. Powodują one utrudnienia w komunikacji oraz znaczne koszty opieki zdrowotnej. Wczesne, nieinwazyjne badania przesiewowe z wykorzystaniem technologii cyfrowej pozwalają lekarzom na obiektywną ocenę funkcji głosowych, umożliwiając szybką interwencję medyczną i zapobiegając długotrwałym uszkodzeniom głosu.",
                  textENG: "Voice disorders affect roughly 17–30% of the general population and up to 46% of occupational voice users, such as teachers and singers, causing impaired communication and substantial healthcare costs. Early, non-invasive digital screening allows clinicians to evaluate vocal function objectively, enabling timely medical intervention and preventing long-term vocal damage.",
                ),
                const SizedBox(height: 20),
                const InformationTile(
                  titlePL: "Co jest brane pod uwagę podczas oceny zdrowia głosu?",
                  titleENG: "What is considered when assessing voice health?",
                  textPL: "MFCC (współczynniki cepstralne częstotliwości Melowskich): Odzwierciedlają kształt akustyczny dróg głosowych niezależnie od drgań fałdów głosowych.\n\n"
                      "Jitter: Ilościowo określa wahania częstotliwości podstawowej między kolejnymi cyklami, mierząc niestabilność wysokości dźwięku.\n\n"
                      "Shimmer: Mierzy zmienność amplitudy mowy między kolejnymi cyklami, odzwierciedlając niestabilność głośności.\n\n"
                      "HNR (Harmonics-to-Noise Ratio): Ocenia stosunek energii harmonicznej do szumu turbulentnego spowodowanego niepełnym zamknięciem głośni.\n\n"
                      "CPPS (Smoothed Cepstral Peak Prominence): Mierzy ogólną okresowość głosu oraz nasilenie dysfonii zarówno w przypadku długich samogłosek, jak i mowy ciągłej.\n\n",
                  textENG: "MFCC (Mel-Frequency Cepstral Coefficients): Captures the acoustic shape of the vocal tract independently of vocal fold vibration.\n\n"
                      "Jitter: Quantifies cycle-to-cycle fluctuations in fundamental frequency, measuring pitch instability.\n\n"
                      "Shimmer: Measures cycle-to-cycle variation in speech amplitude, reflecting loudness instability.\n\n"
                      "HNR (Harmonics-to-Noise Ratio): Evaluates the ratio of harmonic energy to turbulent noise caused by incomplete glottal closure.\n\n"
                      "CPPS (Smoothed Cepstral Peak Prominence): Measures overall voice periodicity and dysphonia severity across both sustained vowels and continuous speech.",
                ),
                const SizedBox(height: 20),
                const InformationTile(
                  titlePL: "O autorach",
                  titleENG: "About the authors",
                  textPL: "Aplikacja powstała w ramach projektu inżynierskiego realizowanego pod kierunkiem prof. dr. hab. inż. Andrzeja Czyżewskiego. Łączymy sztuczną inteligencję z cyfrowym przetwarzaniem sygnałów, by zaoferować szybkie i bezinwazyjne narzędzie do oceny jakości Twojego głosu. Chcemy, aby współczesna technologia pomagała w codziennym dbaniu o zdrowie głosu i zachęcała do wczesnej konsultacji ze specjalistą.",
                  textENG: "The application was developed as part of an engineering project under the supervision of Prof. Andrzej Czyżewski. We combine artificial intelligence with digital signal processing to offer a fast and non-invasive tool for assessing the quality of your voice. We aim for modern technology to assist in daily voice health care and encourage early consultation with a specialist.",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
