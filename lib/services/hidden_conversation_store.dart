import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class HiddenConversationStore {
  HiddenConversationStore({FirebaseAuth? auth, FirebaseDatabase? database})
    : _auth = auth ?? FirebaseAuth.instance,
      _database = database ?? FirebaseDatabase.instance;

  final FirebaseAuth _auth;
  final FirebaseDatabase _database;

  Future<Map<String, DateTime?>> loadDeletedAtByConversationId() async {
    final user = _auth.currentUser;
    if (user == null) return {};

    final snapshot = await _database
        .ref('hiddenConversations/${user.uid}')
        .get();
    final value = snapshot.value;
    if (value == null) return {};
    if (value is! Map) {
      throw const FormatException('Hidden conversation data must be a map.');
    }

    final deletedAtByConversationId = <String, DateTime?>{};
    for (final entry in value.entries) {
      final conversationId = _decodeConversationId(entry.key.toString());
      final storedValue = entry.value;
      if (storedValue == true) {
        deletedAtByConversationId[conversationId] = null;
      } else if (storedValue is String) {
        deletedAtByConversationId[conversationId] = DateTime.parse(
          storedValue,
        ).toUtc();
      } else {
        throw const FormatException(
          'Deleted conversation data must be a timestamp.',
        );
      }
    }
    return deletedAtByConversationId;
  }

  Future<void> deleteConversations(
    Map<String, DateTime> deletedAtByConversationId,
  ) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in to delete a conversation.');
    }
    final ids = deletedAtByConversationId.keys.toSet();
    if (ids.any((id) => id.isEmpty)) {
      throw ArgumentError.value(
        deletedAtByConversationId,
        'deletedAtByConversationId',
      );
    }
    if (ids.isEmpty) return;

    final updates = <String, Object?>{
      for (final entry in deletedAtByConversationId.entries)
        _encodeConversationId(entry.key): entry.value.toUtc().toIso8601String(),
    };
    await _database.ref('hiddenConversations/${user.uid}').update(updates);
  }

  String _encodeConversationId(String id) =>
      base64Url.encode(utf8.encode(id)).replaceAll('=', '');

  String _decodeConversationId(String key) =>
      utf8.decode(base64Url.decode(base64Url.normalize(key)));
}
