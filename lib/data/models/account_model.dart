class AccountModel {
  final String id;
  final String name;
  final String accountType; // Musteri, Tedarikci, Banka, KrediKarti
  final double balance;
  final String phone;
  final String taxNo;
  final String notes;
  final DateTime updatedAt;
  final bool isSynced;

  const AccountModel({
    required this.id,
    required this.name,
    required this.accountType,
    required this.balance,
    this.phone = '',
    this.taxNo = '',
    this.notes = '',
    required this.updatedAt,
    this.isSynced = false,
  });

  AccountModel copyWith({
    String? name,
    String? accountType,
    double? balance,
    String? phone,
    String? taxNo,
    String? notes,
    DateTime? updatedAt,
    bool? isSynced,
  }) =>
      AccountModel(
        id: id,
        name: name ?? this.name,
        accountType: accountType ?? this.accountType,
        balance: balance ?? this.balance,
        phone: phone ?? this.phone,
        taxNo: taxNo ?? this.taxNo,
        notes: notes ?? this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'name': name,
        'account_type': accountType,
        'balance': balance,
        'phone': phone,
        'tax_no': taxNo,
        'notes': notes,
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory AccountModel.fromMap(Map<String, dynamic> map) => AccountModel(
        id: map['id'] as String,
        name: map['name'] as String,
        accountType: map['account_type'] as String,
        balance: (map['balance'] as num).toDouble(),
        phone: (map['phone'] ?? '') as String,
        taxNo: (map['tax_no'] ?? '') as String,
        notes: (map['notes'] ?? '') as String,
        updatedAt: DateTime.parse(map['updated_at'] as String),
        isSynced: (map['is_synced'] ?? 1) == 1 || map['is_synced'] == true,
      );
}
