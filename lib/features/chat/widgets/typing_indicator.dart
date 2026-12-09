/// Animated three-dot typing indicator shown while awaiting a chat reply.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Displays an avatar next to three dots scaled by [animation].
class TypingIndicator extends StatelessWidget {
  final AnimationController animation;

  /// Creates a [TypingIndicator] driven by [animation].
  const TypingIndicator({super.key, required this.animation});

  /// Builds the avatar and animated three-dot bubble.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.grey,
            child: Icon(Icons.more_horiz, color: Colors.white),
          ),
          SizedBox(width: 12),
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int i = 0; i < 3; i++)
                  AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      return Container(
                        margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                        child: Transform.scale(
                          scale: math.sin(
                            animation.value * 1 * math.pi + i * 0.5,
                          ),
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
