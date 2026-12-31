import 'package:material_ui/material_ui.dart';

import '../models/medicine.dart';

class MedicineFormDialog extends StatefulWidget {
  const MedicineFormDialog({super.key, this.medicine});

  final Medicine? medicine;

  @override
  State<MedicineFormDialog> createState() => _MedicineFormDialogState();
}

class _MedicineFormDialogState extends State<MedicineFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _quantityController;
  late final TextEditingController _memberController;
  late DateTime _expiryDate;

  @override
  void initState() {
    super.initState();
    final medicine = widget.medicine;
    _nameController = TextEditingController(text: medicine?.name ?? '');
    _dosageController = TextEditingController(text: medicine?.dosage ?? '');
    _quantityController = TextEditingController(
      text: '${medicine?.quantity ?? 1}',
    );
    _memberController = TextEditingController(text: medicine?.member ?? 'Me');
    _expiryDate =
        medicine?.expiryDate ?? DateTime.now().add(const Duration(days: 180));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _quantityController.dispose();
    _memberController.dispose();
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
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Strength / notes (optional)',
                ),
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
                      ? 'Enter a quantity of 0 or more'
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
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Expiry date',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: _chooseExpiryDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(_formatDate(_expiryDate)),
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

  Future<void> _chooseExpiryDate() async {
    final today = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expiryDate.isBefore(today) ? today : _expiryDate,
      firstDate: DateTime(today.year - 20),
      lastDate: DateTime(today.year + 30),
    );
    if (selectedDate != null) {
      setState(() => _expiryDate = selectedDate);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final current = widget.medicine;
    Navigator.pop(
      context,
      Medicine(
        id: current?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        quantity: int.parse(_quantityController.text),
        member: _memberController.text.trim(),
        expiryDate: DateTime(
          _expiryDate.year,
          _expiryDate.month,
          _expiryDate.day,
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
