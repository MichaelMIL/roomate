import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user_model.dart';
import '../../providers/app_state.dart';
import '../../widgets/report_block_dialog.dart';
import '../../widgets/trait_chip.dart';

class FullProfileScreen extends ConsumerWidget {
  const FullProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(appStateProvider.notifier);
    final u = n.userById(userId);
    if (u == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Profile not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () => showReportBlockSheet(
                  context,
                  userName: u.name,
                  onReport: () {
                    n.reportUser(u.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Thanks — report recorded (prototype).')),
                    );
                    Navigator.of(context).maybePop();
                  },
                  onBlock: () {
                    n.blockUser(u.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${u.name} blocked.')),
                    );
                    Navigator.of(context).maybePop();
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text('${u.name}, ${u.age}'),
              background: CachedNetworkImage(
                imageUrl: u.primaryPhoto,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Icon(Icons.place, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(u.city, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${(n.compatibilityFor(u.id))}% compatibility',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                ),
                const SizedBox(height: 20),
                Text('About', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Text(u.aboutMe),
                const SizedBox(height: 20),
                Text('Lifestyle', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _fullTraits(u),
                ),
                if (u.budgetMin != null && u.budgetMax != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Budget: \$${u.budgetMin} – \$${u.budgetMax} / mo',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
                if (u.occupation != null) ...[
                  const SizedBox(height: 8),
                  Text('Work: ${u.occupation}'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _fullTraits(RoommateUser u) {
    final out = <Widget>[];
    if (u.cleanliness != null) {
      out.add(TraitChip(
        icon: Icons.cleaning_services_rounded,
        label: 'Clean: ${u.cleanliness}/10',
      ));
    }
    if (u.cooking != null) {
      out.add(TraitChip(
        icon: Icons.restaurant_rounded,
        label: 'Cooking: ${u.cooking}/10',
      ));
    }
    if (u.noiseLevel != null) {
      out.add(TraitChip(
        icon: Icons.volume_up_rounded,
        label: 'Noise: ${u.noiseLevel}/10',
      ));
    }
    if (u.pets != null) {
      final p = switch (u.pets!) {
        Pets.hasPets => 'Has pets',
        Pets.okayWithPets => 'OK with pets',
        Pets.noPets => 'No pets',
      };
      out.add(TraitChip(icon: Icons.pets, label: p));
    }
    if (u.smoking != null) {
      out.add(TraitChip(
        icon: Icons.smoke_free,
        label: u.smoking == Smoking.no ? 'Non-smoker' : 'Smoker',
      ));
    }
    return out;
  }
}
