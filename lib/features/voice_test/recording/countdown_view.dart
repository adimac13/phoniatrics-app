/// Three-second countdown screen displayed immediately before voice recording
/// begins.
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/recording/voice_recording_view.dart';

/// Counts down from 3 to 0 and automatically navigates to [VoiceRecordingView].
class CountdownView extends StatefulWidget {
  /// Creates a [CountdownView].
  const CountdownView({super.key});

  /// Creates the mutable state for this widget.
  @override
  State<CountdownView> createState() => _CountdownViewState();
}

/// State for [CountdownView].
class _CountdownViewState extends State<CountdownView> {
  int seconds = 3;
  Timer? timer;

  /// Starts the 1-second timer that decrements [seconds] and pushes
  /// [VoiceRecordingView] once it reaches zero.
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) {
        t.cancel();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => VoiceRecordingView()),
        );
        return;
      }

      setState(() {
        seconds--;
      });
    });
  }

  /// Builds the centered prompt and large remaining-seconds counter.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 20,
            children: [
              AppText.title(
                textPL: "Przygotuj się!",
                textENG: "Get ready!",
                color: Colors.black,
              ),

              Text(
                seconds.toString(),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Theme.of(context).primaryColor,
                  fontSize: 80.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
