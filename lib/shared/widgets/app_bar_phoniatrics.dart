/// Custom app bar with a title that smoothly auto-scrolls when overflowing.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

import 'dart:async';

/// Preferred-size [AppBar] displaying a title ([titlePL]/[titleENG])
/// with periodic horizontal auto-scrolling.
class AppBarPhoniatrics extends StatefulWidget implements PreferredSizeWidget {
  final String titlePL, titleENG;

  /// Creates an app bar with Polish [titlePL] and English [titleENG] titles.
  const AppBarPhoniatrics({
    super.key,
    required this.titlePL,
    required this.titleENG,
  });

  /// Creates the mutable state managing title auto-scrolling.
  @override
  State<AppBarPhoniatrics> createState() => _AppBarPhoniatricsState();

  /// Returns the standard toolbar height ([kToolbarHeight]).
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// State for [AppBarPhoniatrics].
class _AppBarPhoniatricsState extends State<AppBarPhoniatrics> {
  final scrollController = ScrollController();
  Timer? timer;
  bool scrollingForward = true;

  /// Starts the periodic horizontal auto-scroll timer.
  @override
  void initState() {
    super.initState();
    _autoScroll();
  }

  /// Schedules a 3-second periodic timer that animates the title between the
  /// start and maximum horizontal scroll extent.
  void _autoScroll() {
    timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollingForward ? scrollController.position.maxScrollExtent : 0,
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
        );
        scrollingForward = !scrollingForward;
      }
    });
  }

  /// Builds an [AppBar] containing a horizontally scrollable [AppText.title]
  /// tinted with the theme's primary color.
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: SingleChildScrollView(
        controller: scrollController,
        scrollDirection: Axis.horizontal,
        child: AppText.title(
          textPL: widget.titlePL,
          textENG: widget.titleENG,
          color: Colors.white,
        ),
      ),
      backgroundColor: Theme.of(context).primaryColor.withAlpha(170),
    );
  }

  /// Cancels the auto-scroll timer and disposes [scrollController].
  @override
  void dispose() {
    timer?.cancel();
    scrollController.dispose();
    super.dispose();
  }
}
