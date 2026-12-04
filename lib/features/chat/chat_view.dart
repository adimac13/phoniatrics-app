import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:phoniatrics_app/features/chat/chat_client.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/chat/widgets/hint_bubble.dart';
import 'package:phoniatrics_app/features/chat/message.dart';
import 'package:phoniatrics_app/features/chat/widgets/message_bubble.dart';
import 'package:phoniatrics_app/features/chat/widgets/message_input.dart';
import 'package:phoniatrics_app/features/chat/widgets/typing_indicator.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late AnimationController _typingController;

  List<Message> _messages = [];
  bool _isTyping = false;
  String _response = "";

  static const String _cloudflareURL =
      'https://phoniatrics-chat.s197932.workers.dev';

  ChatClient chatClient = ChatClient(baseURL: _cloudflareURL);

  @override
  void initState() {
    super.initState();

    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialMessages();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  void _loadInitialMessages() async {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

    final initialMessages = [
      Message(
        id: '1',
        text: isPolish
            ? 'Cześć! Jak mogę Ci pomóc?'
            : 'Hi! How can I help you?',
        isMe: false,
      ),
    ];
    setState(() {
      _messages = initialMessages;
    });

    for (int i = 0; i < initialMessages.length; i++) {
      Future.delayed(Duration(milliseconds: 100 * i), () {
        if (mounted && _listKey.currentState != null) {
          _listKey.currentState?.insertItem(i);
        }
      });
    }

    String? fallbackURL;
    try {
      await dotenv.load();
      fallbackURL = dotenv.env['ngrokURL'];
    } catch (_) {
      fallbackURL = null;
    }
    chatClient = ChatClient(
      baseURL: _cloudflareURL,
      fallbackURL: fallbackURL,
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch
          .toString(), // for easier representation
      text: _messageController.text.trim(),
      isMe: true,
    );

    setState(() {
      _messages.add(message);
    });

    if (_listKey.currentState != null) {
      _listKey.currentState?.insertItem(_messages.length - 1);
    }
    _scrollToBottom();
    _simulateTypingResponse();
  }

  void _simulateTypingResponse() async {
    setState(() {
      _isTyping = true;
      _response = "";
    });

    final prompt = _messageController.text.trim();
    _messageController.clear();

    _response = await chatClient.ask(prompt);

    setState(() {
      _response = _response;
    });

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: _response,
      isMe: false,
    );

    setState(() {
      _messages.add(message);
      _isTyping = false;
    });

    if (_listKey.currentState != null) {
      _listKey.currentState?.insertItem(_messages.length - 1);
    }
  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Czat",
        titleENG: "Chat",
        // languageState: widget.languageState,
      ),
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: AnimatedList(
                  key: _listKey,
                  controller: _scrollController,
                  initialItemCount: 0,
                  padding: EdgeInsets.all(16),
                  itemBuilder: (context, index, animation) {
                    if (index >= _messages.length) return SizedBox.shrink();

                    return SlideTransition(
                      position: animation.drive(
                        Tween<Offset>(
                          begin: Offset(0, 1),
                          end: Offset.zero,
                        ).chain(CurveTween(curve: Curves.easeOutCubic)),
                      ),
                      child: FadeTransition(
                        opacity: animation,
                        child: MessageBubble(message: _messages[index]),
                      ),
                    );
                  },
                ),
              ),
              if (_isTyping) TypingIndicator(animation: _typingController),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: HintBubble(
                        message: isPolish
                            ? "Opowiedz mi co potrafisz."
                            : "Tell me what you can do.",
                        onSendMessage: _sendMessage,
                        controller: _messageController,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: HintBubble(
                        message: isPolish
                            ? "Jak mogę dbać o swój głos?"
                            : "How can I take care of my voice?",
                        onSendMessage: _sendMessage,
                        controller: _messageController,
                      ),
                    ),
                  ],
                ),
              ),

              MessageInput(
                controller: _messageController,
                onSendMessage: _sendMessage,
                isPolish: isPolish,
                isActive: !_isTyping,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
