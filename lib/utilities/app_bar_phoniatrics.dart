import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class AppBarPhoniatrics extends StatelessWidget implements PreferredSizeWidget{
  final String titlePL, titleENG;
  final LanguageState? languageState;

  const AppBarPhoniatrics({
    super.key,
    required this.titlePL,
    required this.titleENG,
    required this.languageState,
  });

  @override
  Widget build(BuildContext context) {
    final isPolish = languageState?.locale.languageCode == 'pl';

    return AppBar(
        title: TitleText(
          textPL: titlePL,
          textENG: titleENG,
          isPolish: isPolish,
          color: Colors.white,
        ),
        actions: [
          IconButton(
            icon: CountryFlag.fromCountryCode(
              isPolish ? 'gb' : 'pl',
              theme: ImageTheme(width: 50, height: 25),
            ),
            onPressed: () {
              if (languageState?.locale.languageCode == 'pl') {
                languageState?.changeLanguage(Locale('en'));
              } else if (languageState?.locale.languageCode == 'en'){
                languageState?.changeLanguage(Locale('pl'));
              }
                
            },
            tooltip: isPolish ? 'Zmiana języka' : 'Change language',
          ),
        ], 
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}