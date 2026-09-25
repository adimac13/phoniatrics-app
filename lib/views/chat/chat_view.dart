import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/views/chat/message.dart';
import 'package:phoniatrics_app/views/chat/message_bubble.dart';
import 'package:phoniatrics_app/views/chat/message_input.dart';
import 'package:phoniatrics_app/views/chat/typing_indicator.dart';

class ChatView extends StatefulWidget {
  final LanguageState languageState;
  const ChatView({super.key, required this.languageState});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with TickerProviderStateMixin{
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  List<Message> _messages = [];
  bool _isTyping = false;
  bool _isOnline = true;
  late AnimationController _typingController;
  late AnimationController _onlineStatusController;

  @override
  void initState() {
    super.initState();

    _typingController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 500)
    )..repeat();

    _onlineStatusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800)
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_){
      _loadInitialMessages();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingController.dispose();
    _onlineStatusController.dispose();
    super.dispose();

  }

  void _loadInitialMessages() {
    final initialMessages = [
      Message(id: '1', text: 'Hello!', isMe: true, timestamp: DateTime.now().subtract(Duration(minutes: 5))),
      Message(id: '2', text: 'Hi there!', isMe: false, timestamp: DateTime.now().subtract(Duration(minutes: 4))),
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
  }

  void _sendMessage(){
    if (_messageController.text.trim().isEmpty) return;

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // for easier representation
      text: _messageController.text.trim(),
      isMe: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(message);
      _messageController.clear();
    });

    if (_listKey.currentState != null) {
      _listKey.currentState?.insertItem(_messages.length - 1);
    }

    _scrollToBottom();

    _simulateTypingResponse();
  }

  void _simulateTypingResponse() {
    setState(() {
      _isTyping = true;
    });

    Future.delayed(Duration(milliseconds: 2000), (){
      if (mounted) {
        final responses = [
          'Thanks!',
          'Got it!',
          'Understood!',
        ];

        final response = Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: responses[math.Random().nextInt(responses.length)],
          isMe: false,
          timestamp: DateTime.now(),
        );

        setState(() {
          _messages.add(response);
          _isTyping = false;
        });

        if (_listKey.currentState != null) {
          _listKey.currentState?.insertItem(_messages.length - 1);
        }
      }
    });

  }

  void _scrollToBottom() {
    Future.delayed(Duration(milliseconds: 100), (){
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
    final isPolish = widget.languageState.locale.languageCode == 'pl';
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Czat",
        titleENG: "Chat",
        languageState: widget.languageState,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: SafeArea(
          child: Column(
          children: [
            Expanded(child: AnimatedList(
              key: _listKey,
              controller: _scrollController,
              initialItemCount: 0,
              padding: EdgeInsets.all(16),
              itemBuilder: (context, index, animation) {
                if(index >= _messages.length) return SizedBox.shrink();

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
            )
            ),
            if(_isTyping) TypingIndicator(animation: _typingController),
            MessageInput(
              controller: _messageController,
              onSendMessage: _sendMessage,
              isPolish: isPolish,
            ),
          ]
        )
      )
    )
    );
  }
}