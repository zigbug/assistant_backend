import 'package:drift/drift.dart';

import '../database.dart';

part 'voice_inbox_dao.g.dart';

/// DAO для истории voice-inbox сообщений.
@DriftAccessor(tables: [VoiceInboxMessages])
class VoiceInboxDao extends DatabaseAccessor<AppDatabase>
    with _$VoiceInboxDaoMixin {
  VoiceInboxDao(super.db);

  /// Добавить сообщение в историю сессии.
  Future<int> addMessage({
    required String session,
    required String role,
    required String text,
    String? source,
    DateTime? createdAt,
  }) async {
    return into(voiceInboxMessages).insert(
      VoiceInboxMessagesCompanion.insert(
        session: session,
        role: role,
        content: text,
        source: Value(source),
        createdAt:
            createdAt != null ? Value(createdAt) : const Value.absent(),
      ),
    );
  }

  /// Получить сообщения сессии с пагинацией по курсору `beforeId`.
  ///
  /// Возвращает сообщения в хронологическом порядке (старые -> новые).
  /// [limit] ограничивает количество (берутся самые свежие до курсора).
  Future<List<VoiceInboxMessage>> getMessages({
    required String session,
    int limit = 20,
    int? beforeId,
  }) async {
    final q = select(voiceInboxMessages)
      ..where((t) => t.session.equals(session));
    if (beforeId != null) {
      q.where((t) => t.id.isSmallerThanValue(beforeId));
    }
    q.orderBy([(t) => OrderingTerm.desc(t.id)]);
    q.limit(limit);
    final rows = await q.get();
    return rows.reversed.toList();
  }

  /// Есть ли более старые сообщения до [oldestId] в сессии.
  Future<bool> hasMore({required String session, required int oldestId}) async {
    final q = select(voiceInboxMessages)
      ..where(
          (t) => t.session.equals(session) & t.id.isSmallerThanValue(oldestId))
      ..limit(1);
    final row = await q.get();
    return row.isNotEmpty;
  }

  /// Последнее сообщение ассистента (для удобного поля last_assistant).
  Future<VoiceInboxMessage?> getLastAssistant({required String session}) async {
    final q = select(voiceInboxMessages)
      ..where((t) => t.session.equals(session) & t.role.equals('assistant'))
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(1);
    return q.getSingleOrNull();
  }
}
