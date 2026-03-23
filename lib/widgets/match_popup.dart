import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';

class MatchPopup extends StatelessWidget {
  const MatchPopup({
    super.key,
    required this.me,
    required this.other,
    required this.onStartChat,
    required this.onClose,
  });

  final RoommateUser me;
  final RoommateUser other;
  final VoidCallback onStartChat;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          color: scheme.surface,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "It's a match!",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'You and ${other.name} both want to live together.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 28),
              Center(
                child: SizedBox(
                  width: 153,
                  height: 102,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        child: _Avatar(
                          url: me.primaryPhoto,
                          ring: scheme.primary,
                        ),
                      ),
                      Positioned(
                        left: 51,
                        top: 0,
                        child: _Avatar(
                          url: other.primaryPhoto,
                          ring: scheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onStartChat,
                  icon: const Icon(Icons.chat_rounded),
                  label: const Text('Start Chat'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              TextButton(
                onPressed: onClose,
                child: const Text('Keep swiping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.ring});

  final String url;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ring,
      ),
      child: CircleAvatar(
        radius: 48,
        backgroundColor: Colors.transparent,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: url,
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: Colors.grey.shade300),
            errorWidget: (context, url, error) =>
                Container(color: Colors.grey.shade400),
          ),
        ),
      ),
    );
  }
}

Future<void> showMatchPopup(
  BuildContext context, {
  required RoommateUser me,
  required RoommateUser other,
  required VoidCallback onStartChat,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => MatchPopup(
      me: me,
      other: other,
      onStartChat: () {
        Navigator.of(ctx).pop();
        onStartChat();
      },
      onClose: () => Navigator.of(ctx).pop(),
    ),
  );
}
