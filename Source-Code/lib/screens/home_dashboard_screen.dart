import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../widgets/medicine_card.dart';
import '../widgets/screen_header.dart';
import 'home_destination.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.medicines,
    required this.onNavigate,
  });

  final List<Medicine> medicines;
  final ValueChanged<HomeDestination> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final expiringSoon =
        medicines.where((medicine) => medicine.isExpiringSoon).toList()..sort(
          (first, second) => first.expiryDate.compareTo(second.expiryDate),
        );
    final expired = medicines.where((medicine) => medicine.isExpired).toList()
      ..sort((first, second) => first.expiryDate.compareTo(second.expiryDate));
    final lowStock = medicines.where((medicine) => medicine.isLowStock).toList()
      ..sort((first, second) => first.quantity.compareTo(second.quantity));
    final hasAlerts =
        expiringSoon.isNotEmpty || expired.isNotEmpty || lowStock.isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const ScreenHeader(
            title: 'MedCabinet',
            subtitle: 'Welcome! Your family’s medicine cabinet, at a glance.',
            icon: Icons.home_outlined,
          ),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _DashboardStatCard(
                icon: Icons.medication_outlined,
                label: 'Total medicines',
                value: medicines.length,
                onTap: () => onNavigate(HomeDestination.medicines),
              ),
              _DashboardStatCard(
                icon: Icons.inventory_2_outlined,
                label: 'Low stock',
                value: lowStock.length,
                onTap: () => onNavigate(HomeDestination.alerts),
              ),
              _DashboardStatCard(
                icon: Icons.event_outlined,
                label: 'Expiring soon',
                value: expiringSoon.length,
                onTap: () => onNavigate(HomeDestination.alerts),
              ),
              _DashboardStatCard(
                icon: Icons.event_busy_outlined,
                label: 'Expired',
                value: expired.length,
                onTap: () => onNavigate(HomeDestination.alerts),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  hasAlerts ? 'Needs attention' : 'Medicine cabinet',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onNavigate(HomeDestination.medicines),
                child: const Text('View medicines'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (medicines.isEmpty)
            _EmptyCabinetCard(
              onAddMedicine: () => onNavigate(HomeDestination.medicines),
            )
          else if (!hasAlerts)
            const _AllClearCard()
          else ...[
            if (expiringSoon.isNotEmpty)
              _MedicineAlertSection(
                title: 'Expiring soon',
                icon: Icons.event_outlined,
                medicines: expiringSoon,
                onViewAlerts: () => onNavigate(HomeDestination.alerts),
              ),
            if (expired.isNotEmpty) ...[
              _MedicineAlertSection(
                title: 'Expired medicines',
                icon: Icons.event_busy_outlined,
                medicines: expired,
                onViewAlerts: () => onNavigate(HomeDestination.alerts),
              ),
              const _DisposalReminderCard(),
            ],
            if (lowStock.isNotEmpty)
              _MedicineAlertSection(
                title: 'Low stock',
                icon: Icons.inventory_2_outlined,
                medicines: lowStock,
                onViewAlerts: () => onNavigate(HomeDestination.alerts),
              ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QuickLinkCard(
                  icon: Icons.medical_services_outlined,
                  title: 'First aid',
                  onTap: () => onNavigate(HomeDestination.firstAid),
                  color: colors.primaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickLinkCard(
                  icon: Icons.notifications_outlined,
                  title: 'Alerts',
                  onTap: () => onNavigate(HomeDestination.alerts),
                  color: colors.secondaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 22, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$value',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedicineAlertSection extends StatelessWidget {
  const _MedicineAlertSection({
    required this.title,
    required this.icon,
    required this.medicines,
    required this.onViewAlerts,
  });

  final String title;
  final IconData icon;
  final List<Medicine> medicines;
  final VoidCallback onViewAlerts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shownMedicines = medicines.take(2).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text('${medicines.length}'),
            ],
          ),
          const SizedBox(height: 8),
          ...shownMedicines.map(
            (medicine) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: MedicineCard(medicine: medicine),
            ),
          ),
          if (medicines.length > shownMedicines.length)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onViewAlerts,
                child: const Text('View all alerts'),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyCabinetCard extends StatelessWidget {
  const _EmptyCabinetCard({required this.onAddMedicine});

  final VoidCallback onAddMedicine;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.medication_outlined, size: 34, color: colors.primary),
            const SizedBox(height: 8),
            Text(
              'No medicines added yet',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Start your household list whenever you’re ready.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onAddMedicine,
              icon: const Icon(Icons.add),
              label: const Text('Add a medicine'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllClearCard extends StatelessWidget {
  const _AllClearCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: colors.primary),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'No expiry or low-stock items need attention right now.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DisposalReminderCard extends StatelessWidget {
  const _DisposalReminderCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: const Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.delete_outline),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Disposal reminder: use a local medicine take-back option or ask a pharmacist. Do not flush medicine unless its label or local guidance says to.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLinkCard extends StatelessWidget {
  const _QuickLinkCard({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: colors.onPrimaryContainer, size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
