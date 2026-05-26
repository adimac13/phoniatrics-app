import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:video_player/video_player.dart';

class UniversalExcercisesView extends StatefulWidget {
  final String title;
  final String instruction;
  final String video;
  final LanguageState? languageState;
  const UniversalExcercisesView({
    super.key,
    required this.title,
    required this.instruction,
    required this.video,
    required this.languageState,
  });

  @override
  State<UniversalExcercisesView> createState() =>
      _UniversalExcercisesViewState();
}

class _UniversalExcercisesViewState extends State<UniversalExcercisesView> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.video)
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: CountryFlag.fromCountryCode(
              isPolish ? 'gb' : 'pl',
              theme: const ImageTheme(width: 50, height: 25),
            ),
            onPressed: () {
              if (widget.languageState?.locale.languageCode == 'pl') {
                widget.languageState?.changeLanguage(const Locale('en'));
              } else {
                widget.languageState?.changeLanguage(const Locale('pl'));
              }
              setState(() {});
            },
            tooltip: isPolish ? 'Zmiana języka' : 'Change language',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_controller.value.isInitialized)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_controller),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _controller.value.isPlaying
                                ? _controller.pause()
                                : _controller.play();
                          });
                        },
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: Icon(
                            _controller.value.isPlaying
                                ? Icons.pause
                                : Icons.play_arrow,
                            size: 35,
                            color: Colors.purple.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 20),
            Text(
              widget.instruction,
              style: GoogleFonts.poppins(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
