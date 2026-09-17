// TODO The title and subtitle must change according to language state
import 'package:country_flags/country_flags.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:video_player/video_player.dart';

class UniversalExcercisesView extends StatefulWidget {
  final String title;
  final String subtitle;
  final String time;
  final String instruction;
  final String video;
  final LanguageState? languageState;
  final ProgresState? progresState;
  const UniversalExcercisesView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.instruction,
    required this.video,
    required this.languageState,
    required this.progresState,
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
    return AnimatedBuilder(
      animation: widget.languageState!,
      builder: (context, child) {
        final isPolish = widget.languageState?.locale.languageCode == 'pl';
        return Scaffold(
          backgroundColor: const Color(0xFFFDF7FA),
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
                            // TODO Pause/Play icon needs to be fixed. Commented it for now.
                            // child: CircleAvatar(
                            //   radius: 30,
                            //   backgroundColor: Colors.white,
                            //   child: Icon(
                            //     _controller.value.isPlaying
                            //         ? Icons.pause
                            //         : Icons.play_arrow,
                            //     size: 35,
                            //     color: Colors.purple.shade700,
                            //   ),
                            // ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPolish ? 'O tym ćwiczeniu' : 'About this Excercise',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        widget.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: const Color(0xFF4B5563),
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        isPolish
                            ? "Jak wykonać to ćwiczenie"
                            : "How to Perform this excercise",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: const Color(0xFF1F2937),
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      ...widget.instruction.split('\n\n').asMap().entries.map((
                        entry,
                      ) {
                        int stepNumber = entry.key + 1;
                        String stepText = entry.value.replaceFirst(
                          RegExp(r'^\d+\.\s*'),
                          '',
                        );

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.purple.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '$stepNumber',
                                    style: GoogleFonts.poppins(
                                      color: Colors.purple.shade700,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  stepText,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: const Color(0xFF4B5563),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                widget.progresState!.isCompleted(widget.title)
                                ? Colors.green
                                : Colors.purple.shade700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            widget.progresState!.markAsCompleted(widget.title);
                            setState(() {});
                          },
                          child: Text(
                            widget.progresState!.isCompleted(widget.title)
                                ? (isPolish ? 'Ukończono!' : 'Completed!')
                                : (isPolish
                                      ? 'Oznacz jako ukończone'
                                      : 'Mark as completed'),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
