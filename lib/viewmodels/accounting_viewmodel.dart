import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../core/errors/app_exception.dart';
import '../data/models/account_model.dart';
import '../data/models/expense_model.dart';
import '../data/models/project_model.dart';
import '../data/models/quote_model.dart';
import '../data/repositories/accounting_repository.dart';

class AccountingViewModel extends ChangeNotifier {
  final AccountingRepository _repository;
  final Uuid _uuid = const Uuid();

  AccountingViewModel({AccountingRepository? repository})
      : _repository = repository ?? AccountingRepository();

  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isDarkMode = false;
  String? _errorMessage;
  String _syncStatus = 'Yerel SQLite Hazır • Çevrimdışı Öncelikli';

  List<AccountModel> _accounts = [];
  List<ProjectModel> _projects = [];
  List<ExpenseModel> _expenses = [];
  List<QuoteModel> _quotes = [];

  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isDarkMode => _isDarkMode;
  String? get errorMessage => _errorMessage;
  String get syncStatus => _syncStatus;

  List<AccountModel> get accounts => List.unmodifiable(_accounts);
  List<ProjectModel> get projects => List.unmodifiable(_projects);
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  List<QuoteModel> get quotes => List.unmodifiable(_quotes);

  // Dashboard KPIs matching tepe-pancur.vercel.app
  double get totalKasaBanka => _accounts
      .where((a) => a.accountType == 'Banka')
      .fold(0.0, (s, a) => s + a.balance);
  double get totalAlacak => _accounts
      .where((a) => a.accountType == 'Musteri' && a.balance > 0)
      .fold(0.0, (s, a) => s + a.balance);
  double get totalBorc => _accounts
      .where((a) => a.balance < 0)
      .fold(0.0, (s, a) => s + a.balance.abs());
  double get totalGiderBekleyen => _expenses
      .where((e) => !e.isPaid)
      .fold(0.0, (s, e) => s + e.amount);

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await Future.wait([
        _repository.getAccounts(),
        _repository.getProjects(),
        _repository.getExpenses(),
        _repository.getQuotes(),
      ]);
      _accounts = res[0] as List<AccountModel>;
      _projects = res[1] as List<ProjectModel>;
      _expenses = res[2] as List<ExpenseModel>;
      _quotes = res[3] as List<QuoteModel>;
    } on AppException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Veriler yüklenemedi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> syncWithCloud() async {
    _isSyncing = true;
    notifyListeners();
    try {
      _syncStatus = await _repository.syncAll();
      await loadAll();
      return _syncStatus;
    } catch (e) {
      _syncStatus = 'Senkronizasyon hatası: $e';
      return _syncStatus;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<String> createBackup() => _repository.exportJsonBackup();

  Future<void> addAccount({required String name, required String type, required double balance, String notes = ''}) async {
    if (name.trim().isEmpty) throw const ValidationException('Cari adı boş bırakılamaz.');
    await _repository.saveAccount(AccountModel(
      id: _uuid.v4(), name: name.trim(), accountType: type, balance: balance, notes: notes.trim(), updatedAt: DateTime.now(),
    ));
    await loadAll();
  }

  Future<void> addProject({required String title, required String clientName, required String category, required double widthCm, required double heightCm, required double budget, double paidAmount = 0}) async {
    if (title.trim().isEmpty) throw const ValidationException('Proje başlığı zorunludur.');
    await _repository.saveProject(ProjectModel(
      id: _uuid.v4(), title: title.trim(), clientName: clientName.trim(), category: category,
      widthCm: widthCm, heightCm: heightCm, areaSqm: (widthCm * heightCm) / 10000.0,
      budget: budget, paidAmount: paidAmount, status: 'Planlandi', updatedAt: DateTime.now(),
    ));
    await loadAll();
  }

  Future<void> updateProjectStatus(ProjectModel p, String status) async {
    await _repository.saveProject(p.copyWith(status: status));
    await loadAll();
  }

  Future<void> addExpense({required String title, required String category, required double amount, required String method}) async {
    if (title.trim().isEmpty || amount <= 0) throw const ValidationException('Geçerli açıklama ve tutar giriniz.');
    await _repository.saveExpense(ExpenseModel(
      id: _uuid.v4(), title: title.trim(), category: category, amount: amount,
      dueDate: DateTime.now().add(const Duration(days: 7)), isPaid: false, paymentMethod: method, updatedAt: DateTime.now(),
    ));
    await loadAll();
  }

  Future<void> toggleExpensePaid(ExpenseModel e) async {
    await _repository.saveExpense(e.copyWith(isPaid: !e.isPaid));
    await loadAll();
  }

  Future<void> addQuote({required String clientName, required String summary, required double areaSqm, required double unitPrice}) async {
    if (clientName.trim().isEmpty || areaSqm <= 0 || unitPrice <= 0) {
      throw const ValidationException('Müşteri, m² ve birim fiyat zorunludur.');
    }
    final grand = areaSqm * unitPrice * 1.20;
    await _repository.saveQuote(QuoteModel(
      id: _uuid.v4(),
      quoteNumber: 'TP-2026-${(_quotes.length + 41).toString().padLeft(3, '0')}',
      clientName: clientName.trim(),
      itemSummary: summary.trim(),
      totalAreaSqm: areaSqm,
      unitPricePerSqm: unitPrice,
      grandTotal: grand,
      status: 'Gonderildi',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
    await loadAll();
  }

  Future<void> convertQuoteToProject(QuoteModel q) async {
    await _repository.saveQuote(q.copyWith(status: 'Onaylandi'));
    await addProject(
      title: '${q.quoteNumber} — ${q.itemSummary}',
      clientName: q.clientName,
      category: 'Panjur',
      widthCm: (q.totalAreaSqm * 10000.0) / 250.0,
      heightCm: 250.0,
      budget: q.grandTotal,
    );
  }
}
