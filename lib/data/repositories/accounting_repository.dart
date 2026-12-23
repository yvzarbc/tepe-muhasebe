import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../local/local_database.dart';
import '../models/account_model.dart';
import '../models/expense_model.dart';
import '../models/project_model.dart';
import '../models/quote_model.dart';
import '../remote/supabase_service.dart';

class AccountingRepository {
  final LocalDatabase _local;
  final SupabaseService _remote;
  final Connectivity _connectivity;

  AccountingRepository({
    LocalDatabase? local,
    SupabaseService? remote,
    Connectivity? connectivity,
  })  : _local = local ?? LocalDatabase.instance,
        _remote = remote ?? SupabaseService(),
        _connectivity = connectivity ?? Connectivity();

  Future<bool> _hasNetwork() async {
    final res = await _connectivity.checkConnectivity();
    return !res.contains(ConnectivityResult.none);
  }

  Future<List<AccountModel>> getAccounts() async =>
      (await _local.queryAll('accounts')).map(AccountModel.fromMap).toList();
  Future<void> saveAccount(AccountModel a) async {
    await _local.upsert('accounts', a.copyWith(updatedAt: DateTime.now(), isSynced: false).toLocalMap());
  }
  Future<void> deleteAccount(String id) => _local.deleteById('accounts', id);

  Future<List<ProjectModel>> getProjects() async =>
      (await _local.queryAll('projects')).map(ProjectModel.fromMap).toList();
  Future<void> saveProject(ProjectModel p) async {
    await _local.upsert('projects', p.copyWith(updatedAt: DateTime.now(), isSynced: false).toLocalMap());
  }

  Future<List<ExpenseModel>> getExpenses() async =>
      (await _local.queryAll('expenses', orderBy: 'due_date ASC')).map(ExpenseModel.fromMap).toList();
  Future<void> saveExpense(ExpenseModel e) async {
    await _local.upsert('expenses', e.copyWith(updatedAt: DateTime.now(), isSynced: false).toLocalMap());
  }
  Future<void> deleteExpense(String id) => _local.deleteById('expenses', id);

  Future<List<QuoteModel>> getQuotes() async =>
      (await _local.queryAll('quotes')).map(QuoteModel.fromMap).toList();
  Future<void> saveQuote(QuoteModel q) async {
    await _local.upsert('quotes', q.copyWith(updatedAt: DateTime.now(), isSynced: false).toLocalMap());
  }

  Future<String> exportJsonBackup() async {
    final dump = {
      'app': 'Tepe Pancur',
      'exported_at': DateTime.now().toIso8601String(),
      'accounts': await _local.queryAll('accounts'),
      'projects': await _local.queryAll('projects'),
      'expenses': await _local.queryAll('expenses'),
      'quotes': await _local.queryAll('quotes'),
    };
    return const JsonEncoder.withIndent('  ').convert(dump);
  }

  Future<String> syncAll() async {
    if (!_remote.isAvailable) {
      return 'Yerel SQLite Modu Aktif (Supabase anahtarı verilirse om_records ile senkronize olur)';
    }
    if (!await _hasNetwork()) {
      return 'Çevrimdışı — Tüm kayıtlar yerel SQLite veritabanında güvende';
    }
    int pushed = 0;
    for (final table in ['accounts', 'projects', 'expenses', 'quotes']) {
      final rows = await _local.getUnsynced(table);
      for (final row in rows) {
        await _remote.upsertRecord(table, row['id'] as String, row);
        await _local.markSynced(table, row['id'] as String);
        pushed++;
      }
    }
    return 'Supabase (om_records) senkronize edildi: $pushed kayıt gönderildi.';
  }
}
