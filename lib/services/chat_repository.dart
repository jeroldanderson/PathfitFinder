import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../dataconnect_generated/generated.dart';
import '../models/chat_message.dart';
import '../models/listing.dart';
import 'hidden_conversation_store.dart';
import 'notification_service.dart';

class ChatRepository {
  ChatRepository({
    ExampleConnector? connector,
    fb_auth.FirebaseAuth? auth,
    NotificationService? notifications,
    HiddenConversationStore? hiddenConversationStore,
    this.lookupListing,
  }) : _connector = connector ?? ExampleConnector.instance,
       _auth = auth ?? fb_auth.FirebaseAuth.instance,
       _notifications = notifications ?? NotificationService(),
       _hiddenConversationStore =
           hiddenConversationStore ?? HiddenConversationStore();

  final ExampleConnector _connector;
  final fb_auth.FirebaseAuth _auth;
  final NotificationService _notifications;
  final HiddenConversationStore _hiddenConversationStore;
  final Listing? Function(String id)? lookupListing;

  final Map<String, List<ChatMessage>> _messagesByThread = {};
  final Map<String, String> _conversationIdByListing = {};
  final Map<String, String> _otherPartyNameByThread = {};
  final Map<String, String?> _otherPartyAvatarByThread = {};
  final Map<String, String> _otherPartyIdByThread = {};
  final Map<String, String> _listingTitleByThread = {};
  final Map<String, DateTime?> _deletedAtByConversationId = {};
  final List<ConversationSummary> conversations = [];

  String? _cachedUserId;
  String? _cachedEmail;

  Future<String?> _getCurrentUserId() async {
    final email = _auth.currentUser?.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) return null;
    if (_cachedUserId != null && _cachedEmail == email) return _cachedUserId;
    final res = await _connector.getUserByEmail(email: email).execute();
    if (res.data.users.isEmpty) return null;
    _cachedEmail = email;
    _cachedUserId = res.data.users.first.id;
    return _cachedUserId;
  }

  List<ChatMessage> messages(String threadId) =>
      List.unmodifiable(_messagesByThread[threadId] ?? const []);

  String otherPartyName(String threadId, {String? fallbackName}) =>
      _otherPartyNameByThread[threadId] ?? fallbackName ?? 'Thomasian Seller';

  String? otherPartyAvatar(String threadId) =>
      _otherPartyAvatarByThread[threadId];

  String? conversationIdForThread(String listingId, {String? conversationId}) =>
      conversationId ?? _conversationIdByListing[listingId];

  Listing? listingForThread(String listingId, {String? conversationId}) {
    for (final conversation in conversations) {
      if (conversation.id == conversationId ||
          conversation.listing.id == listingId) {
        return conversation.listing;
      }
    }
    return null;
  }

  /// Loads all conversations for the signed-in user sorted by lastMessageAt.
  Future<List<ConversationSummary>> fetchConversations() async {
    final userId = await _getCurrentUserId();
    if (userId == null) return const [];

    final res = await _connector.getUserConversations(userId: userId).execute();
    final deletedAtByConversationId = await _hiddenConversationStore
        .loadDeletedAtByConversationId();
    _deletedAtByConversationId
      ..clear()
      ..addAll(deletedAtByConversationId);

    conversations.clear();
    _conversationIdByListing.clear();
    for (final row in res.data.conversations) {
      final isBuyer = row.buyer.id == userId;
      final otherId = isBuyer ? row.seller.id : row.buyer.id;
      final otherName = isBuyer ? row.seller.fullName : row.buyer.fullName;
      final otherVerified = isBuyer
          ? row.seller.verificationStatus.stringValue == 'VERIFIED'
          : true;

      final cachedListing = lookupListing?.call(row.listing.id);
      final sellerAvatar =
          row.seller.avatarUrl ?? cachedListing?.sellerAvatarUrl;
      final peerAvatar = isBuyer ? sellerAvatar : row.buyer.avatarUrl;

      final listing = Listing(
        id: row.listing.id,
        title: row.listing.title,
        price: row.listing.price.round(),
        sport: 'PATHFIT',
        size: _formatSize(row.listing.size.stringValue),
        wornBy: 'Any',
        condition: _formatCondition(row.listing.condition.stringValue),
        images: cachedListing != null && cachedListing.images.isNotEmpty
            ? cachedListing.images
            : const ['assets/figma/8b601.png'],
        sellerName: row.seller.fullName,
        sellerAvatarUrl: sellerAvatar,
        sellerVerified: row.seller.verificationStatus.stringValue == 'VERIFIED',
        owned: !isBuyer,
        sold: row.listing.status.stringValue == 'SOLD',
        reserved: row.listing.status.stringValue == 'RESERVED',
        deleted: row.listing.deletedAt != null,
      );

      final lastMsg = row.messages.isNotEmpty ? row.messages.first : null;
      final deletedAt = deletedAtByConversationId[row.id];
      _otherPartyIdByThread[row.id] = otherId;
      _otherPartyNameByThread[row.id] = otherName;
      _otherPartyAvatarByThread[row.id] = peerAvatar;
      _listingTitleByThread[row.id] = listing.title;
      if (isBuyer) {
        _conversationIdByListing.putIfAbsent(listing.id, () => row.id);
        _otherPartyIdByThread.putIfAbsent(listing.id, () => otherId);
        _otherPartyNameByThread.putIfAbsent(listing.id, () => otherName);
        _otherPartyAvatarByThread.putIfAbsent(listing.id, () => peerAvatar);
        _listingTitleByThread.putIfAbsent(listing.id, () => listing.title);
      }

      if (deletedAtByConversationId.containsKey(row.id) &&
          (deletedAt == null ||
              lastMsg == null ||
              !lastMsg.sentAt.toDateTime().isAfter(deletedAt))) {
        continue;
      }

      final hasUnread =
          lastMsg != null && !lastMsg.isRead && lastMsg.sender.id != userId;
      final previewText = lastMsg == null
          ? 'No messages yet'
          : (lastMsg.content.startsWith('[IMAGE]')
                ? 'Sent a photo'
                : lastMsg.content);
      conversations.add(
        ConversationSummary(
          id: row.id,
          listing: listing,
          otherPartyName: otherName,
          otherPartyVerified: otherVerified,
          lastMessage: previewText,
          lastMessageAt: row.lastMessageAt.toDateTime(),
          lastMessageSentAt:
              lastMsg?.sentAt.toDateTime() ?? row.lastMessageAt.toDateTime(),
          hasUnread: hasUnread,
        ),
      );
    }
    return List.unmodifiable(conversations);
  }

  Future<void> deleteConversation(String conversationId) async {
    await deleteConversations([conversationId]);
  }

  Future<void> deleteConversations(Iterable<String> conversationIds) async {
    final ids = conversationIds.toSet();
    final deletedAtByConversationId = <String, DateTime>{};
    final listingIdByConversationId = <String, String>{};
    for (final id in ids) {
      ConversationSummary? summary;
      for (final conversation in conversations) {
        if (conversation.id == id) {
          summary = conversation;
          break;
        }
      }
      deletedAtByConversationId[id] =
          summary?.lastMessageSentAt ?? DateTime.now().toUtc();
      if (summary != null) {
        listingIdByConversationId[id] = summary.listing.id;
      }
    }
    await _hiddenConversationStore.deleteConversations(
      deletedAtByConversationId,
    );
    _deletedAtByConversationId.addAll(deletedAtByConversationId);
    for (final id in ids) {
      _messagesByThread.remove(id);
      final listingId = listingIdByConversationId[id];
      if (listingId != null) _messagesByThread.remove(listingId);
    }
    conversations.removeWhere((conversation) => ids.contains(conversation.id));
  }

  /// Fetches messages for [listingId] and marks unread incoming messages as read.
  Future<void> loadThread(String listingId, {String? conversationId}) async {
    final userId = await _getCurrentUserId();
    if (userId == null) return;

    var resolvedConversationId = conversationId;
    if (resolvedConversationId == null) {
      await fetchConversations();
      resolvedConversationId = _conversationIdByListing[listingId];
    }
    if (resolvedConversationId == null) return;

    final res = await _connector
        .getConversationMessages(conversationId: resolvedConversationId)
        .execute();

    final loaded = <ChatMessage>[];
    final deletedAt = _deletedAtByConversationId[resolvedConversationId];
    final legacyDeleted =
        _deletedAtByConversationId.containsKey(resolvedConversationId) &&
        deletedAt == null;
    for (final m in res.data.messages) {
      final sentAt = m.sentAt.toDateTime();
      if (legacyDeleted || (deletedAt != null && !sentAt.isAfter(deletedAt))) {
        continue;
      }
      final isMine = m.sender.id == userId;
      final isImage = m.content.startsWith('[IMAGE]');
      loaded.add(
        ChatMessage(
          isImage ? '' : m.content,
          id: m.id,
          mine: isMine,
          imagePath: isImage ? m.content.substring(7) : null,
          sentAt: sentAt,
          isRead: m.isRead,
        ),
      );

      if (!isMine && !m.isRead) {
        await _connector.markMessageRead(id: m.id).execute();
      }
    }
    _messagesByThread[conversationId ?? listingId] = loaded;
  }

  /// Sends a text message (or uploaded image URL), creating the Conversation if needed.
  Future<void> sendMessage({
    required String listingId,
    required String content,
    String? conversationId,
  }) async {
    final userId = await _getCurrentUserId();
    if (userId == null) {
      throw StateError('Sign in to send messages.');
    }

    var resolvedConversationId = conversationId;
    if (resolvedConversationId == null) {
      await fetchConversations();
      resolvedConversationId = _conversationIdByListing[listingId];
    }

    if (resolvedConversationId == null) {
      final listingRes = await _connector
          .getListingById(id: listingId)
          .execute();
      final target = listingRes.data.listing;
      if (target == null) {
        throw StateError('Listing not found.');
      }
      if (target.status.stringValue == 'RESERVED') {
        throw StateError(
          'This listing is reserved. New conversations are not available.',
        );
      }
      final sellerId = target.seller.id;
      if (userId == sellerId) {
        throw StateError('You cannot message yourself on your own listing.');
      }
      final created = await _connector
          .createConversation(
            listingId: listingId,
            buyerId: userId,
            sellerId: sellerId,
          )
          .execute();
      resolvedConversationId = created.data.conversation_insert.id;
      final sellerAvatar = lookupListing?.call(listingId)?.sellerAvatarUrl;
      _conversationIdByListing[listingId] = resolvedConversationId;
      _otherPartyIdByThread[resolvedConversationId] = sellerId;
      _otherPartyNameByThread[resolvedConversationId] = target.seller.fullName;
      _otherPartyAvatarByThread[resolvedConversationId] = sellerAvatar;
      _listingTitleByThread[resolvedConversationId] = target.title;
      _otherPartyIdByThread[listingId] = sellerId;
      _otherPartyNameByThread[listingId] = target.seller.fullName;
      _otherPartyAvatarByThread[listingId] = sellerAvatar;
      _listingTitleByThread[listingId] = target.title;
    }

    await _connector
        .sendMessage(
          conversationId: resolvedConversationId,
          senderId: userId,
          content: content,
        )
        .execute();

    await _connector
        .updateConversationTimestamp(id: resolvedConversationId)
        .execute();

    // Trigger in-app NEW_MESSAGE notification for the recipient
    final threadId = conversationId ?? listingId;
    final recipientId =
        _otherPartyIdByThread[threadId] ?? _otherPartyIdByThread[listingId];
    if (recipientId != null && recipientId != userId) {
      final senderName =
          _auth.currentUser?.displayName?.trim().isNotEmpty == true
          ? _auth.currentUser!.displayName!.trim()
          : 'A fellow Thomasian';
      final titleText =
          _listingTitleByThread[threadId] ??
          _listingTitleByThread[listingId] ??
          'PATHFIT uniform';
      final preview = content.startsWith('[IMAGE]') ? 'Sent a photo' : content;
      try {
        await _notifications.createNotification(
          recipientUserId: recipientId,
          type: NotificationType.NEW_MESSAGE,
          title: 'New message from $senderName',
          body: '$titleText: $preview',
          referenceId: listingId,
        );
      } catch (_) {
        // Non-blocking notification failure
      }
    }

    await loadThread(listingId, conversationId: conversationId);
  }

  Future<String> uploadChatImage(String localPath) async {
    final file = File(localPath);
    final compressedBytes = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      quality: 48,
      minWidth: 540,
      minHeight: 540,
    );
    final bytes = compressedBytes ?? await file.readAsBytes();
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }
}

String _formatSize(String raw) => switch (raw) {
  'SIZE_2XL' => '2XL',
  'SIZE_3XL' => '3XL',
  _ => raw,
};

String _formatCondition(String raw) => switch (raw) {
  'BRAND_NEW' => 'Brand new',
  'LIKE_NEW' => 'Like new',
  'GENTLY_USED' => 'Good',
  'USED_WITH_FLAWS' => 'Well-used',
  _ => raw,
};
