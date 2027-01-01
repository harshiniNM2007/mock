import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../widgets/medicine_card.dart';
import '../widgets/screen_header.dart';

enum _MedicineStatusFilter {
  all('All statuses'),
  expired('Expired'),
  expiringSoon('Expiring soon'),
  lowStock('Low stock');

  const _MedicineStatusFilter(this.label);

  final String label;
}

enum _MedicineSortOrder {
  expirySoonest('Expiry date · soonest first'),
  expiryLatest('Expiry date · latest first'),
  quantityLowest('Quantity · low to high'),
  quantityHighest('Quantity · high to low');

  const _MedicineSortOrder(this.label);

  final String label;
}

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
  String _categoryFilter = 'all';
  _MedicineStatusFilter _statusFilter = _MedicineStatusFilter.all;
  _MedicineSortOrder _sortOrder = _MedicineSortOrder.expirySoonest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.trim().toLowerCase();
    final visibleMedicines = widget.medicines.where((medicine) {
      return medicine.name.toLowerCase().contains(query) &&
          (_categoryFilter == 'all' || medicine.type.name == _categoryFilter) &&
          _matchesStatus(medicine);
    }).toList()..sort(_compareMedicines);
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
              hintText: 'Search medicines by name',
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: const ValueKey('medicineCategoryFilter'),
                  initialValue: _categoryFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    const DropdownMenuItem(
                      value: 'all',
                      child: Text('All types'),
                    ),
                    ...MedicineType.values.map(
                      (type) => DropdownMenuItem(
                        value: type.name,
                        child: Text(type.label),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _categoryFilter = value);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<_MedicineStatusFilter>(
                  key: const ValueKey('medicineStatusFilter'),
                  initialValue: _statusFilter,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: _MedicineStatusFilter.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _statusFilter = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<_MedicineSortOrder>(
            key: const ValueKey('medicineSortOrder'),
            initialValue: _sortOrder,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Sort by'),
            items: _MedicineSortOrder.values
                .map(
                  (order) =>
                      DropdownMenuItem(value: order, child: Text(order.label)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _sortOrder = value);
              }
            },
          ),
          const SizedBox(height: 14),
          if (visibleMedicines.isEmpty)
            _EmptyCabinet(
              message: widget.medicines.isEmpty
                  ? 'Your cabinet is ready'
                  : query.isNotEmpty
                  ? 'No medicines found'
                  : 'No medicines match these filters',
              detail: widget.medicines.isEmpty
                  ? 'Add a medicine to keep the household organized.'
                  : 'Try changing your search or filters.',
            )
          else if (_statusFilter == _MedicineStatusFilter.all)
            ..._buildExpirySections(visibleMedicines)
          else
            ..._buildSection(
              _statusFilter == _MedicineStatusFilter.lowStock
                  ? 'Low stock medicines'
                  : _statusFilter == _MedicineStatusFilter.expired
                  ? 'Expired medicines'
                  : _statusFilter.label,
              visibleMedicines,
            ),
        ],
      ),
    );
  }

  List<Widget> _buildExpirySections(List<Medicine> medicines) {
    final expired = medicines.where((medicine) => medicine.isExpired).toList();
    final expiringSoon = medicines
        .where((medicine) => medicine.isExpiringSoon)
        .toList();
    final other = medicines
        .where((medicine) => !medicine.isExpired && !medicine.isExpiringSoon)
        .toList();

    return [
      ..._buildSection('Expired medicines', expired),
      ..._buildSection('Expiring soon', expiringSoon),
      ..._buildSection('Other medicines', other),
    ];
  }

  List<Widget> _buildSection(String title, List<Medicine> medicines) {
    if (medicines.isEmpty) return [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      ...medicines.map(
        (medicine) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MedicineCard(
            medicine: medicine,
            onEdit: () => widget.onEdit(medicine),
            onDelete: () => widget.onDelete(medicine),
          ),
        ),
      ),
    ];
  }

  bool _matchesStatus(Medicine medicine) => switch (_statusFilter) {
    _MedicineStatusFilter.all => true,
    _MedicineStatusFilter.expired => medicine.isExpired,
    _MedicineStatusFilter.expiringSoon => medicine.isExpiringSoon,
    _MedicineStatusFilter.lowStock => medicine.isLowStock,
  };

  int _compareMedicines(Medicine first, Medicine second) {
    final comparison = switch (_sortOrder) {
      _MedicineSortOrder.expirySoonest => first.expiryDate.compareTo(
        second.expiryDate,
      ),
      _MedicineSortOrder.expiryLatest => second.expiryDate.compareTo(
        first.expiryDate,
      ),
      _MedicineSortOrder.quantityLowest => first.quantity.compareTo(
        second.quantity,
      ),
      _MedicineSortOrder.quantityHighest => second.quantity.compareTo(
        first.quantity,
      ),
    };
    return comparison != 0
        ? comparison
        : first.name.toLowerCase().compareTo(second.name.toLowerCase());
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
  const _EmptyCabinet({required this.message, required this.detail});

  final String message;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
      child: Column(
        children: [
          Icon(
            message == 'Your cabinet is ready'
                ? Icons.medication_outlined
                : Icons.search_off,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            detail,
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
