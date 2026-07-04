import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:neer/core/theme/theme.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/chat_provider.dart';

/// Care-coordinator chat screen.
///
/// Reads [chatProvider] and renders the live thread of [ChatMessage]s,
/// auto-scrolling to the newest message and offering a composer input.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _c = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _c.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _send() {
    final t = _c.text;
    if (t.trim().isEmpty) return;
    ref.read(chatProvider.notifier).send(t);
    _c.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProvider);
    _scrollToBottom();

    return Scaffold(
      body: Column(
        children: [
          // chat-head
          SafeArea(
            bottom: false,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  bottom: BorderSide(color: AppColors.line),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: AppColors.apricotSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text('🤍', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'রিমা — কেয়ার কোঅর্ডিনেটর',
                        style: AppTypography.body(
                          size: 15,
                          weight: FontWeight.w600,
                          color: AppColors.pineDeep,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.sage,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'এখন অনলাইন',
                            style: AppTypography.body(
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: AppColors.sage,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // message list
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(18),
              itemCount: messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    child: Text(
                      'আজ',
                      style: AppTypography.body(
                        size: 11,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  );
                }
                return _Bubble(msg: messages[index - 1]);
              },
            ),
          ),
          // chat-input
          SafeArea(
            top: false,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.line),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _c,
                      style: AppTypography.body(size: 13),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.cream,
                        hintText: 'একটা বার্তা লিখুন…',
                        hintStyle: AppTypography.body(
                          size: 13,
                          color: AppColors.inkSoft,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Material(
                    color: AppColors.apricot,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _send,
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Center(
                          child: Text(
                            '➤',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.apricotInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single chat bubble, aligned and styled by sender.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.msg});

  final ChatMessage msg;

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width * 0.78;

    return Align(
      alignment: msg.fromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Container(
          margin: const EdgeInsets.only(bottom: 11),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
          decoration: BoxDecoration(
            color: msg.fromMe ? AppColors.pine : AppColors.white,
            border: msg.fromMe ? null : Border.all(color: AppColors.line),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(msg.fromMe ? 16 : 5),
              bottomRight: Radius.circular(msg.fromMe ? 5 : 16),
            ),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                msg.text,
                style: AppTypography.body(
                  size: 13.5,
                  color: msg.fromMe ? AppColors.onDark : AppColors.ink,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                msg.time,
                style: AppTypography.body(
                  size: 10,
                  color: (msg.fromMe ? AppColors.onDark : AppColors.inkSoft)
                      .withValues(alpha: .6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
