import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../models/listing.dart';
import '../services/chat_repository.dart';
import '../services/media_service.dart';

class ChatController extends ChangeNotifier {
  ChatController({
    ChatRepository? repository,
    MediaService? media,
    @visibleForTesting DateTime Function()? now,
  }) : _repository = repository ?? ChatRepository(),
       _media = media ?? MediaService(),
       _now = now ?? DateTime.now;

  final ChatRepository _repository;
  final MediaService _media;
  final DateTime Function() _now;

  /// Adaptive chat polling: fast while a conversation is active, slower when
  /// it goes quiet, and paused while the app is in the background.
  static const activePollInterval = Duration(seconds: 4);
  static const quietPollInterval = Duration(seconds: 10);
  static const idlePollInterval = Duration(seconds: 30);
  static const _activeWindow = Duration(seconds: 30);
  static const _quietWindow = Duration(minutes: 2);

  Timer? _pollTimer;
  int _pollGeneration = 0;
  String? _openListingId;
  String? _openConversationId;
  late DateTime _lastActivity = _now();
  bool _paused = false;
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
    _stopPolling();
    final generation = _pollGeneration;
    _openListingId = listingId;
    _openConversationId = conversationId;
    _paused = false;
    _markActive();

    try {
      if (conversationId != null) {
        await _repository.fetchConversations();
      }
      await _repository.loadThread(listingId, conversationId: conversationId);
    } finally {
      // Even if the first load fails, polling retries (a poll with no cursor
      // fetches the whole thread).
      if (!_disposed && generation == _pollGeneration) {
        notifyListeners();
        _scheduleNextPoll(generation);
      }
    }
  }

  void closeThread() {
    _stopPolling();
    _openListingId = null;
    _openConversationId = null;
  }

  /// Call when the app goes to the background; no requests are made until
  /// [resumeThread].
  void pauseThread() {
    _paused = true;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Call when the app returns to the foreground; checks right away.
  void resumeThread() {
    if (!_paused) return;
    _paused = false;
    if (_openListingId == null || _disposed) return;
    _markActive();
    unawaited(_poll(_pollGeneration));
  }

  @visibleForTesting
  Duration get pollInterval {
    final quietFor = _now().difference(_lastActivity);
    if (quietFor < _activeWindow) return activePollInterval;
    if (quietFor < _quietWindow) return quietPollInterval;
    return idlePollInterval;
  }

  void _markActive() => _lastActivity = _now();

  void _stopPolling() {
    _pollGeneration++;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _scheduleNextPoll(int generation) {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (_disposed ||
        _paused ||
        generation != _pollGeneration ||
        _openListingId == null) {
      return;
    }
    // One-shot timer: the next poll is scheduled only after this one finishes,
    // so slow networks never stack up overlapping requests.
    _pollTimer = Timer(pollInterval, () => unawaited(_poll(generation)));
  }

  Future<void> _poll(int generation) async {
    final listingId = _openListingId;
    if (_disposed || _paused || generation != _pollGeneration) return;
    if (listingId == null) return;
    try {
      final changed = await _repository.pollThread(
        listingId,
        conversationId: _openConversationId,
      );
      if (changed && !_disposed && generation == _pollGeneration) {
        _markActive();
        notifyListeners();
      }
    } catch (_) {}
    _scheduleNextPoll(generation);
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
    if (_disposed) return;
    notifyListeners();
    _restartPollingAfterActivity(listingId);
  }

  // Sending counts as activity: go back to fast polling for the open thread.
  void _restartPollingAfterActivity(String listingId) {
    if (_openListingId != listingId) return;
    _markActive();
    _scheduleNextPoll(_pollGeneration);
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
        if (!_disposed) _restartPollingAfterActivity(listingId);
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
