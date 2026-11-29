import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class HiddenConversationStore {
  HiddenConversationStore({FirebaseAuth? auth, FirebaseDatabase? database})
    : _auth = auth ?? FirebaseAuth.instance,
      _database = database ?? FirebaseDatabase.instance;

  final FirebaseAuth _auth;
  final FirebaseDatabase _database;

  Future<Set<String>> loadHiddenConversationIds() async {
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

    return value.keys
        .map((key) => _decodeConversationId(key.toString()))
        .toSet();
  }

  Future<void> hideConversation(String conversationId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Sign in to hide a conversation.');
    }
    if (conversationId.isEmpty) {
      throw ArgumentError.value(conversationId, 'conversationId');
    }

    final key = _encodeConversationId(conversationId);
    await _database.ref('hiddenConversations/${user.uid}/$key').set(true);
  }

  String _encodeConversationId(String id) =>
      base64Url.encode(utf8.encode(id)).replaceAll('=', '');

  String _decodeConversationId(String key) =>
      utf8.decode(base64Url.decode(base64Url.normalize(key)));
}
