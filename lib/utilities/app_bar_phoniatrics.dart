import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'dart:async';

class AppBarPhoniatrics extends StatefulWidget implements PreferredSizeWidget{
  final String titlePL, titleENG;

  const AppBarPhoniatrics({
    super.key,
    required this.titlePL,
    required this.titleENG,
  });

  @override
  State<AppBarPhoniatrics> createState() => _AppBarPhoniatricsState();

    @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AppBarPhoniatricsState extends State<AppBarPhoniatrics> {
  final scrollController = ScrollController();
  Timer? timer;
  bool scrollingForward = true;

  @override
  void initState() {
    super.initState();
    _autoScroll();
  }

  void _autoScroll(){
    timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollingForward
            ? scrollController.position.maxScrollExtent
            : 0,
          duration: const Duration(seconds: 2),
          curve: Curves.easeInOut,
        );
        scrollingForward = !scrollingForward;
      }
    });
  }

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
        backgroundColor: Color.lerp(
          SettingsScope.of(context).color1.color,
          SettingsScope.of(context).color2.color,
          0.5,
        ),
    );
  }
  
  @override
  void dispose() {
    timer?.cancel();
    scrollController.dispose();
    super.dispose();
  }

}