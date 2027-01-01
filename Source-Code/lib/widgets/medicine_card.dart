import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';

class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.medicine,
    this.onEdit,
    this.onDelete,
  });

  final Medicine medicine;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expiryColor = medicine.isExpired
        ? theme.colorScheme.error
        : medicine.daysUntilExpiry <= 30
        ? const Color(0xFF9A5B00)
        : theme.colorScheme.onSurfaceVariant;
    final expiryLabel = medicine.isExpired
        ? 'Expired ${_formatDate(medicine.expiryDate)}'
        : medicine.daysUntilExpiry == 0
        ? 'Expires today · ${_formatDate(medicine.expiryDate)}'
        : medicine.daysUntilExpiry <= 30
        ? 'Expires in ${medicine.daysUntilExpiry} ${medicine.daysUntilExpiry == 1 ? 'day' : 'days'} · ${_formatDate(medicine.expiryDate)}'
        : 'Expires ${_formatDate(medicine.expiryDate)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.medication_outlined,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${medicine.type.label} · ${medicine.strength}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'For ${medicine.member}  ·  ${medicine.quantity} left',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (medicine.storageLocation.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Stored in ${medicine.storageLocation}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (medicine.barcode.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Barcode ${medicine.barcode}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    expiryLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: expiryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (onEdit != null && onDelete != null)
              PopupMenuButton<String>(
                tooltip: 'Medicine options',
                onSelected: (choice) =>
                    choice == 'edit' ? onEdit!() : onDelete!(),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
