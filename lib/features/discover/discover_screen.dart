import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/app_notification.dart';
import '../../providers/app_state.dart';
import '../../widgets/match_popup.dart';
import '../../widgets/swipe_card.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appStateProvider);
    final n = ref.read(appStateProvider.notifier);
    final me = app.session.currentUser;
    final stack = n.swipeStackUsers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Notifications (mock)',
            onPressed: () => _showNotifSheet(context, ref),
            icon: Badge(
              isLabelVisible: app.notifications.isNotEmpty,
              label: Text('${app.notifications.length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Expanded(
              child: SwipeableProfileStack(
                users: stack,
                compatibility: n.compatibilityFor,
                onSwipe: (user, dir) {
                  if (dir == SwipeDirection.left) {
                    n.swipeLeft(user.id);
                  } else {
                    final matchId = n.swipeRight(user.id);
                    if (matchId != null && me != null) {
                      final other = n.userById(matchId);
                      if (other != null && context.mounted) {
                        showMatchPopup(
                          context,
                          me: me,
                          other: other,
                          onStartChat: () {
                            context.go('/chats/t_$matchId');
                          },
                        );
                      }
                    }
                  }
                },
                onOpenDetail: (u) =>
                    context.push('/discover/profile/${u.id}'),
                onBookmark: (u) => n.toggleBookmark(u.id),
                isBookmarked: n.isBookmarked,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _RoundAction(
                  color: Colors.orange.shade700,
                  icon: Icons.close_rounded,
                  label: 'Pass',
                  onTap: stack.isEmpty
                      ? null
                      : () {
                          final u = stack.first;
                          n.swipeLeft(u.id);
                        },
                ),
                _RoundAction(
                  color: Theme.of(context).colorScheme.primary,
                  icon: Icons.favorite_rounded,
                  label: 'Like',
                  onTap: stack.isEmpty
                      ? null
                      : () {
                          final u = stack.first;
                          final matchId = n.swipeRight(u.id);
                          if (matchId != null && me != null) {
                            final other = n.userById(matchId);
                            if (other != null) {
                              showMatchPopup(
                                context,
                                me: me,
                                other: other,
                                onStartChat: () {
                                  context.go('/chats/t_$matchId');
                                },
                              );
                            }
                          }
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifSheet(BuildContext context, WidgetRef ref) {
    final items = ref.read(appStateProvider).notifications;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: items.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No notifications yet.'),
              )
            : ListView.builder(
                itemCount: items.length,
                itemBuilder: (c, i) {
                  final n = items[i];
                  return ListTile(
                    leading: Icon(
                      n.kind == NotificationKind.newMatch
                          ? Icons.favorite
                          : Icons.chat,
                    ),
                    title: Text(n.title),
                    subtitle: Text(n.body),
                    onTap: () {
                      ref.read(appStateProvider.notifier).dismissNotification(n.id);
                      Navigator.pop(ctx);
                      if (n.threadId != null) {
                        context.go('/chats/${n.threadId}');
                      }
                    },
                  );
                },
              ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: color.withValues(alpha: 0.15),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Icon(icon, color: color, size: 36),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
