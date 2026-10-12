import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class HintBubble extends StatefulWidget {
  final String message;
  final VoidCallback onSendMessage;
  final TextEditingController controller;

  const HintBubble({
    super.key,
    required this.message,
    required this.onSendMessage,
    required this.controller,
  });

  @override
  State<HintBubble> createState() => _HintBubbleState();
}

class _HintBubbleState extends State<HintBubble>
    with SingleTickerProviderStateMixin {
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
                          gradient: const LinearGradient(
                            colors: [Color.fromARGB(255, 247, 194, 194), Color.fromARGB(255, 252, 83, 83)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(6),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(255, 255, 0, 0)
                                  .withValues(alpha: 0.35),
                              blurRadius: 6,
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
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

  void onTap() {
    widget.controller.text = widget.message;
    widget.onSendMessage();
  }

  Widget _buildMessageContent() {
    return AppText.heading2(
      textPL: widget.message, 
      textENG: widget.message, 
      color: const Color.fromARGB(255, 0, 0, 0));
  }
}