import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';

/// Optional Supabase cloud sync aligned with Tepe Pancur's `om_records` table.
class SupabaseService {
  SupabaseClient? get _client =>
      AppConfig.isCloudConfigured ? Supabase.instance.client : null;

  bool get isAvailable => _client != null;

  Future<void> upsertRecord(String collection, String id, Map<String, dynamic> payload) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from(AppConfig.cloudTable).upsert({
        'id': '${collection}_$id',
        'collection': collection,
        'payload': payload,
        'updated_at': DateTime.now().toIso8601String(),
      }).timeout(const Duration(seconds: 8));
    } catch (e) {
      throw CloudSyncException('Supabase sync error ($collection)', e.toString());
    }
  }
}
