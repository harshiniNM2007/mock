import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../widgets/medicine_card.dart';
import '../widgets/screen_header.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({
    super.key,
    required this.medicines,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Medicine> medicines;
  final ValueChanged<Medicine> onEdit;
  final ValueChanged<Medicine> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiring =
        medicines
            .where((medicine) => medicine.isExpired || medicine.isExpiringSoon)
            .toList()
          ..sort(
            (first, second) => first.expiryDate.compareTo(second.expiryDate),
          );
    final lowStock = medicines.where((medicine) => medicine.isLowStock).toList()
      ..sort((first, second) => first.quantity.compareTo(second.quantity));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: [
          const ScreenHeader(
            title: 'Alerts',
            subtitle: 'A heads-up about dates and supplies you entered.',
            icon: Icons.notifications_active_outlined,
          ),
          const SizedBox(height: 24),
          if (expiring.isEmpty && lowStock.isEmpty)
            const _ReminderEmptyState()
          else ...[
            _SectionTitle(
              title: 'Expiry to check',
              count: expiring.length,
              icon: Icons.event_busy_outlined,
            ),
            const SizedBox(height: 10),
            if (expiring.isEmpty)
              const _QuietMessage(
                message: 'No medicines expiring in the next 30 days.',
              )
            else
              ...expiring.map(
                (medicine) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MedicineCard(
                    medicine: medicine,
                    onEdit: () => onEdit(medicine),
                    onDelete: () => onDelete(medicine),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            _SectionTitle(
              title: 'Running low',
              count: lowStock.length,
              icon: Icons.inventory_2_outlined,
            ),
            const SizedBox(height: 10),
            if (lowStock.isEmpty)
              const _QuietMessage(
                message: 'No medicines with 3 or fewer units.',
              )
            else
              ...lowStock.map(
                (medicine) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MedicineCard(
                    medicine: medicine,
                    onEdit: () => onEdit(medicine),
                    onDelete: () => onDelete(medicine),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 12),
          Text(
            'These are organizational reminders only. Follow the medicine label and your healthcare professional’s instructions.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Text('$count', style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}

class _QuietMessage extends StatelessWidget {
  const _QuietMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _ReminderEmptyState extends StatelessWidget {
  const _ReminderEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 18),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none,
            size: 44,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'No alerts yet',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          const Text(
            'Add expiry dates and quantities to see household check-ins here.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
