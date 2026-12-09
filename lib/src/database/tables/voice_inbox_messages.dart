import 'package:drift/drift.dart';

/// Сообщения voice-inbox (история диалога по session).
/// Хранит user/assistant/system сообщения для polling-клиентов.
@DataClassName('VoiceInboxMessage')
class VoiceInboxMessages extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Идентификатор сессии (например, "voice-inbox").
  TextColumn get session => text().withLength(min: 1, max: 200)();

  /// Роль отправителя: user | assistant | system.
  TextColumn get role => text().withLength(min: 1, max: 32)();

  /// Текст сообщения.
  TextColumn get content => text().named('text')();

  /// Время создания (UTC).
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Опциональный источник (например, assistant-plan-app).
  TextColumn get source => text().nullable()();
}
