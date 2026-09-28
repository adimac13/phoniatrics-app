import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/exercise.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:video_player/video_player.dart';

class UniversalExcercisesView extends StatefulWidget {
  final Exercise exercise;
  final LanguageState? languageState;
  final ProgresState? progresState;
  const UniversalExcercisesView({
    super.key,
    required this.exercise,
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
    _controller = VideoPlayerController.asset(widget.exercise.video)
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

    return AnimatedBuilder(
      animation: widget.languageState!,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFFDF7FA),
          appBar: AppBarPhoniatrics(titlePL: widget.exercise.titlePL, titleENG: widget.exercise.titleENG, languageState: widget.languageState),
          body: SafeArea(
          child: SingleChildScrollView(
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
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Heading1Text(textPL: 'O tym ćwiczeniu', textENG: 'About this Excercise', isPolish: isPolish, color: CupertinoColors.secondaryLabel),
                      const SizedBox(height: 12),

                      Heading2Text(textPL: widget.exercise.subtitlePL, textENG: widget.exercise.subtitleENG, isPolish: isPolish, color: const Color(0xFF4B5563)),

                      const SizedBox(height: 28),

                      Heading1Text(textPL: "Jak wykonać to ćwiczenie", textENG: "How to Perform this excercise", isPolish: isPolish, color: const Color(0xFF1F2937)),

                      const SizedBox(height: 20),

                      ...widget.exercise.instruction(isPolish).split('\n\n').asMap().entries.map((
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
                                  child: Heading1Text(textPL: '$stepNumber', textENG: '$stepNumber', isPolish: isPolish, color: Colors.purple.shade700)
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Heading2Text(textPL: stepText, textENG: stepText, isPolish: isPolish, color: const Color(0xFF4B5563)),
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
                                widget.progresState!.isCompleted(widget.exercise.title(isPolish))
                                ? Colors.green
                                : Colors.purple.shade700,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            widget.progresState!.markAsCompleted(widget.exercise.title(isPolish));
                            setState(() {});
                          },
                          child: Text(
                            widget.progresState!.isCompleted(widget.exercise.title(isPolish))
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
        )
        );
      },
    );
  }
}
