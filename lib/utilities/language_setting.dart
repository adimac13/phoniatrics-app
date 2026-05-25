import 'package:flutter/material.dart';

class LanguageState extends ChangeNotifier{
  Locale _currLanguage = const Locale('pl');

  Locale get locale => _currLanguage;

  void changeLanguage(Locale new_language){
    switch (new_language.languageCode){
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