/// Suggestion prompt for virtual assistant.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays a quick-reply [message] bubble that triggers [onSendMessage].
class HintBubble extends StatefulWidget {
  final String message;
  final VoidCallback onSendMessage;
  final TextEditingController controller;

  /// Creates a [HintBubble] bound to [controller] and [onSendMessage].
  const HintBubble({
    super.key,
    required this.message,
    required this.onSendMessage,
    required this.controller,
  });

  /// Creates the state for this [HintBubble].
  @override
  State<HintBubble> createState() => _HintBubbleState();
}

/// State for [HintBubble].
class _HintBubbleState extends State<HintBubble>
    with SingleTickerProviderStateMixin {
  /// Builds the styled tappable hint bubble.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Container(
                        constraints: const BoxConstraints(maxHeight: 280),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor.withAlpha(20),
                              Theme.of(context).primaryColor.withAlpha(130),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(6),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).primaryColor
                                  .withAlpha(60),
                              blurRadius: 6,
                            ),
                          ],
                          border: Border.all(
                            color: Theme.of(context).primaryColor,
                            width: 1,
                          ),
                        ),
                        child: _buildMessageContent(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Copies [HintBubble.message] into the input controller and sends it.
  void onTap() {
    widget.controller.text = widget.message;
    widget.onSendMessage();
  }

  /// Builds the text widget displaying [HintBubble.message].
  Widget _buildMessageContent() {
    return AppText.heading2(
      textPL: widget.message,
      textENG: widget.message,
      color: Colors.black,
    );
  }
}
