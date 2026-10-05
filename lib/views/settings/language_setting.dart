import 'dart:math';

import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'section_tile.dart';

class LanguageSetting extends StatefulWidget {
  const LanguageSetting({super.key});

  @override
  State<LanguageSetting> createState() => _LanguageSettingState();
}

class _LanguageSettingState extends State<LanguageSetting> {
  bool _scroll = false;
  final _scrollController = FixedExtentScrollController(initialItem: 6);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
  final proverbList = isPolish ? proverbPL : proverbENG;
  String currentLanguage = SettingsScope.of(context).appLanguage.languageCode;

  animateScroll();

    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        SectionTile(namePL: 'Język', nameENG: 'Language'),
        SizedBox(height: 16),
        SegmentedButton(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            backgroundColor: const Color(0xFFF3F4F6),
            foregroundColor: const Color(0xFF4B5563),
            selectedBackgroundColor: const Color(0xFFEA4941),
            selectedForegroundColor: Colors.white,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          segments: 
          <ButtonSegment<String>>[
            ButtonSegment<String>(
              value: 'en',
              label: Heading2Text(textPL: 'English', textENG: 'English'),
              icon: CountryFlag.fromCountryCode('gb', theme: ImageTheme(width: 30, height: 20)),
            ),
            ButtonSegment<String>(
              value: 'pl',
              label: Heading2Text(textPL: 'Polski', textENG: 'Polish'),
              icon: CountryFlag.fromCountryCode('pl', theme: ImageTheme(width: 30, height: 20)),
            ),
          ],
          selected: <String>{currentLanguage},
          onSelectionChanged: (Set<String> newSelection) {
            setState(() {
              currentLanguage = newSelection.first;
              SettingsScope.of(context).setLocale(Locale(currentLanguage), context);
              _scroll = true;
            });
          },
        ),
        const SizedBox(height: 16),
        AbsorbPointer(
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: 90.0,
          child: Align(
            alignment: Alignment.center,
            child: ListWheelScrollView.useDelegate(
            physics: const FixedExtentScrollPhysics(),
            diameterRatio: 0.7,
            itemExtent: 40,
            controller: _scrollController,
            childDelegate: ListWheelChildLoopingListDelegate(
              children: List<Widget>.generate(
                10,
                (index) => Heading2Text(textPL: proverbList[index % proverbList.length], textENG: proverbList[index % proverbList.length], color: const Color.fromARGB(255, 58, 62, 67)),
              ),
            ),
          ),)
        ),
        )
      ],
    ),
    );
  }

  void animateScroll() async {
    if (_scroll) {
      if (mounted) {
        await _scrollController.animateToItem(
          _scrollController.selectedItem + 10,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeIn,
        );
      }

      if (mounted) {
        await _scrollController.animateToItem(
          _scrollController.selectedItem + 6 + Random().nextInt(6),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutBack,
        );
      if (mounted) {    
        setState(() {
          _scroll = false;
        });
      }
      }
    }
  }
}