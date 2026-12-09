/// Data model representing a single chat message.
library;

/// A chat message with an [id], display [text] and sender flag [isMe].
class Message {
  final String id;
  final String text;
  final bool isMe;

  /// Creates a [Message] with the given [id], [text] and [isMe] flag.
  Message({required this.id, required this.text, required this.isMe});
}
