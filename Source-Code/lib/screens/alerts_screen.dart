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
    final expired = _sortedByExpiry(
      medicines.where((medicine) => medicine.isExpired).toList(),
    );
    final expiringSoon = _sortedByExpiry(
      medicines.where((medicine) => medicine.isExpiringSoon).toList(),
    );
    final upcomingExpiry = _sortedByExpiry(
      medicines
          .where((medicine) => !medicine.isExpired && !medicine.isExpiringSoon)
          .toList(),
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
          if (medicines.isEmpty)
            const _ReminderEmptyState()
          else ...[
            ..._expirySection(
              title: 'Expired medicines',
              icon: Icons.event_busy_outlined,
              medicines: expired,
              emptyMessage: 'No expired medicines.',
            ),
            ..._expirySection(
              title: 'Expiring soon (next 30 days)',
              icon: Icons.event_outlined,
              medicines: expiringSoon,
              emptyMessage: 'No medicines expiring in the next 30 days.',
            ),
            ..._expirySection(
              title: 'Upcoming expiry dates',
              icon: Icons.calendar_month_outlined,
              medicines: upcomingExpiry,
              emptyMessage: 'No later expiry dates to show.',
            ),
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

  List<Widget> _expirySection({
    required String title,
    required IconData icon,
    required List<Medicine> medicines,
    required String emptyMessage,
  }) {
    return [
      _SectionTitle(title: title, count: medicines.length, icon: icon),
      const SizedBox(height: 10),
      if (medicines.isEmpty)
        _QuietMessage(message: emptyMessage)
      else
        ...medicines.map(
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
    ];
  }

  List<Medicine> _sortedByExpiry(List<Medicine> records) => records
    ..sort((first, second) => first.expiryDate.compareTo(second.expiryDate));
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
