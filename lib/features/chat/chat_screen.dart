import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../models/chat_models.dart';
import '../../providers/app_state.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.threadId});

  final String threadId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  bool _typing = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appStateProvider.notifier).markThreadRead(widget.threadId);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send({String? imageUrl}) async {
    final me = ref.read(appStateProvider).session.currentUser;
    if (me == null) return;
    final text = imageUrl != null ? '📷 Photo' : _text.text.trim();
    if (text.isEmpty && imageUrl == null) return;
    _text.clear();

    final id = 'm_${DateTime.now().microsecondsSinceEpoch}';
    final msg = ChatMessage(
      id: id,
      threadId: widget.threadId,
      senderId: me.id,
      text: imageUrl != null ? 'Sent a photo' : text,
      sentAt: DateTime.now(),
      imageUrl: imageUrl,
      status: MessageStatus.sent,
      isMine: true,
    );
    ref.read(appStateProvider.notifier).addMessage(msg);
    _scrollBottom();

    Future<void>.delayed(AppConstants.readReceiptDelay, () {
      if (!mounted) return;
      ref
          .read(appStateProvider.notifier)
          .updateMessageStatus(widget.threadId, id, MessageStatus.read);
    });

    if (imageUrl == null) {
      setState(() => _typing = true);
      _typingTimer?.cancel();
      _typingTimer = Timer(AppConstants.fakeTypingDelay, () {
        if (!mounted) return;
        setState(() => _typing = false);
        final other = _otherUserId();
        if (other == null) return;
        final replyId = 'm_${DateTime.now().microsecondsSinceEpoch}_r';
        ref.read(appStateProvider.notifier).addMessage(
              ChatMessage(
                id: replyId,
                threadId: widget.threadId,
                senderId: other,
                text: _fakeReply(text),
                sentAt: DateTime.now(),
                status: MessageStatus.read,
                isMine: false,
              ),
            );
        _scrollBottom();
      });
    }
  }

  String? _otherUserId() {
    final t = ref.read(appStateProvider).chat.threads[widget.threadId];
    return t?.otherUserId;
  }

  String _fakeReply(String incoming) {
    if (incoming.toLowerCase().contains('hey') ||
        incoming.toLowerCase().contains('hi')) {
      return 'Hey! Excited to chat about living together.';
    }
    return 'Sounds good — want to grab coffee this week to talk details?';
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appStateProvider);
    final messages = app.chat.messagesByThreadId[widget.threadId] ?? [];
    final thread = app.chat.threads[widget.threadId];
    final n = ref.read(appStateProvider.notifier);
    final otherId = thread?.otherUserId;
    final other = otherId != null ? n.userById(otherId) : null;
    final title = other?.name ?? 'Chat';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(title),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length + (_typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (_typing && i == messages.length) {
                  return _TypingBubble(name: other?.name ?? '…');
                }
                final m = messages[i];
                return _Bubble(message: m);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      _send(
                        imageUrl:
                            'https://picsum.photos/seed/chatimg/400/400',
                      );
                    },
                    icon: const Icon(Icons.image_outlined),
                    tooltip: 'Send image (UI only)',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      decoration: const InputDecoration(
                        hintText: 'Message…',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _send(),
                    icon: const Icon(Icons.send_rounded),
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mine = message.isMine;
    final align = mine ? Alignment.centerRight : Alignment.centerLeft;
    final bg = mine ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final fg = mine ? scheme.onPrimaryContainer : scheme.onSurface;

    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Card(
          color: bg,
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: message.imageUrl!,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                if (message.imageUrl != null) const SizedBox(height: 8),
                Text(message.text, style: TextStyle(color: fg)),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (mine) ...[
                      Icon(
                        message.status == MessageStatus.read
                            ? Icons.done_all
                            : Icons.done,
                        size: 14,
                        color: message.status == MessageStatus.read
                            ? scheme.primary
                            : fg.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      _format(message.sentAt),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: fg.withValues(alpha: 0.65),
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _format(DateTime t) {
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final mm = t.minute.toString().padLeft(2, '0');
    final ap = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$mm $ap';
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Text(
              '$name is typing',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(width: 8),
            const SizedBox(
              width: 36,
              child: LinearProgressIndicator(minHeight: 3),
            ),
          ],
        ),
      ),
    );
  }
}
