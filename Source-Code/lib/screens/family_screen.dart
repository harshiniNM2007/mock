import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../widgets/screen_header.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key, required this.medicines});

  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groupedMedicines = <String, List<Medicine>>{};
    for (final medicine in medicines) {
      groupedMedicines.putIfAbsent(medicine.member, () => []).add(medicine);
    }
    final members = groupedMedicines.keys.toList()
      ..sort(
        (first, second) => first.toLowerCase().compareTo(second.toLowerCase()),
      );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: [
          const ScreenHeader(
            title: 'Family',
            subtitle: 'See what is kept for each person at home.',
            icon: Icons.people_alt_outlined,
          ),
          const SizedBox(height: 22),
          if (members.isEmpty)
            const _FamilyEmptyState()
          else
            ...members.map((member) {
              final memberMedicines = groupedMedicines[member]!;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            child: Icon(
                              Icons.person_outline,
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              member,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${memberMedicines.length} ${memberMedicines.length == 1 ? 'item' : 'items'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      ...memberMedicines.map(
                        (medicine) => Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Row(
                            children: [
                              Icon(
                                Icons.medication_outlined,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 9),
                              Expanded(child: Text(medicine.name)),
                              Text(
                                '${medicine.quantity} left',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 10),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your cabinet is stored locally on this device. It is not shared or synced with other devices.',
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

class _FamilyEmptyState extends StatelessWidget {
  const _FamilyEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 18),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Your household starts here',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          const Text(
            'Add a medicine and assign it to a family member.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
