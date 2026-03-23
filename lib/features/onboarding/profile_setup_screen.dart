import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../providers/app_state.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _about = TextEditingController();
  final _occ = TextEditingController();
  final _photo = TextEditingController();
  Gender _gender = Gender.preferNotToSay;
  Smoking _smoking = Smoking.no;
  Pets _pets = Pets.okayWithPets;
  double _clean = 7;
  double _cook = 5;
  double _noise = 4;
  double _budgetMin = 600;
  double _budgetMax = 1400;

  @override
  void initState() {
    super.initState();
    _photo.text = 'https://picsum.photos/seed/meprofile/600/800';
    _name.text = 'Alex';
    _city.text = 'Your city';
    _about.text =
        'Tell roommates about your lifestyle and what you are looking for.';
    _occ.text = 'Remote';
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _about.dispose();
    _occ.dispose();
    _photo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final url = _photo.text.trim().isNotEmpty
        ? _photo.text.trim()
        : 'https://picsum.photos/seed/meprofile/600/800';
    final user = RoommateUser(
      id: AppConstants.currentUserId,
      name: _name.text.trim().isEmpty ? 'You' : _name.text.trim(),
      age: 25,
      gender: _gender,
      city: _city.text.trim().isEmpty ? 'Your city' : _city.text.trim(),
      photos: [url],
      aboutMe: _about.text.trim(),
      budgetMin: _budgetMin.round(),
      budgetMax: _budgetMax.round(),
      occupation: _occ.text.trim(),
      smoking: _smoking,
      pets: _pets,
      cleanliness: _clean.round(),
      cooking: _cook.round(),
      noiseLevel: _noise.round(),
    );
    await ref.read(appStateProvider.notifier).saveProfile(user);
    if (!mounted) return;
    context.go('/discover');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile setup')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Add at least one photo URL and tell us about your lifestyle.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _photo,
            decoration: const InputDecoration(
              labelText: 'Photo URL',
              hintText: 'https://…',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _city,
            decoration: const InputDecoration(
              labelText: 'City',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Gender>(
            initialValue: _gender,
            decoration: const InputDecoration(
              labelText: 'Gender',
              border: OutlineInputBorder(),
            ),
            items: Gender.values
                .map(
                  (g) => DropdownMenuItem(
                    value: g,
                    child: Text(g.label),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _gender = v ?? _gender),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _about,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'About me',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _occ,
            decoration: const InputDecoration(
              labelText: 'Occupation',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text('Budget \$${_budgetMin.round()} – \$${_budgetMax.round()}'),
          RangeSlider(
            values: RangeValues(_budgetMin, _budgetMax),
            min: 300,
            max: 3000,
            divisions: 27,
            onChanged: (r) => setState(() {
              _budgetMin = r.start;
              _budgetMax = r.end;
            }),
          ),
          _slider('Cleanliness', _clean, (v) => setState(() => _clean = v)),
          _slider('Cooking', _cook, (v) => setState(() => _cook = v)),
          _slider('Noise tolerance', _noise, (v) => setState(() => _noise = v)),
          const SizedBox(height: 8),
          SegmentedButton<Smoking>(
            segments: const [
              ButtonSegment(value: Smoking.no, label: Text('Non-smoker')),
              ButtonSegment(value: Smoking.yes, label: Text('Smoker')),
            ],
            selected: {_smoking},
            onSelectionChanged: (s) =>
                setState(() => _smoking = s.first),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Pets>(
            initialValue: _pets,
            decoration: const InputDecoration(
              labelText: 'Pets',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: Pets.hasPets,
                child: Text('Has pets'),
              ),
              DropdownMenuItem(
                value: Pets.okayWithPets,
                child: Text('Okay with pets'),
              ),
              DropdownMenuItem(
                value: Pets.noPets,
                child: Text('No pets'),
              ),
            ],
            onChanged: (v) => setState(() => _pets = v ?? _pets),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            child: const Text('Finish & go to Discover'),
          ),
        ],
      ),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.round()}/10'),
        Slider(
          value: value,
          min: 1,
          max: 10,
          divisions: 9,
          label: '${value.round()}',
          onChanged: onChanged,
        ),
      ],
    );
  }
}
