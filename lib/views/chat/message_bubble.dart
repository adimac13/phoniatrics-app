import 'package:flutter/material.dart';
import 'package:phoniatrics_app/views/chat/message.dart';

class MessageBubble extends StatefulWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> with SingleTickerProviderStateMixin {
  late AnimationController _reactionController;

  @override
  void initState() {
    super.initState();
    _reactionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _reactionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: widget.message.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: widget.message.isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if(!widget.message.isMe)
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircleAvatar(
                    radius: 16,
                    child: Icon(
                      Icons.face_4,
                    ),
                  ),
                ),
                
                SizedBox(width: 8),
                Flexible(child: Container(
                  constraints: BoxConstraints(maxHeight: 280),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.message.isMe ? const Color.fromARGB(255, 241, 53, 53) : const Color.fromARGB(255, 248, 186, 186),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _buildMessageContent(),
                ))
              ]
              )

            ]
          ),
        ),

      ],
    );
  }

  Widget _buildMessageContent() {
    return Text(
      widget.message.text,
      style: TextStyle(
        color: widget.message.isMe ? Colors.white : Colors.black,
      ),
    );
  }
}