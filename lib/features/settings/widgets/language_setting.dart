/// Settings card for switching the app language and animating a
/// fun-fact wheel.
library;

import 'dart:math';
import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/settings/fun_facts.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/settings/widgets/setting_title.dart';

/// Displays a language switcher and an animated wheel of voice fun
/// facts.
class LanguageSetting extends StatefulWidget {
  /// Creates a [LanguageSetting].
  const LanguageSetting({super.key});

  /// Creates the mutable state for [LanguageSetting].
  @override
  State<LanguageSetting> createState() => _LanguageSettingState();
}

/// State for [LanguageSetting].
class _LanguageSettingState extends State<LanguageSetting> {
  bool _scroll = false;
  final _scrollController = FixedExtentScrollController(initialItem: 6);

  /// Disposes the fun-fact wheel scroll controller.
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Builds the language segmented button and the looping fun-fact wheel.
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final funfactList = isPolish ? funfactPL : funfactENG;
    String currentLanguage = SettingsScope.of(context).appLanguage.languageCode;

    animateScroll(funfactList);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SettingTitle(
            titlePL: 'Język',
            titleENG: 'Language',
            subtitlePL: 'Wybierz język aplikacji',
            subtitleENG: 'Select app language',
            icon: Icon(
              Icons.translate_rounded,
              size: 27,
              color: Theme.of(context).primaryColor,
            ),
          ),

          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 250, 250, 250),
                selectedBackgroundColor: Theme.of(context).primaryColor
                    .withAlpha(130),
                side: const BorderSide(color: Color(0xFFE2E8F0)),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'en',
                  label: AppText.heading4(
                    textPL: 'English',
                    textENG: 'English',
                    color: const Color.fromARGB(255, 57, 55, 55),
                  ),
                  icon: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CountryFlag.fromCountryCode(
                      'gb',
                      theme: ImageTheme(width: 30, height: 20),
                    ),
                  ),
                ),
                ButtonSegment<String>(
                  value: 'pl',
                  label: AppText.heading4(
                    textPL: 'Polski',
                    textENG: 'Polish',
                    color: const Color.fromARGB(255, 57, 55, 55),
                  ),
                  icon: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CountryFlag.fromCountryCode(
                      'pl',
                      theme: ImageTheme(width: 30, height: 20),
                    ),
                  ),
                ),
              ],
              selected: <String>{currentLanguage},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  currentLanguage = newSelection.first;
                  SettingsScope.of(context)
                      .setLocale(Locale(currentLanguage), context);
                  _scroll = true;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.format_quote_rounded,
                size: 16,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 8),
              AppText.heading4(
                textPL: 'Ciekawostka',
                textENG: 'Fun Fact',
                color: Colors.grey,
              ),
            ],
          ),
          SizedBox(height: 8),
          AbsorbPointer(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width,
              height: 80.0,
              child: Align(
                alignment: Alignment.center,
                child: ListWheelScrollView.useDelegate(
                  physics: const FixedExtentScrollPhysics(),
                  diameterRatio: 1.1,
                  itemExtent: 70,
                  controller: _scrollController,
                  childDelegate: ListWheelChildLoopingListDelegate(
                    children: List<Widget>.generate(
                      10,
                      (index) => Container(
                        alignment: Alignment.center,
                        child: AppText.heading2(
                          textPL: funfactList[index % funfactList.length],
                          textENG: funfactList[index % funfactList.length],
                          color: const Color.fromARGB(255, 58, 62, 67),
                          fontStyle: FontStyle.italic,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Spins the fun-fact wheel to a random entry from [funfactList] after a
  /// language change.
  void animateScroll(List<String> funfactList) async {
    if (_scroll) {
      if (mounted) {
        await _scrollController.animateToItem(
          _scrollController.selectedItem + 10,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInBack,
        );
      }

      if (mounted) {
        await _scrollController.animateToItem(
          _scrollController.selectedItem + Random().nextInt(funfactList.length),
          duration: const Duration(milliseconds: 1500),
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
