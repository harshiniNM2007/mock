import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';
import '../screens/barcode_scanner_screen.dart';

class MedicineFormDialog extends StatefulWidget {
  const MedicineFormDialog({super.key, this.medicine});

  final Medicine? medicine;

  @override
  State<MedicineFormDialog> createState() => _MedicineFormDialogState();
}

class _MedicineFormDialogState extends State<MedicineFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _strengthController;
  late final TextEditingController _quantityController;
  late final TextEditingController _memberController;
  late final TextEditingController _storageLocationController;
  late final TextEditingController _barcodeController;
  late MedicineType _type;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    final medicine = widget.medicine;
    _nameController = TextEditingController(text: medicine?.name ?? '');
    _strengthController = TextEditingController(text: medicine?.strength ?? '');
    _quantityController = TextEditingController(
      text: '${medicine?.quantity ?? 1}',
    );
    _memberController = TextEditingController(text: medicine?.member ?? 'Me');
    _storageLocationController = TextEditingController(
      text: medicine?.storageLocation ?? '',
    );
    _barcodeController = TextEditingController(text: medicine?.barcode ?? '');
    _type = medicine?.type ?? MedicineType.tablet;
    _expiryDate = medicine?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _strengthController.dispose();
    _quantityController.dispose();
    _memberController.dispose();
    _storageLocationController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.medicine == null ? 'Add medicine' : 'Edit medicine'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Medicine name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a medicine name'
                    : null,
              ),
              DropdownButtonFormField<MedicineType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Medicine type'),
                items: MedicineType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type.label),
                      ),
                    )
                    .toList(),
                onChanged: (type) {
                  if (type != null) setState(() => _type = type);
                },
              ),
              TextFormField(
                controller: _strengthController,
                decoration: const InputDecoration(labelText: 'Strength'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the medicine strength'
                    : null,
              ),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity on hand',
                ),
                validator: (value) {
                  final quantity = int.tryParse(value ?? '');
                  return quantity == null || quantity < 0
                      ? 'Enter a whole number of 0 or more'
                      : null;
                },
              ),
              TextFormField(
                controller: _memberController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'For family member',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a family member'
                    : null,
              ),
              TextFormField(
                controller: _storageLocationController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Storage location',
                  hintText: 'e.g. Hallway cabinet',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter where this medicine is stored'
                    : null,
              ),
              TextFormField(
                controller: _barcodeController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'Barcode (optional)',
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _scanBarcode,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan barcode'),
                ),
              ),
              FormField<DateTime>(
                initialValue: _expiryDate,
                validator: (date) =>
                    date == null ? 'Select an expiry date' : null,
                builder: (field) {
                  final theme = Theme.of(context);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Expiry date *',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 4),
                      OutlinedButton.icon(
                        onPressed: () => _chooseExpiryDate(field),
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          field.value == null
                              ? 'Select expiry date'
                              : _formatDate(field.value!),
                        ),
                      ),
                      if (field.hasError) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            field.errorText!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }

  Future<void> _chooseExpiryDate(FormFieldState<DateTime> field) async {
    final today = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? today,
      firstDate: DateTime(today.year - 20),
      lastDate: DateTime(today.year + 30),
    );
    if (selectedDate != null && mounted) {
      _expiryDate = selectedDate;
      field.didChange(selectedDate);
    }
  }

  Future<void> _scanBarcode() async {
    FocusScope.of(context).unfocus();
    final barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (barcode != null && mounted) {
      _barcodeController.text = barcode;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final expiryDate = _expiryDate;
    if (expiryDate == null) return;

    final current = widget.medicine;
    Navigator.pop(
      context,
      Medicine(
        id: current?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        type: _type,
        strength: _strengthController.text.trim(),
        quantity: int.parse(_quantityController.text),
        member: _memberController.text.trim(),
        expiryDate: DateTime(expiryDate.year, expiryDate.month, expiryDate.day),
        storageLocation: _storageLocationController.text.trim(),
        barcode: _barcodeController.text.trim(),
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
