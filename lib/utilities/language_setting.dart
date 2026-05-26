import 'package:flutter/material.dart';

class LanguageState extends ChangeNotifier {
  Locale _currLanguage = const Locale('pl');

  Locale get locale => _currLanguage;

  void changeLanguage(Locale newLanguage) {
    switch (newLanguage.languageCode) {
      case 'pl':
        _currLanguage = const Locale('pl');
        break;
      case 'en':
        _currLanguage = const Locale('en');
        break;
      default:
        _currLanguage = const Locale('pl');
        break;
    }
    notifyListeners();
  }
}
