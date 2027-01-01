enum MedicineType {
  tablet('Tablet'),
  capsule('Capsule'),
  liquid('Liquid'),
  drops('Drops'),
  inhaler('Inhaler'),
  cream('Cream / ointment'),
  injection('Injection'),
  other('Other');

  const MedicineType(this.label);

  final String label;

  static MedicineType fromStorage(Object? value) {
    for (final type in values) {
      if (value == type.name || value == type.label) return type;
    }
    return MedicineType.other;
  }
}

class Medicine {
  static const lowStockThreshold = 3;
  static const expiryWarningDays = 30;

  const Medicine({
    required this.id,
    required this.name,
    required this.type,
    required this.strength,
    required this.quantity,
    required this.member,
    required this.expiryDate,
    required this.storageLocation,
    this.barcode = '',
  });

  final String id;
  final String name;
  final MedicineType type;
  final String strength;
  final int quantity;
  final String member;
  final DateTime expiryDate;
  final String storageLocation;
  final String barcode;

  bool get isExpired => expiryDate.isBefore(DateTime.now().dateOnly);

  bool get isExpiringSoon => !isExpired && daysUntilExpiry <= expiryWarningDays;

  bool get isLowStock => quantity <= lowStockThreshold;

  bool get needsAttention => isExpired || isExpiringSoon || isLowStock;

  int get daysUntilExpiry {
    final today = DateTime.now();
    final expiry = DateTime.utc(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );
    final currentDate = DateTime.utc(today.year, today.month, today.day);
    return expiry.difference(currentDate).inDays;
  }

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'strength': strength,
    'quantity': quantity,
    'member': member,
    'expiryDate': expiryDate.toIso8601String(),
    'storageLocation': storageLocation,
    'barcode': barcode,
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    type: MedicineType.fromStorage(json['type']),
    strength: (json['strength'] ?? json['dosage'] ?? '') as String,
    quantity: json['quantity'] as int,
    member: json['member'] as String,
    expiryDate: DateTime.parse(json['expiryDate'] as String).dateOnly,
    storageLocation: json['storageLocation'] as String? ?? '',
    barcode: json['barcode'] as String? ?? '',
  );
}

extension on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
}
