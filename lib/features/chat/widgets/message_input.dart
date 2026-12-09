/// Bottom chat input bar with a text field and send button.
library;

import 'package:flutter/material.dart';

/// Text input and send trigger for composing chat messages.
class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSendMessage;
  final bool isPolish;
  final bool isActive;

  /// Creates a [MessageInput] wired to [controller], [onSendMessage],
  /// [isPolish] and [isActive].
  const MessageInput({
    super.key,
    required this.controller,
    required this.onSendMessage,
    required this.isPolish,
    required this.isActive,
  });

  /// Creates the mutable state for this [MessageInput].
  @override
  State<MessageInput> createState() => _MessageInputState();
}

/// State for [MessageInput].
class _MessageInputState extends State<MessageInput> {
  bool _hasText = false;

  /// Attaches [_onTextChanged] to [MessageInput.controller].
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  /// Removes [_onTextChanged] from [MessageInput.controller].
  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  /// Updates [_hasText] whenever the text field content changes.
  void _onTextChanged() {
    setState(() {
      _hasText = widget.controller.text.isNotEmpty;
    });
  }

  /// Builds the input container, text field and circular send button.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withAlpha(200),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withAlpha(100),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                enabled: widget.isActive,
                controller: widget.controller,
                decoration: InputDecoration(
                  hintText: widget.isPolish
                      ? 'Napisz wiadomość'
                      : 'Type a message',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
                onSubmitted: (_) => widget.onSendMessage(),
              ),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onSendMessage,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  color: _hasText
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColor.withAlpha(100),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.send, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
