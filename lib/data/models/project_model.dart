class ProjectModel {
  final String id;
  final String title;
  final String clientName;
  final String category; // Panjur, Aluminyum, Cam
  final double widthCm;
  final double heightCm;
  final double areaSqm;
  final double budget;
  final double paidAmount;
  final String status; // Planlandi, DevamEdiyor, Tamamlandi
  final DateTime updatedAt;
  final bool isSynced;

  const ProjectModel({
    required this.id,
    required this.title,
    required this.clientName,
    required this.category,
    required this.widthCm,
    required this.heightCm,
    required this.areaSqm,
    required this.budget,
    required this.paidAmount,
    required this.status,
    required this.updatedAt,
    this.isSynced = false,
  });

  double get remainingBalance => (budget - paidAmount).clamp(0, double.infinity);
  double get paymentProgress => budget <= 0 ? 0 : (paidAmount / budget).clamp(0.0, 1.0);

  ProjectModel copyWith({
    String? title,
    String? clientName,
    String? category,
    double? widthCm,
    double? heightCm,
    double? areaSqm,
    double? budget,
    double? paidAmount,
    String? status,
    DateTime? updatedAt,
    bool? isSynced,
  }) =>
      ProjectModel(
        id: id,
        title: title ?? this.title,
        clientName: clientName ?? this.clientName,
        category: category ?? this.category,
        widthCm: widthCm ?? this.widthCm,
        heightCm: heightCm ?? this.heightCm,
        areaSqm: areaSqm ?? this.areaSqm,
        budget: budget ?? this.budget,
        paidAmount: paidAmount ?? this.paidAmount,
        status: status ?? this.status,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'title': title,
        'client_name': clientName,
        'category': category,
        'width_cm': widthCm,
        'height_cm': heightCm,
        'area_sqm': areaSqm,
        'budget': budget,
        'paid_amount': paidAmount,
        'status': status,
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory ProjectModel.fromMap(Map<String, dynamic> map) => ProjectModel(
        id: map['id'] as String,
        title: map['title'] as String,
        clientName: map['client_name'] as String,
        category: (map['category'] ?? 'Panjur') as String,
        widthCm: (map['width_cm'] as num).toDouble(),
        heightCm: (map['height_cm'] as num).toDouble(),
        areaSqm: (map['area_sqm'] as num).toDouble(),
        budget: (map['budget'] as num).toDouble(),
        paidAmount: (map['paid_amount'] as num).toDouble(),
        status: map['status'] as String,
        updatedAt: DateTime.parse(map['updated_at'] as String),
        isSynced: (map['is_synced'] ?? 1) == 1 || map['is_synced'] == true,
      );
}
