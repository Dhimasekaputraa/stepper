import 'package:sqflite/sqflite.dart';

import '../constants.dart';
import '../models/chat_message.dart';

class ChatRepository {
  ChatRepository(this._db);

  final Database _db;

  Future<int> getOrCreateChatSession() async {
    final rows = await _db.query(
      'chat_sessions',
      columns: ['id'],
      where: 'profile_id = ? AND session_type = ?',
      whereArgs: [kProfileId, 'chat'],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isNotEmpty) return (rows.first['id'] as num).toInt();

    final now = DateTime.now().millisecondsSinceEpoch;
    return _db.insert('chat_sessions', {
      'profile_id': kProfileId,
      'title': 'Percakapan dengan Stevi',
      'session_type': 'chat',
      'week_start_date': null,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<List<ChatMessage>> messages(int sessionId) async {
    final rows = await _db.query(
      'chat_messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'id ASC',
    );
    return rows.map(ChatMessage.fromMap).toList();
  }

  Future<ChatMessage> add({
    required int sessionId,
    required String role,
    required String content,
    String status = ChatMessage.statusSent,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.insert('chat_messages', {
      'session_id': sessionId,
      'role': role,
      'content': content,
      'status': status,
      'created_at': now,
    });
    await _db.update(
      'chat_sessions',
      {'updated_at': now},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
    return ChatMessage(
      id: id,
      sessionId: sessionId,
      role: role,
      content: content,
      status: status,
      createdAt: now,
    );
  }

  Future<void> setStatus(int messageId, String status) async {
    await _db.update(
      'chat_messages',
      {'status': status},
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  Future<void> clearHistory(int sessionId) {
    return _db.transaction((txn) async {
      await txn.delete(
        'chat_messages',
        where: 'session_id = ?',
        whereArgs: [sessionId],
      );
      await txn.update(
        'chat_sessions',
        {'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [sessionId],
      );
    });
  }

  Future<void> deleteMessage(int messageId) async {
    await _db.delete(
      'chat_messages',
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }
}