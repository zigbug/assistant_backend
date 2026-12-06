import 'package:drift/drift.dart';

import 'database.dart';

/// Хранилище FCM-токенов устройств (raw SQL, без codegen).
class DeviceTokensStore {
  DeviceTokensStore(this._db);

  final AppDatabase _db;

  Future<void> ensureTable() async {
    await _db.customStatement('''
CREATE TABLE IF NOT EXISTS device_tokens (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  token TEXT NOT NULL UNIQUE,
  platform TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  last_seen_at INTEGER NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1
)
''');
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_device_tokens_active ON device_tokens(is_active)',
    );
  }

  Future<void> upsertToken({
    required String token,
    String? platform,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customStatement(
      '''
INSERT INTO device_tokens (token, platform, created_at, updated_at, last_seen_at, is_active)
VALUES (?, ?, ?, ?, ?, 1)
ON CONFLICT(token) DO UPDATE SET
  platform = COALESCE(excluded.platform, device_tokens.platform),
  updated_at = excluded.updated_at,
  last_seen_at = excluded.last_seen_at,
  is_active = 1
''',
      [token, platform, now, now, now],
    );
  }

  Future<void> deactivateToken(String token) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customStatement(
      'UPDATE device_tokens SET is_active = 0, updated_at = ? WHERE token = ?',
      [now, token],
    );
  }

  Future<List<Map<String, Object?>>> listActiveTokens() async {
    final rows = await _db.customSelect(
      'SELECT token, platform, updated_at, last_seen_at FROM device_tokens WHERE is_active = 1 ORDER BY updated_at DESC',
    ).get();
    return rows.map((r) => r.data).toList();
  }
}
