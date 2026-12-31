import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../widgets/medicine_card.dart';
import '../widgets/screen_header.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({
    super.key,
    required this.medicines,
    required this.onAddMedicine,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Medicine> medicines;
  final VoidCallback onAddMedicine;
  final ValueChanged<Medicine> onEdit;
  final ValueChanged<Medicine> onDelete;

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleMedicines =
        widget.medicines.where((medicine) {
          final query = _query.trim().toLowerCase();
          return medicine.name.toLowerCase().contains(query) ||
              medicine.member.toLowerCase().contains(query) ||
              medicine.type.label.toLowerCase().contains(query) ||
              medicine.strength.toLowerCase().contains(query) ||
              medicine.storageLocation.toLowerCase().contains(query);
        }).toList()..sort(
          (first, second) =>
              first.name.toLowerCase().compareTo(second.name.toLowerCase()),
        );
    final attentionCount = widget.medicines.where(_needsAttention).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: [
          const ScreenHeader(
            title: 'Medicines',
            subtitle: 'Your household inventory, all in one place.',
            icon: Icons.medication_outlined,
          ),
          const SizedBox(height: 20),
          _OverviewCard(
            medicineCount: widget.medicines.length,
            attentionCount: attentionCount,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your cabinet',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: widget.onAddMedicine,
                icon: const Icon(Icons.add),
                label: const Text('Add medicine'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search medicines or family',
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 14),
          if (visibleMedicines.isEmpty)
            _EmptyCabinet(isSearching: _query.isNotEmpty)
          else
            ...visibleMedicines.map(
              (medicine) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MedicineCard(
                  medicine: medicine,
                  onEdit: () => widget.onEdit(medicine),
                  onDelete: () => widget.onDelete(medicine),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _needsAttention(Medicine medicine) => medicine.needsAttention;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.medicineCount,
    required this.attentionCount,
  });

  final int medicineCount;
  final int attentionCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HOME MEDICINE CABINET',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '$medicineCount ${medicineCount == 1 ? 'medicine' : 'medicines'} tracked',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  attentionCount == 0
                      ? 'Everything looks in order'
                      : '$attentionCount to check soon',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0x33FFFFFF),
            child: Icon(
              Icons.medical_services_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCabinet extends StatelessWidget {
  const _EmptyCabinet({required this.isSearching});

  final bool isSearching;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
      child: Column(
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.medication_outlined,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            isSearching ? 'No matching medicines' : 'Your cabinet is ready',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            isSearching
                ? 'Try another name or family member.'
                : 'Add a medicine to keep the household organized.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
