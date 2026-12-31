import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../providers/medicine_provider.dart';
import '../widgets/medicine_form_dialog.dart';
import 'alerts_screen.dart';
import 'first_aid_screen.dart';
import 'home_dashboard_screen.dart';
import 'home_destination.dart';
import 'medicines_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.medicineProvider,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  });

  final MedicineProvider medicineProvider;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeDestination _selectedDestination = HomeDestination.home;

  @override
  void initState() {
    super.initState();
    widget.medicineProvider.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.medicineProvider,
      builder: (context, _) {
        final provider = widget.medicineProvider;
        final pages = <Widget>[
          HomeDashboardScreen(
            medicines: provider.medicines,
            onNavigate: (destination) =>
                setState(() => _selectedDestination = destination),
          ),
          MedicinesScreen(
            medicines: provider.medicines,
            onAddMedicine: () => _addMedicine(context),
            onEdit: (medicine) => _editMedicine(context, medicine),
            onDelete: (medicine) => _deleteMedicine(context, medicine),
          ),
          const FirstAidScreen(),
          AlertsScreen(
            medicines: provider.medicines,
            onEdit: (medicine) => _editMedicine(context, medicine),
            onDelete: (medicine) => _deleteMedicine(context, medicine),
          ),
          SettingsScreen(
            isDarkMode: widget.isDarkMode,
            onDarkModeChanged: widget.onDarkModeChanged,
          ),
        ];

        final shouldShowLoadError =
            provider.loadError != null &&
            (_selectedDestination == HomeDestination.medicines ||
                _selectedDestination == HomeDestination.alerts);

        return Scaffold(
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : shouldShowLoadError
              ? _LoadErrorView(
                  error: provider.loadError!,
                  onRetry: provider.load,
                )
              : IndexedStack(
                  index: _selectedDestination.index,
                  children: pages,
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedDestination.index,
            onDestinationSelected: (index) => setState(
              () => _selectedDestination = HomeDestination.values[index],
            ),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.medication_outlined),
                selectedIcon: Icon(Icons.medication),
                label: 'Medicines',
              ),
              NavigationDestination(
                icon: Icon(Icons.medical_services_outlined),
                selectedIcon: Icon(Icons.medical_services),
                label: 'First Aid',
              ),
              NavigationDestination(
                icon: Icon(Icons.notifications_outlined),
                selectedIcon: Icon(Icons.notifications),
                label: 'Alerts',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addMedicine(BuildContext context) async {
    final medicine = await showDialog<Medicine>(
      context: context,
      builder: (_) => const MedicineFormDialog(),
    );
    if (!context.mounted || medicine == null) return;
    await _runAction(context, () => widget.medicineProvider.add(medicine));
  }

  Future<void> _editMedicine(BuildContext context, Medicine medicine) async {
    final updatedMedicine = await showDialog<Medicine>(
      context: context,
      builder: (_) => MedicineFormDialog(medicine: medicine),
    );
    if (!context.mounted || updatedMedicine == null) return;
    await _runAction(
      context,
      () => widget.medicineProvider.update(updatedMedicine),
    );
  }

  Future<void> _deleteMedicine(BuildContext context, Medicine medicine) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete medicine?'),
        content: Text(
          'Delete ${medicine.name} from your cabinet? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!context.mounted || shouldDelete != true) return;
    await _runAction(
      context,
      () => widget.medicineProvider.remove(medicine.id),
    );
  }

  Future<void> _runAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cabinet updated')));
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your cabinet: $error')),
      );
    }
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_outlined, size: 44),
            const SizedBox(height: 12),
            const Text(
              'Could not load your cabinet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
