import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class HintBubble extends StatefulWidget {
  final String message;
  final VoidCallback onSendMessage;
    final TextEditingController controller;

  const HintBubble({super.key, required this.message, required this.onSendMessage, required this.controller});

  @override
  State<HintBubble> createState() => _HintBubbleState();
}

class _HintBubbleState extends State<HintBubble> with SingleTickerProviderStateMixin {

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
                  Flexible(child: Container(
                  constraints: BoxConstraints(maxHeight: 280),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 235, 142, 96),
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
    )
    );
  
  }

  void onTap() {
    widget.controller.text = widget.message;
    widget.onSendMessage();
  }

  Widget _buildMessageContent() {
    return Heading2Text(
      textPL: widget.message, 
      textENG: widget.message, 
      color: const Color.fromARGB(255, 0, 0, 0));
  }
}