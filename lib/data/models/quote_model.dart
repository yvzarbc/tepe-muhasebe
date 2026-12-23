class QuoteModel {
  final String id;
  final String quoteNumber;
  final String clientName;
  final String itemSummary;
  final double totalAreaSqm;
  final double unitPricePerSqm;
  final double vatRate;
  final double grandTotal;
  final String status; // Taslak, Gonderildi, Onaylandi, Reddedildi
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const QuoteModel({
    required this.id,
    required this.quoteNumber,
    required this.clientName,
    required this.itemSummary,
    required this.totalAreaSqm,
    required this.unitPricePerSqm,
    this.vatRate = 0.20,
    required this.grandTotal,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  double get subtotal => totalAreaSqm * unitPricePerSqm;
  double get vatAmount => subtotal * vatRate;

  QuoteModel copyWith({
    String? quoteNumber,
    String? clientName,
    String? itemSummary,
    double? totalAreaSqm,
    double? unitPricePerSqm,
    double? vatRate,
    double? grandTotal,
    String? status,
    DateTime? updatedAt,
    bool? isSynced,
  }) =>
      QuoteModel(
        id: id,
        quoteNumber: quoteNumber ?? this.quoteNumber,
        clientName: clientName ?? this.clientName,
        itemSummary: itemSummary ?? this.itemSummary,
        totalAreaSqm: totalAreaSqm ?? this.totalAreaSqm,
        unitPricePerSqm: unitPricePerSqm ?? this.unitPricePerSqm,
        vatRate: vatRate ?? this.vatRate,
        grandTotal: grandTotal ?? this.grandTotal,
        status: status ?? this.status,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isSynced: isSynced ?? this.isSynced,
      );

  Map<String, dynamic> toLocalMap() => {
        'id': id,
        'quote_number': quoteNumber,
        'client_name': clientName,
        'item_summary': itemSummary,
        'total_area_sqm': totalAreaSqm,
        'unit_price_per_sqm': unitPricePerSqm,
        'vat_rate': vatRate,
        'grand_total': grandTotal,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      };

  factory QuoteModel.fromMap(Map<String, dynamic> map) => QuoteModel(
        id: map['id'] as String,
        quoteNumber: map['quote_number'] as String,
        clientName: map['client_name'] as String,
        itemSummary: map['item_summary'] as String,
        totalAreaSqm: (map['total_area_sqm'] as num).toDouble(),
        unitPricePerSqm: (map['unit_price_per_sqm'] as num).toDouble(),
        vatRate: (map['vat_rate'] as num).toDouble(),
        grandTotal: (map['grand_total'] as num).toDouble(),
        status: map['status'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
        isSynced: (map['is_synced'] ?? 1) == 1 || map['is_synced'] == true,
      );
}
