import 'package:flutter/material.dart';
import '../models/chat_message_model.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  ChatProvider() {
    _messages.add(ChatMessage(
      text: "Hello! I'm your Plan.it assistant. I can help you manage tasks, track expenses, and stay organized. What would you like to do?",
      isUser: false,
    ));
  }

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    // Add user message
    _messages.add(ChatMessage(text: text.trim(), isUser: true));
    notifyListeners();

    // Simulate bot typing
    _isTyping = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 1200), () {
      _isTyping = false;
      _messages.add(ChatMessage(
        text: _generateReply(text.trim()),
        isUser: false,
      ));
      notifyListeners();
    });
  }

  void sendQuickAction(String action) {
    sendMessage(action);
  }

  String _generateReply(String input) {
    final lower = input.toLowerCase();

    if (lower.contains('task') || lower.contains('todo')) {
      return "I can help with tasks! Use the + button to add a new task, or check your Dashboard to see today's tasks. You can also mark tasks as complete by tapping the circle next to them.";
    }
    if (lower.contains('expense') || lower.contains('money') || lower.contains('spend') || lower.contains('budget')) {
      return "For expenses, head to the Stats tab. You can add new expenses there and track your balance. Your spending is categorized automatically so you can see where your money goes.";
    }
    if (lower.contains('calendar') || lower.contains('schedule') || lower.contains('event')) {
      return "Your Calendar tab shows all scheduled tasks. Tap any day to see what's planned. Tasks you add with a specific date will automatically appear as dots on the calendar.";
    }
    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return "Hey there! 👋 How can I help you today? I can assist with managing tasks, tracking expenses, or navigating the app.";
    }
    if (lower.contains('help')) {
      return "Here's what I can help with:\n\n• 📋 Tasks — Add, complete, and organize your to-dos\n• 💰 Expenses — Track spending and income\n• 📅 Calendar — View your schedule\n• ⚙️ Settings — Customize your experience\n\nJust ask about any of these!";
    }
    if (lower.contains('thank')) {
      return "You're welcome! Let me know if there's anything else I can help with. 😊";
    }

    return "I understand you said \"$input\". I'm here to help you stay productive! You can ask me about tasks, expenses, calendar events, or how to use any feature in the app.";
  }
}
