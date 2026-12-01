import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../dataconnect_generated/generated.dart';
import '../models/listing.dart';
import 'notification_service.dart';

class MarketplaceRepository {
  MarketplaceRepository({
    ExampleConnector? connector,
    fb_auth.FirebaseAuth? auth,
    NotificationService? notifications,
  }) : _connector = connector ?? ExampleConnector.instance,
       _auth = auth ?? fb_auth.FirebaseAuth.instance,
       _notifications = notifications ?? NotificationService();

  final ExampleConnector _connector;
  final fb_auth.FirebaseAuth _auth;
  final NotificationService _notifications;

  String? _cachedUserEmail;
  final Map<String, ({Map<String, String> idsByUrl, int maxOrder})>
  _galleryById = {};
  Future<String?>? _userIdRequest;

  Future<String?> _currentUserId() async {
    final email = _auth.currentUser?.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) return null;
    if (_cachedUserEmail != email || _userIdRequest == null) {
      _cachedUserEmail = email;
      _userIdRequest = _connector.getMarketplaceUserId().execute().then(
        (result) => result.data.users.firstOrNull?.id,
      );
    }
    final request = _userIdRequest;
    try {
      final id = await request;
      if (id == null && identical(_userIdRequest, request)) {
        _userIdRequest = null;
      }
      return id;
    } catch (_) {
      if (identical(_userIdRequest, request)) _userIdRequest = null;
      rethrow;
    }
  }

  Future<String> _requireCurrentUserId() async {
    final id = await _currentUserId();
    if (id != null) return id;
    throw StateError(
      _auth.currentUser == null
          ? 'You must be logged in to manage listings.'
          : 'User profile not found in database.',
    );
  }

  Future<List<Listing>> fetchBrowse({
    required int limit,
    required int offset,
    required ListingFilter filter,
    required String search,
  }) async {
    final userId = await _currentUserId();
    final term = String.fromCharCodes(search.runes.take(150));
    final escapedLike = term
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final lowercaseTerm = term.toLowerCase();

    // Older rows may lack the exact sport prefix used by newer listings.
    final request = _connector.getBrowseListings(
      limit: limit,
      offset: offset,
      sportPrefix: filter.sport == 'All sports' ? '' : '[${filter.sport}]',
      legacySports: UniformType.values
          .where(
            (type) =>
                filter.sport == 'All sports' ||
                _sportFromEnum(Known(type)) == filter.sport,
          )
          .toList(),
      titleSearch: '%$escapedLike%',
      sportSearch: r'^\[[^]]*' + RegExp.escape(term) + r'[^]]*\]',
      legacySearchSports: UniformType.values
          .where(
            (type) =>
                _sportFromEnum(Known(type))
                    .toLowerCase()
                    .contains(lowercaseTerm),
          )
          .toList(),
    );
    switch (filter.sort) {
      case 'Low to high':
        request.priceOrder(OrderDirection.ASC);
      case 'High to low':
        request.priceOrder(OrderDirection.DESC);
    }
    if (filter.sizes.isNotEmpty) {
      request.sizes(filter.sizes.map(_sizeToEnum).toList());
    }
    if (filter.wornBy != 'Any') request.gender(_genderToEnum(filter.wornBy));
    if (filter.number != 'Any') {
      request.numbered(filter.number == 'With number');
    }
    if (filter.condition != 'Any') {
      request.condition(_conditionToEnum(filter.condition));
    }
    switch (filter.included) {
      case 'Any':
        break;
      case 'Separates':
        request.setTypes([UniformSetType.TOP_ONLY, UniformSetType.BOTTOM_ONLY]);
      default:
        request.setTypes([_setTypeToEnum(filter.included)]);
    }
    final result = await request.execute();
    return result.data.listings
        .map(
          (row) => _readListing(
            row.toJson(),
            row.cover.map((i) => i.imageUrl),
            owned: userId != null && row.seller.id == userId,
          ),
        )
        .toList();
  }

  Future<List<Listing>> fetchOwned() async {
    if (_auth.currentUser == null) return const [];
    final listings = <Listing>[];
    const limit = 50;
    for (var offset = 0; ; offset += limit) {
      final result = await _connector.getOwnListings(offset: offset).execute();
      final rows = result.data.listings;
      listings.addAll(
        rows.map(
          (row) => _readListing(
            row.toJson(),
            row.profileCover.map((image) => image.imageUrl),
            owned: true,
          ),
        ),
      );
      if (rows.length < limit) return listings;
    }
  }

  Future<List<Listing>> fetchSaved(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final userId = await _currentUserId();
    final listings = <Listing>[];
    for (var offset = 0; offset < ids.length; offset += 50) {
      final result = await _connector
          .getSavedListingCards(ids: ids.skip(offset).take(50).toList())
          .execute();
      listings.addAll(
        result.data.listings.map(
          (row) => _readListing(
            row.toJson(),
            row.savedCover.map((image) => image.imageUrl),
            owned: userId != null && row.seller.id == userId,
          ),
        ),
      );
    }
    return listings;
  }

  Future<Listing?> fetchDetails(String id) async {
    final userId = await _currentUserId();
    final result = await _connector.getListingDetails(id: id).execute();
    final row = result.data.listings.firstOrNull;
    if (row == null) {
      _galleryById.remove(id);
      return null;
    }
    // Remember which stored photo row each image belongs to, so an edit can
    // delete exactly the photos the seller removed.
    _galleryById[id] = (
      idsByUrl: {for (final image in row.gallery) image.imageUrl: image.id},
      maxOrder: row.gallery.fold<int>(
        -1,
        (max, image) => image.displayOrder > max ? image.displayOrder : max,
      ),
    );
    return _readListing(
      row.toJson(),
      row.gallery.map((image) => image.imageUrl),
      owned: userId != null && row.seller.id == userId,
      avatarUrl: row.sellerDetails.avatarUrl,
    );
  }

  Listing _readListing(
    Map<String, dynamic> row,
    Iterable<String> images, {
    required bool owned,
    String? avatarUrl,
  }) {
    final seller = row['seller'] as Map<String, dynamic>;
    final (sport, description) = _decodeSportAndDescription(
      row['description'] as String?,
      uniformTypeDeserializer(row['uniformType']),
    );
    return Listing(
      id: row['id'] as String,
      title: row['title'] as String,
      price: (row['price'] as num).round(),
      sport: sport,
      size: _sizeFromEnum(uniformSizeTypeDeserializer(row['size'])),
      wornBy: _genderFromEnum(
        ownerGenderTypeDeserializer(row['previousOwnerGender']),
      ),
      condition: _conditionFromEnum(
        itemConditionTypeDeserializer(row['condition']),
      ),
      images: images.isEmpty
          ? const ['assets/figma/8b601.png']
          : images.toList(),
      number: row['hasAssignedNumber'] == true ? 'Numbered' : '',
      included: _setTypeFromEnum(uniformSetTypeDeserializer(row['setType'])),
      description: description,
      sellerName: seller['fullName'] as String,
      sellerCollege: (seller['collegeOrFaculty'] as String?) ?? '',
      sellerAvatarUrl: avatarUrl,
      sellerVerified: seller['verificationStatus'] == 'VERIFIED',
      owned: owned,
      sold: row['status'] == 'SOLD',
      reserved: row['status'] == 'RESERVED',
    );
  }

  /// Creates a new listing in Data Connect and uploads local photos to Storage.
  Future<Listing> createListing(Listing draft) async {
    final sellerId = await _requireCurrentUserId();

    final created = await _connector
        .createListing(
          sellerId: sellerId,
          title: draft.title,
          price: draft.price.toDouble(),
          uniformType: _sportToEnum(draft.sport),
          size: _sizeToEnum(draft.size),
          setType: _setTypeToEnum(draft.included),
          previousOwnerGender: _genderToEnum(draft.wornBy),
          hasAssignedNumber: draft.number.trim().isNotEmpty,
          condition: _conditionToEnum(draft.condition),
        )
        .description(_encodeDescription(draft.sport, draft.description))
        .execute();

    final listingId = created.data.listing_insert.id;
    final uploadedUrls = await _uploadAndAttachImages(
      listingId: listingId,
      paths: draft.images,
    );

    final email = _auth.currentUser!.email!.trim().toLowerCase();
    final userProfileRes = await _connector
        .getUserByEmail(email: email)
        .execute();
    final currentProfile = userProfileRes.data.users.isNotEmpty
        ? userProfileRes.data.users.first
        : null;

    final saved = Listing(
      id: listingId,
      title: draft.title,
      price: draft.price,
      sport: draft.sport,
      size: draft.size,
      wornBy: draft.wornBy,
      condition: draft.condition,
      images: uploadedUrls.isEmpty ? draft.images : uploadedUrls,
      number: draft.number,
      included: draft.included,
      description: draft.description,
      sellerName:
          currentProfile?.fullName ??
          (_auth.currentUser?.displayName ?? 'Thomasian Member'),
      sellerCollege: currentProfile?.collegeOrFaculty ?? '',
      sellerAvatarUrl: currentProfile?.avatarUrl,
      sellerVerified:
          currentProfile?.verificationStatus.stringValue == 'VERIFIED',
      owned: true,
      sold: false,
      reserved: false,
    );
    return saved;
  }

  /// Updates an existing listing, uploads any newly added photos, and logs edits in ListingHistory.
  Future<Listing> updateListing(Listing updated, {Listing? previous}) async {
    final userId = await _requireCurrentUserId();

    await _connector
        .updateListing(id: updated.id)
        .title(updated.title)
        .description(_encodeDescription(updated.sport, updated.description))
        .price(updated.price.toDouble())
        .uniformType(_sportToEnum(updated.sport))
        .size(_sizeToEnum(updated.size))
        .setType(_setTypeToEnum(updated.included))
        .previousOwnerGender(_genderToEnum(updated.wornBy))
        .hasAssignedNumber(updated.number.trim().isNotEmpty)
        .condition(_conditionToEnum(updated.condition))
        .status(
          updated.sold
              ? ListingStatus.SOLD
              : updated.reserved
              ? ListingStatus.RESERVED
              : ListingStatus.AVAILABLE,
        )
        .execute();

    final finalImages =
        previous != null && listEquals(previous.images, updated.images)
        ? List<String>.of(updated.images)
        : await _syncListingImages(updated.id, updated.images);

    if (previous != null) {
      await _recordHistoryDiff(
        listingId: updated.id,
        userId: userId,
        previous: previous,
        updated: updated,
      );

      // Notify interested buyers if the seller lowered the price
      if (updated.price < previous.price) {
        await _notifyInterestedBuyers(
          sellerId: userId,
          listingId: updated.id,
          type: NotificationType.PRICE_DROP,
          title: 'Price drop on ${updated.title}',
          body: 'Now ₱${updated.price} (down from ₱${previous.price}).',
        );
      }
    }

    return updated.copyWith(images: finalImages);
  }

  Future<void> markAsSold(String listingId, {Listing? previous}) async {
    final userId = await _requireCurrentUserId();
    final oldStatus = previous?.reserved == true ? 'RESERVED' : 'AVAILABLE';
    await _connector
        .updateListing(id: listingId)
        .status(ListingStatus.SOLD)
        .execute();

    await _connector
        .createListingHistory(
          listingId: listingId,
          changedById: userId,
          fieldName: 'status',
        )
        .oldValue(oldStatus)
        .newValue('SOLD')
        .execute();

    if (previous != null) {
      await _notifyInterestedBuyers(
        sellerId: userId,
        listingId: listingId,
        type: NotificationType.LISTING_SOLD,
        title: '${previous.title} was marked as sold',
        body: 'This uniform has found a new home.',
      );
    }
  }

  Future<void> markReserved(String listingId) async {
    final userId = await _requireCurrentUserId();
    await _connector
        .updateListing(id: listingId)
        .status(ListingStatus.RESERVED)
        .execute();

    await _connector
        .createListingHistory(
          listingId: listingId,
          changedById: userId,
          fieldName: 'status',
        )
        .oldValue('AVAILABLE')
        .newValue('RESERVED')
        .execute();
  }

  Future<void> markAvailable(String listingId) async {
    final userId = await _requireCurrentUserId();
    await _connector
        .updateListing(id: listingId)
        .status(ListingStatus.AVAILABLE)
        .execute();

    await _connector
        .createListingHistory(
          listingId: listingId,
          changedById: userId,
          fieldName: 'status',
        )
        .oldValue('RESERVED')
        .newValue('AVAILABLE')
        .execute();
  }

  Future<void> softDelete(String listingId) async {
    await _connector.softDeleteListing(id: listingId).execute();
  }

  Future<void> _notifyInterestedBuyers({
    required String sellerId,
    required String listingId,
    required NotificationType type,
    required String title,
    required String body,
  }) async {
    try {
      final convRes = await _connector
          .getUserConversations(userId: sellerId)
          .execute();
      final buyerIds = convRes.data.conversations
          .where((c) => c.listing.id == listingId && c.buyer.id != sellerId)
          .map((c) => c.buyer.id)
          .toSet();
      for (final buyerId in buyerIds) {
        await _notifications.createNotification(
          recipientUserId: buyerId,
          type: type,
          title: title,
          body: body,
          referenceId: listingId,
        );
      }
    } catch (_) {
      // Non-blocking notification failure
    }
  }

  Future<List<String>> _uploadAndAttachImages({
    required String listingId,
    required List<String> paths,
  }) async {
    final urls = <String>[];
    for (var i = 0; i < paths.length; i++) {
      final path = paths[i];
      if (path.startsWith('assets/')) {
        urls.add(path);
        continue;
      }
      final url = await _compressAndUploadImage(
        listingId: listingId,
        localPath: path,
        index: i,
      );
      urls.add(url);
      await _connector
          .createListingImage(
            listingId: listingId,
            imageUrl: url,
            isPrimary: i == 0,
            displayOrder: i,
          )
          .execute();
    }
    return urls;
  }

  /// Makes the stored photos match the edited list: uploads new photos after
  /// the kept ones, then deletes the photos the seller removed. The first
  /// remaining photo becomes the cover. Returns the final ordered photo list.
  Future<List<String>> _syncListingImages(
    String listingId,
    List<String> images,
  ) async {
    if (!_galleryById.containsKey(listingId)) await fetchDetails(listingId);
    final gallery = _galleryById[listingId];
    final idsByUrl = {...?gallery?.idsByUrl};
    var nextOrder = (gallery?.maxOrder ?? -1) + 1;

    final keptUrls = <String>{};
    final finalImages = <String>[];
    final added = <String, String>{};
    try {
      for (var i = 0; i < images.length; i++) {
        final path = images[i];
        if (path.startsWith('assets/')) {
          finalImages.add(path);
        } else if (path.startsWith('http://') ||
            path.startsWith('https://') ||
            path.startsWith('data:image/')) {
          finalImages.add(path);
          keptUrls.add(path);
        } else {
          final url = await _compressAndUploadImage(
            listingId: listingId,
            localPath: path,
            index: i,
          );
          final res = await _connector
              .createListingImage(
                listingId: listingId,
                imageUrl: url,
                isPrimary: false,
                displayOrder: nextOrder++,
              )
              .execute();
          added[url] = res.data.listingImage_insert.id;
          finalImages.add(url);
        }
      }
    } catch (_) {
      // Undo the photos added in this attempt so a retry doesn't duplicate them.
      if (added.isNotEmpty) {
        try {
          await _connector
              .deleteListingImages(
                listingId: listingId,
                ids: added.values.toList(),
              )
              .execute();
        } catch (_) {}
      }
      rethrow;
    }

    final removedIds = [
      for (final entry in idsByUrl.entries)
        if (!keptUrls.contains(entry.key)) entry.value,
    ];
    if (removedIds.isNotEmpty) {
      await _connector
          .deleteListingImages(listingId: listingId, ids: removedIds)
          .execute();
    }
    _galleryById[listingId] = (
      idsByUrl: {
        for (final entry in idsByUrl.entries)
          if (keptUrls.contains(entry.key)) entry.key: entry.value,
        ...added,
      },
      maxOrder: nextOrder - 1,
    );
    return finalImages;
  }

  Future<String> _compressAndUploadImage({
    required String listingId,
    required String localPath,
    required int index,
  }) async {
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

  Future<void> _recordHistoryDiff({
    required String listingId,
    required String userId,
    required Listing previous,
    required Listing updated,
  }) async {
    final diffs = <String, (String, String)>{
      if (previous.title != updated.title)
        'title': (previous.title, updated.title),
      if (previous.price != updated.price)
        'price': (previous.price.toString(), updated.price.toString()),
      if (previous.sport != updated.sport)
        'uniformType': (previous.sport, updated.sport),
      if (previous.size != updated.size) 'size': (previous.size, updated.size),
      if (previous.condition != updated.condition)
        'condition': (previous.condition, updated.condition),
      if (previous.description != updated.description)
        'description': (previous.description, updated.description),
    };

    for (final entry in diffs.entries) {
      await _connector
          .createListingHistory(
            listingId: listingId,
            changedById: userId,
            fieldName: entry.key,
          )
          .oldValue(entry.value.$1)
          .newValue(entry.value.$2)
          .execute();
    }
  }

  // --- Enum mapping helpers ---
  String _encodeDescription(String sport, String rawDescription) {
    final clean = rawDescription.replaceFirst(RegExp(r'^\[[^\]]+\]\s*'), '');
    return '[$sport] $clean';
  }

  (String sport, String cleanDescription) _decodeSportAndDescription(
    String? rawDescription,
    EnumValue<UniformType> fallbackEnum,
  ) {
    final text = rawDescription ?? '';
    final match = RegExp(
      r'^\[([^\]]+)\]\s*(.*)$',
      dotAll: true,
    ).firstMatch(text);
    if (match != null) {
      return (match.group(1)!, match.group(2)!);
    }
    return (_sportFromEnum(fallbackEnum), text);
  }

  UniformType _sportToEnum(String sport) => switch (sport) {
    'Basketball' ||
    'Volleyball' ||
    'Beach Volleyball' ||
    'Football' ||
    'Futsal' ||
    'Handball' ||
    'Korfball' ||
    'Sepak Takraw' ||
    'Softball' => UniformType.TEAM_SPORTS,
    'Swimming' => UniformType.SWIMMING,
    'Arnis' => UniformType.ARNIS,
    'Taekwondo' || 'Martial Arts' => UniformType.MARTIAL_ARTS,
    'Folk Dance' || 'Social Dance' || 'Dance' => UniformType.DANCE,
    'Fitness' ||
    'Philippine Games' ||
    'Adapted PE' ||
    'Regular PathFit' => UniformType.REGULAR_PATHFIT,
    _ => UniformType.OTHER,
  };

  String _sportFromEnum(EnumValue<UniformType> value) =>
      switch (value.stringValue) {
        'TEAM_SPORTS' => 'Basketball',
        'SWIMMING' => 'Swimming',
        'ARNIS' => 'Arnis',
        'MARTIAL_ARTS' => 'Martial Arts',
        'DANCE' => 'Dance',
        'REGULAR_PATHFIT' => 'Regular PathFit',
        _ => 'Other',
      };

  UniformSizeType _sizeToEnum(String size) => switch (size) {
    'XS' => UniformSizeType.XS,
    'S' => UniformSizeType.S,
    'M' => UniformSizeType.M,
    'L' => UniformSizeType.L,
    'XL' => UniformSizeType.XL,
    '2XL' => UniformSizeType.SIZE_2XL,
    '3XL' => UniformSizeType.SIZE_3XL,
    _ => UniformSizeType.M,
  };

  String _sizeFromEnum(EnumValue<UniformSizeType> value) =>
      switch (value.stringValue) {
        'XS' => 'XS',
        'S' => 'S',
        'M' => 'M',
        'L' => 'L',
        'XL' => 'XL',
        'SIZE_2XL' => '2XL',
        'SIZE_3XL' => '3XL',
        _ => 'M',
      };

  UniformSetType _setTypeToEnum(String included) => switch (included) {
    'Complete set' => UniformSetType.COMPLETE_SET,
    'Top only' => UniformSetType.TOP_ONLY,
    'Bottom only' => UniformSetType.BOTTOM_ONLY,
    _ => UniformSetType.COMPLETE_SET,
  };

  String _setTypeFromEnum(EnumValue<UniformSetType> value) =>
      switch (value.stringValue) {
        'COMPLETE_SET' => 'Complete set',
        'TOP_ONLY' => 'Top only',
        'BOTTOM_ONLY' => 'Bottom only',
        _ => 'Complete set',
      };

  OwnerGenderType _genderToEnum(String wornBy) => wornBy == 'Female'
      ? OwnerGenderType.WOMAN_OWNED
      : OwnerGenderType.MAN_OWNED;

  String _genderFromEnum(EnumValue<OwnerGenderType> value) =>
      value.stringValue == 'WOMAN_OWNED' ? 'Female' : 'Male';

  ItemConditionType _conditionToEnum(String condition) => switch (condition) {
    'Brand new' => ItemConditionType.BRAND_NEW,
    'Like new' => ItemConditionType.LIKE_NEW,
    'Good' || 'Gently used' => ItemConditionType.GENTLY_USED,
    'Well-used' || 'Used with flaws' => ItemConditionType.USED_WITH_FLAWS,
    _ => ItemConditionType.GENTLY_USED,
  };

  String _conditionFromEnum(EnumValue<ItemConditionType> value) =>
      switch (value.stringValue) {
        'BRAND_NEW' => 'Brand new',
        'LIKE_NEW' => 'Like new',
        'GENTLY_USED' => 'Good',
        'USED_WITH_FLAWS' => 'Well-used',
        _ => 'Good',
      };
}
