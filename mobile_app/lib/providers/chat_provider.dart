import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_message.dart';
import 'data_providers.dart';

/// Holds the live chat thread. The seed thread comes from the backend
/// ([chatSeedProvider]); replies to the user are fetched from the backend too.
class ChatNotifier extends Notifier<List<ChatMessage>> {
  int _seq = 0;
  int _turn = 0;

  @override
  List<ChatMessage> build() {
    final seed = ref.watch(chatSeedProvider).valueOrNull;
    return seed?.messages ?? const [];
  }

  /// Append the user's message, then the backend's coordinator reply.
  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _seq++;
    state = [
      ...state,
      ChatMessage(id: 'u$_seq', text: trimmed, time: 'এখন', fromMe: true),
    ];

    final reply =
        await ref.read(repositoryProvider).sendChatMessage(trimmed, turn: _turn);
    _turn++;
    if (reply.isEmpty) return;

    _seq++;
    state = [
      ...state,
      ChatMessage(id: 'c$_seq', text: reply, time: 'এখন', fromMe: false),
    ];
  }
}

final chatProvider =
    NotifierProvider<ChatNotifier, List<ChatMessage>>(ChatNotifier.new);
