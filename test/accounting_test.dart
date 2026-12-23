import 'package:flutter_test/flutter_test.dart';
import 'package:tepe_muhasebe/data/models/project_model.dart';
import 'package:tepe_muhasebe/data/models/quote_model.dart';

void main() {
  group('Tepe Muhasebe Domain Calculations', () {
    test('ProjectModel calculates remaining balance and payment progress accurately', () {
      final project = ProjectModel(
        id: 'test-prj-1',
        title: 'Test Shutter',
        clientName: 'Test Client',
        category: 'Shutter',
        widthCm: 400,
        heightCm: 250,
        areaSqm: 10.0,
        budget: 100000,
        paidAmount: 40000,
        status: 'InProgress',
        updatedAt: DateTime(2026, 12, 23),
      );

      expect(project.remainingBalance, 60000);
      expect(project.paymentProgress, closeTo(0.4, 0.001));
    });

    test('QuoteModel computes subtotal and 20% KDV accurately', () {
      final quote = QuoteModel(
        id: 'test-qt-1',
        quoteNumber: 'TP-2026-099',
        clientName: 'Test Client',
        itemSummary: 'Aluminum Shutter',
        totalAreaSqm: 10.0,
        unitPricePerSqm: 5000.0,
        vatRate: 0.20,
        grandTotal: 60000.0,
        status: 'Sent',
        createdAt: DateTime(2026, 12, 23),
        updatedAt: DateTime(2026, 12, 23),
      );

      expect(quote.subtotal, 50000.0);
      expect(quote.vatAmount, 10000.0);
      expect(quote.grandTotal, 60000.0);
    });
  });
}
