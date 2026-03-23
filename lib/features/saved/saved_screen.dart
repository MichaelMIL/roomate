import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_model.dart';
import '../../providers/app_state.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(appStateProvider.notifier);
    final ids = ref.watch(appStateProvider).discover.bookmarkedIds;
    final users = ids
        .map(n.userById)
        .whereType<RoommateUser>()
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved')),
      body: users.isEmpty
          ? const Center(child: Text('Bookmark profiles from Discover.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, i) {
                final u = users[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: CachedNetworkImageProvider(u.primaryPhoto),
                    ),
                    title: Text(u.name),
                    subtitle: Text(u.city),
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark),
                      onPressed: () => n.toggleBookmark(u.id),
                    ),
                    onTap: () => context.push('/discover/profile/${u.id}'),
                  ),
                );
              },
            ),
    );
  }
}
