import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class AppBarPhoniatrics extends StatelessWidget implements PreferredSizeWidget{
  final String titlePL, titleENG;

  const AppBarPhoniatrics({
    super.key,
    required this.titlePL,
    required this.titleENG,
  });

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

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
              if (isPolish){
                SettingsScope.of(context).setLocale(Locale('en'));
              } else {
                SettingsScope.of(context).setLocale(Locale('pl'));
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