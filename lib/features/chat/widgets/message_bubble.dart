/// Chat bubble widget rendering a single user or assistant message.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/chat/message.dart';

/// Renders [message] aligned right for the user or left with an avatar for
/// assistant replies.
class MessageBubble extends StatefulWidget {
  final Message message;

  /// Creates a [MessageBubble] for [message].
  const MessageBubble({super.key, required this.message});

  /// Creates the state for this [MessageBubble].
  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

/// State for [MessageBubble].
class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  /// Builds the aligned message row and optional assistant avatar.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: widget.message.isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: widget.message.isMe
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!widget.message.isMe)
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircleAvatar(
                          radius: 16,
                          child: Icon(Icons.face_4),
                        ),
                      ),

                    SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        constraints: BoxConstraints(maxHeight: 280),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: widget.message.isMe
                              ? Theme.of(context).primaryColor.withAlpha(190)
                              : Theme.of(context).primaryColor.withAlpha(70),
                          borderRadius: BorderRadius.circular(20),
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

  /// Builds the text widget for [MessageBubble.message].
  Widget _buildMessageContent() {
    return AppText.heading2(
      textPL: widget.message.text,
      textENG: widget.message.text,
      color: widget.message.isMe ? Colors.white : Colors.black,
      textAlign: TextAlign.start,
    );
  }
}
