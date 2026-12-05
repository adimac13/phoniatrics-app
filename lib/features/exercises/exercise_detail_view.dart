import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:video_player/video_player.dart';

class ExerciseDetailView extends StatefulWidget {
  final Exercise exercise;
  final ExerciseProgress? exerciseProgress;
  const ExerciseDetailView({
    super.key,
    required this.exercise,
    required this.exerciseProgress,
  });

  @override
  State<ExerciseDetailView> createState() =>
      _ExerciseDetailViewState();
}

class _ExerciseDetailViewState extends State<ExerciseDetailView> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if ("assets/videos/${widget.exercise.id}.mp4".isNotEmpty) initController();
  }

  void initController() {
    _controller = VideoPlayerController.asset("assets/videos/${widget.exercise.id}.mp4")
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final isCompleted = widget.exerciseProgress!.isCompleted(widget.exercise.id);

    return AnimatedBuilder(
      animation: SettingsScope.of(context),
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFFDF7FA),
          appBar: AppBarPhoniatrics(
            titlePL: widget.exercise.titlePL,
            titleENG: widget.exercise.titleENG,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_controller != null && _controller!.value.isInitialized)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_controller!),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _controller!.value.isPlaying
                                      ? _controller!.pause()
                                      : _controller!.play();
                                });
                              },
                              child: !_controller!.value.isPlaying
                                  ? CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.white,
                                      child: Icon(
                                        Icons.play_arrow,
                                        size: 35,
                                        color: Theme.of(context).primaryColor
                                            .withAlpha(200),
                                      ),
                                    )
                                  : const SizedBox.expand(),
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
                        AppText.heading1(
                          textPL: 'O tym ćwiczeniu',
                          textENG: 'About this Excercise',
                          color: CupertinoColors.secondaryLabel,
                        ),
                        const SizedBox(height: 12),

                        AppText.heading2(
                          textPL: widget.exercise.subtitlePL,
                          textENG: widget.exercise.subtitleENG,
                          color: const Color(0xFF4B5563),
                        ),

                        const SizedBox(height: 28),

                        AppText.heading1(
                          textPL: "Jak wykonać to ćwiczenie",
                          textENG: "How to Perform this excercise",
                          color: const Color(0xFF1F2937),
                        ),

                        const SizedBox(height: 20),

                        ...widget.exercise
                            .instruction(isPolish)
                            .split('\n\n')
                            .asMap()
                            .entries
                            .map((entry) {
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
                                        color: Theme.of(context).primaryColor
                                            .withAlpha(50),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: AppText.heading1(
                                          textPL: '$stepNumber',
                                          textENG: '$stepNumber',
                                          color: Theme.of(context).primaryColor
                                              .withAlpha(200),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: AppText.heading2(
                                        textPL: stepText,
                                        textENG: stepText,
                                        color: const Color(0xFF4B5563),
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
                                  widget.exerciseProgress!.isCompleted(
                                    widget.exercise.id,
                                  )
                                  ? Colors.green
                                  : Theme.of(context).primaryColor
                                        .withAlpha(200),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: () {
                              widget.exerciseProgress!.markAsCompleted(
                                widget.exercise.id,
                              );
                              setState(() {});
                            },
                            child: AppText.heading1(
                              textPL: isCompleted
                                  ? 'Ukończono!'
                                  : 'Oznacz jako ukończone',
                              textENG: isCompleted
                                  ? 'Completed!'
                                  : 'Mark as completed',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
