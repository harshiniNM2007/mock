import 'package:material_ui/material_ui.dart';

import '../widgets/screen_header.dart';

class FirstAidScreen extends StatelessWidget {
  const FirstAidScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const ScreenHeader(
            title: 'First aid',
            subtitle: 'A few safe basics for common situations.',
            icon: Icons.medical_services_outlined,
          ),
          const SizedBox(height: 22),
          Card(
            color: colors.primaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.emergency_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'For a life-threatening emergency, contact your local emergency services immediately and follow the dispatcher’s instructions.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Quick reference',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          const _FirstAidCard(
            icon: Icons.healing_outlined,
            title: 'Minor cuts and scrapes',
            description: 'Wash your hands, rinse the wound with clean running water, and cover it with a clean dressing. Seek medical care for deep wounds or signs of infection.',
          ),
          const SizedBox(height: 10),
          const _FirstAidCard(
            icon: Icons.local_fire_department_outlined,
            title: 'Minor burns',
            description: 'Cool the area with clean, cool running water. Do not apply ice. Get medical help for large, deep, or concerning burns.',
          ),
          const SizedBox(height: 10),
          const _FirstAidCard(
            icon: Icons.air_outlined,
            title: 'Choking',
            description: 'Call emergency services if someone cannot breathe, cough, or speak. Give choking first aid only if you are trained to do so.',
          ),
          const SizedBox(height: 16),
          Text(
            'This quick reference is not a substitute for professional training, medical advice, or emergency care.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _FirstAidCard extends StatelessWidget {
  const _FirstAidCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
