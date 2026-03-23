import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/app_state.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchIds = ref.watch(appStateProvider).discover.matchIds;
    final n = ref.read(appStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Matches')),
      body: matchIds.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No matches yet. Keep swiping — when someone liked you back, you will match!',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: matchIds.length,
              itemBuilder: (context, i) {
                final id = matchIds[i];
                final u = n.userById(id);
                if (u == null) return const SizedBox.shrink();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage:
                          CachedNetworkImageProvider(u.primaryPhoto),
                    ),
                    title: Text(u.name),
                    subtitle: Text('${n.compatibilityFor(id)}% compatibility'),
                    trailing: const Icon(Icons.chat_bubble_outline),
                    onTap: () => context.go('/chats/t_$id'),
                  ),
                );
              },
            ),
    );
  }
}
