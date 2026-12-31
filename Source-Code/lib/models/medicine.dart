class Medicine {
  static const lowStockThreshold = 3;
  static const expiryWarningDays = 30;

  const Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.quantity,
    required this.member,
    required this.expiryDate,
  });

  final String id;
  final String name;
  final String dosage;
  final int quantity;
  final String member;
  final DateTime expiryDate;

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
    'dosage': dosage,
    'quantity': quantity,
    'member': member,
    'expiryDate': expiryDate.toIso8601String(),
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    dosage: json['dosage'] as String,
    quantity: json['quantity'] as int,
    member: json['member'] as String,
    expiryDate: DateTime.parse(json['expiryDate'] as String).dateOnly,
  );
}

extension on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
}
