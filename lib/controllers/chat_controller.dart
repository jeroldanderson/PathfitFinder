import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/listing.dart';
import '../services/chat_repository.dart';
import '../services/media_service.dart';

class ChatController extends ChangeNotifier {
  ChatController({ChatRepository? repository, MediaService? media})
    : _repository = repository ?? ChatRepository(),
      _media = media ?? MediaService();

  final ChatRepository _repository;
  final MediaService _media;
  Timer? _pollTimer;
  bool _disposed = false;
  bool picking = false;
  bool loading = false;
  String? inboxError;

  List<ConversationSummary> get conversations =>
      List.unmodifiable(_repository.conversations);

  List<ChatMessage> messages(String threadId) => _repository.messages(threadId);

  String otherPartyName(String threadId, {String? fallbackName}) =>
      _repository.otherPartyName(threadId, fallbackName: fallbackName);

  String? otherPartyAvatar(String threadId) =>
      _repository.otherPartyAvatar(threadId);

  String? conversationIdForThread(String listingId, {String? conversationId}) =>
      _repository.conversationIdForThread(
        listingId,
        conversationId: conversationId,
      );

  Listing? listingForThread(String listingId, {String? conversationId}) =>
      _repository.listingForThread(listingId, conversationId: conversationId);

  Future<void> loadInbox() async {
    loading = true;
    inboxError = null;
    notifyListeners();
    try {
      await _repository.fetchConversations();
    } on FirebaseException {
      inboxError = 'Could not load conversations. Check your connection.';
    } on FormatException {
      inboxError = 'Could not read hidden conversation settings.';
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    await _repository.deleteConversation(conversationId);
    if (!_disposed) notifyListeners();
  }

  Future<void> deleteConversations(Iterable<String> conversationIds) async {
    await _repository.deleteConversations(conversationIds);
    if (!_disposed) notifyListeners();
  }

  Future<void> openThread(String listingId, {String? conversationId}) async {
    if (conversationId != null) {
      await _repository.fetchConversations();
    }
    await _repository.loadThread(listingId, conversationId: conversationId);
    if (!_disposed) notifyListeners();

    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (_disposed) return;
      try {
        if (conversationId != null) {
          await _repository.fetchConversations();
        }
        await _repository.loadThread(listingId, conversationId: conversationId);
        if (!_disposed) notifyListeners();
      } catch (_) {}
    });
  }

  void closeThread() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> send(
    String listingId,
    String text, {
    String? conversationId,
  }) async {
    if (text.trim().isEmpty) return;
    await _repository.sendMessage(
      listingId: listingId,
      content: text.trim(),
      conversationId: conversationId,
    );
    if (!_disposed) notifyListeners();
  }

  Future<String?> attach(String listingId, {String? conversationId}) async {
    if (picking) return null;
    picking = true;
    notifyListeners();
    try {
      final image = await _media.pick();
      if (!_disposed && image != null) {
        final url = await _repository.uploadChatImage(image.path);
        await _repository.sendMessage(
          listingId: listingId,
          content: '[IMAGE]$url',
          conversationId: conversationId,
        );
      }
      return null;
    } catch (_) {
      return 'Unable to send photo. Check permissions and try again.';
    } finally {
      picking = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    super.dispose();
  }
}
