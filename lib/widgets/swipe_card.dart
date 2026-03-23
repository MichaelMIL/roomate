import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/user_model.dart';
import 'compatibility_badge.dart';
import 'trait_chip.dart';

typedef SwipeCallback = void Function(SwipeDirection direction);

enum SwipeDirection { left, right }

class SwipeableProfileStack extends StatefulWidget {
  const SwipeableProfileStack({
    super.key,
    required this.users,
    required this.compatibility,
    required this.onSwipe,
    required this.onOpenDetail,
    required this.onBookmark,
    required this.isBookmarked,
  });

  final List<RoommateUser> users;
  final int Function(String userId) compatibility;
  final void Function(RoommateUser user, SwipeDirection direction) onSwipe;
  final void Function(RoommateUser user) onOpenDetail;
  final void Function(RoommateUser user) onBookmark;
  final bool Function(String userId) isBookmarked;

  @override
  State<SwipeableProfileStack> createState() => _SwipeableProfileStackState();
}

class _SwipeableProfileStackState extends State<SwipeableProfileStack> {
  Offset _drag = Offset.zero;

  void _commitSwipe(SwipeDirection dir, RoommateUser user) {
    widget.onSwipe(user, dir);
    setState(() => _drag = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.users.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                "You're all caught up!",
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Check Saved or reset passes from your profile tools.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    const depth = 3;
    final visible = widget.users.take(depth).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            for (var i = visible.length - 1; i >= 0; i--)
              if (i > 0)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 8.0 + (depth - i) * 6,
                      left: 6.0 * (depth - i),
                      right: 6.0 * (depth - i),
                    ),
                    child: Transform.scale(
                      scale: 1 - (depth - i) * 0.03,
                      child: Opacity(
                        opacity: 0.65 + i * 0.1,
                        child: RoommateSwipeCard(
                          user: visible[i],
                          compatibility: widget.compatibility(visible[i].id),
                          onTap: () {},
                          onBookmark: () {},
                          showBookmark: false,
                        ),
                      ),
                    ),
                  ),
                ),
            Positioned.fill(
              child: GestureDetector(
                onPanUpdate: (d) {
                  setState(() => _drag += d.delta);
                },
                onPanEnd: (details) {
                  final vx = details.velocity.pixelsPerSecond.dx;
                  final threshold = constraints.maxWidth * 0.22;
                  final user = visible.first;
                  if (_drag.dx > threshold || vx > 500) {
                    HapticFeedback.mediumImpact();
                    _commitSwipe(SwipeDirection.right, user);
                  } else if (_drag.dx < -threshold || vx < -500) {
                    HapticFeedback.lightImpact();
                    _commitSwipe(SwipeDirection.left, user);
                  } else {
                    setState(() => _drag = Offset.zero);
                  }
                },
                child: Transform.translate(
                  offset: _drag,
                  child: Transform.rotate(
                    angle: _drag.dx * 0.001,
                    child: RoommateSwipeCard(
                      user: visible.first,
                      compatibility: widget.compatibility(visible.first.id),
                      onTap: () => widget.onOpenDetail(visible.first),
                      onBookmark: () => widget.onBookmark(visible.first),
                      showBookmark: true,
                      bookmarked: widget.isBookmarked(visible.first.id),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class RoommateSwipeCard extends StatelessWidget {
  const RoommateSwipeCard({
    super.key,
    required this.user,
    required this.compatibility,
    required this.onTap,
    required this.onBookmark,
    this.showBookmark = true,
    this.bookmarked = false,
  });

  final RoommateUser user;
  final int compatibility;
  final VoidCallback onTap;
  final VoidCallback onBookmark;
  final bool showBookmark;
  final bool bookmarked;

  List<Widget> _traits() {
    final t = <Widget>[];
    if (user.cleanliness != null) {
      t.add(TraitChip(
        icon: Icons.cleaning_services_rounded,
        label: 'Clean: ${user.cleanliness}/10',
      ));
    }
    if (user.cooking != null) {
      t.add(TraitChip(
        icon: Icons.restaurant_rounded,
        label: 'Cooking: ${user.cooking}/10',
      ));
    }
    if (user.noiseLevel != null) {
      t.add(TraitChip(
        icon: Icons.volume_up_rounded,
        label: 'Noise: ${user.noiseLevel}/10',
      ));
    }
    if (user.pets != null) {
      final p = switch (user.pets!) {
        Pets.hasPets => 'Has pets',
        Pets.okayWithPets => 'OK with pets',
        Pets.noPets => 'No pets',
      };
      t.add(TraitChip(icon: Icons.pets, label: p));
    }
    if (user.smoking != null) {
      t.add(TraitChip(
        icon: Icons.smoke_free,
        label: user.smoking == Smoking.no ? 'Non-smoker' : 'Smoker',
      ));
    }
    return t.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: user.primaryPhoto,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(color: Colors.grey.shade300),
              errorWidget: (context, url, error) =>
                  Container(color: Colors.grey.shade400),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            if (showBookmark)
              Positioned(
                top: 12,
                right: 12,
                child: IconButton.filledTonal(
                  onPressed: onBookmark,
                  icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
                ),
              ),
            Positioned(
              top: 12,
              left: 12,
              child: CompatibilityBadge(percent: compatibility),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${user.name}, ${user.age}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.place_rounded, color: scheme.secondary, size: 18),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          user.city,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _traits(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
