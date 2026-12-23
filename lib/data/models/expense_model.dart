class ExpenseModel {
  final String id;
  final String title;
  final String category; // SirketGideri, Vergi-KDV, Vergi-SGK, Cek, AracGideri
  final double amount;
  final DateTime dueDate;
  final bool isPaid;
  final String paymentMethod; // Havale/EFT, Kredi Karti, Cek, Nakit
  final DateTime updatedAt;
  final bool isSynced;

  const ExpenseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.dueDate,
    required this.isPaid,
    required this.paymentMethod,
    required this.updatedAt,
    this.isSynced = false,
  });

  ExpenseModel copyWith({
    String? title,
    String? category,
    double? amount,
    DateTime? dueDate,
    bool? isPaid,
    String? paymentMethod,
    DateTime? updatedAt,
    bool? isSynced,
  }) =>
      ExpenseModel(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        amount: amount ?? this.amount,
        dueDate: dueDate ?? this.dueDate,
        isPaid: isPaid ?? this.isPaid,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'due_date': dueDate.toIso8601String(),
        'is_paid': isPaid ? 1 : 0,
        'payment_method': paymentMethod,
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String,
        amount: (map['amount'] as num).toDouble(),
        dueDate: DateTime.parse(map['due_date'] as String),
        isPaid: map['is_paid'] == 1 || map['is_paid'] == true,
        paymentMethod: (map['payment_method'] ?? 'Havale/EFT') as String,
        updatedAt: DateTime.parse(map['updated_at'] as String),
        isSynced: (map['is_synced'] ?? 1) == 1 || map['is_synced'] == true,
      );
}
