import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/app_state.dart';

class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threads = ref.watch(appStateProvider).chat.threads.values.toList()
      ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    final n = ref.read(appStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: threads.isEmpty
          ? const Center(child: Text('Matches will appear here.'))
          : ListView.builder(
              itemCount: threads.length,
              itemBuilder: (context, i) {
                final t = threads[i];
                final u = n.userById(t.otherUserId);
                final name = u?.name ?? 'Roommate';
                final time = DateFormat.jm().format(t.lastMessageAt);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: u != null
                        ? CachedNetworkImageProvider(u.primaryPhoto)
                        : null,
                    child: u == null ? const Icon(Icons.person) : null,
                  ),
                  title: Text(name),
                  subtitle: Text(t.lastMessagePreview),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        time,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      if (t.unreadCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Badge(
                            label: Text('${t.unreadCount}'),
                          ),
                        ),
                    ],
                  ),
                  onTap: () => context.push('/chats/${t.id}'),
                );
              },
            ),
    );
  }
}
