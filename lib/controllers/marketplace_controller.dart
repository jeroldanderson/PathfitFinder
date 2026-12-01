import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/listing.dart';
import '../services/marketplace_repository.dart';

class MarketplaceController extends ChangeNotifier {
  MarketplaceController({MarketplaceRepository? repository})
    : _repository = repository ?? MarketplaceRepository();

  static const browsePageSize = 6;
  static const _searchDelay = Duration(milliseconds: 350);

  final MarketplaceRepository _repository;
  final Map<String, Listing?> _saved = {};
  final Map<String, Listing> _details = {};
  List<Listing> browseListings = const [];
  List<Listing> ownedListings = const [];
  ListingFilter filter = const ListingFilter();
  String query = '';
  Listing? draft;

  int browsePage = 0;
  bool hasNextBrowsePage = false;
  bool browseLoading = false;
  String? browseError;
  bool ownedLoading = false;
  String? ownedError;
  bool loading = false;
  String? error;

  Timer? _searchTimer;
  int _browseRequest = 0;
  int _requestedPage = 0;
  int _ownedRequest = 0;
  int _listingRevision = 0;
  bool _disposed = false;

  Future<void> load({int? page}) async {
    _searchTimer?.cancel();
    final request = ++_browseRequest;
    final currentFilter = filter;
    final currentQuery = query;
    var target = page ?? browsePage;
    _requestedPage = target;
    browseLoading = true;
    browseError = null;
    _notify();
    try {
      List<Listing> rows;
      while (true) {
        rows = await _repository.fetchBrowse(
          limit: browsePageSize + 1,
          offset: target * browsePageSize,
          filter: currentFilter,
          search: currentQuery,
        );
        if (_disposed || request != _browseRequest) return;
        if (rows.isNotEmpty || target == 0) break;
        // A listing can become unavailable while the user changes pages.
        target--;
      }
      browseListings = List.unmodifiable(rows.take(browsePageSize));
      hasNextBrowsePage = rows.length > browsePageSize;
      browsePage = target;
      for (final listing in browseListings) {
        if (_saved.containsKey(listing.id)) _saved[listing.id] = listing;
      }
    } catch (_) {
      if (request == _browseRequest) {
        browseError = 'Unable to load listings right now.';
      }
    } finally {
      if (request == _browseRequest) {
        browseLoading = false;
        _notify();
      }
    }
  }

  Future<void> retryBrowse() => load(page: _requestedPage);

  void search(String value) {
    if (query == value) return;
    query = value;
    _resetBrowse();
    // Ignore any request for the old search while waiting for typing to pause.
    _browseRequest++;
    browseLoading = true;
    _notify();
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDelay, () => unawaited(load()));
  }

  void applyFilter(ListingFilter value) {
    filter = value;
    _resetBrowse();
    unawaited(load());
  }

  void resetBrowse() {
    query = '';
    applyFilter(const ListingFilter());
  }

  void _resetBrowse() {
    browsePage = 0;
    _requestedPage = 0;
    hasNextBrowsePage = false;
    browseListings = const [];
    browseError = null;
  }

  Future<void> loadOwned() async {
    final request = ++_ownedRequest;
    ownedLoading = true;
    ownedError = null;
    _notify();
    try {
      final listings = await _repository.fetchOwned();
      if (!_disposed && request == _ownedRequest) {
        ownedListings = List.unmodifiable(listings);
      }
    } catch (_) {
      if (request == _ownedRequest) {
        ownedError = 'Could not load your listings. Try again.';
      }
    } finally {
      if (request == _ownedRequest) {
        ownedLoading = false;
        _notify();
      }
    }
  }

  Listing? find(String id) =>
      _details[id] ??
      ownedListings.where((listing) => listing.id == id).firstOrNull ??
      browseListings.where((listing) => listing.id == id).firstOrNull ??
      _saved[id];

  Listing? details(String id) => _details[id];

  Future<Listing?> loadDetails(String id) async {
    final revision = _listingRevision;
    final listing = await _repository.fetchDetails(id);
    if (_disposed) return null;
    if (revision != _listingRevision) return loadDetails(id);
    if (listing == null) {
      _details.remove(id);
    } else {
      _details[id] = listing;
    }
    if (_saved.containsKey(id)) _saved[id] = listing;
    _notify();
    return listing;
  }

  bool isSaved(String id) => _saved.containsKey(id);

  List<Listing> get saved => _saved.values
      .whereType<Listing>()
      .where((listing) => !listing.sold && !listing.reserved)
      .toList(growable: false);

  void toggleSaved(String id) {
    if (_saved.containsKey(id)) {
      _saved.remove(id);
    } else {
      final listing = find(id);
      if (listing == null) return;
      _saved[id] = listing;
    }
    _notify();
  }

  Future<void> refreshSaved() async {
    if (_saved.isEmpty) return;
    final ids = _saved.keys.toList();
    final revision = _listingRevision;
    final listings = await _repository.fetchSaved(ids);
    if (_disposed || revision != _listingRevision) return;
    final byId = {for (final listing in listings) listing.id: listing};
    for (final id in ids) {
      if (_saved.containsKey(id)) _saved[id] = byId[id];
    }
    _notify();
  }

  void saveDraft(Listing value) {
    draft = value;
    _notify();
  }

  Future<void> save(Listing value) async {
    final existing = find(value.id);
    await _mutate(() async {
      final listing = existing == null
          ? await _repository.createListing(value)
          : await _repository.updateListing(value, previous: existing);
      _replaceListing(listing.id, listing);
      draft = null;
    });
  }

  Future<void> markSold(String id) => _mutate(() async {
    final previous = find(id);
    await _repository.markAsSold(id, previous: previous);
    _replaceListing(id, previous?.copyWith(sold: true, reserved: false));
  });

  Future<void> markReserved(String id) => _mutate(() async {
    final previous = find(id);
    await _repository.markReserved(id);
    _replaceListing(id, previous?.copyWith(sold: false, reserved: true));
  });

  Future<void> markAvailable(String id) => _mutate(() async {
    final previous = find(id);
    await _repository.markAvailable(id);
    _replaceListing(id, previous?.copyWith(sold: false, reserved: false));
  });

  Future<void> delete(String id) => _mutate(() async {
    await _repository.softDelete(id);
    _replaceListing(id, null);
    _saved.remove(id);
  });

  // Sync open detail routes and per-screen caches after a successful write.
  void _replaceListing(String id, Listing? listing) {
    if (listing == null) {
      _details.remove(id);
    } else if (_details.containsKey(id)) {
      _details[id] = listing;
    }
    final ownIndex = ownedListings.indexWhere((item) => item.id == id);
    ownedListings = List.unmodifiable([
      if (ownIndex < 0 && listing?.owned == true) listing!,
      for (final item in ownedListings)
        if (item.id != id) item else ?listing,
    ]);
    browseListings = List.unmodifiable([
      for (final item in browseListings)
        if (item.id != id)
          item
        else if (listing != null && !listing.reserved && !listing.sold)
          listing,
    ]);
    if (_saved.containsKey(id)) _saved[id] = listing;
  }

  Future<void> _mutate(Future<void> Function() action) async {
    if (loading) throw StateError('Another listing change is in progress.');
    loading = true;
    error = null;
    _notify();
    try {
      await action();
      _listingRevision++;
      if (!_disposed) {
        if (ownedLoading) unawaited(loadOwned());
        unawaited(load());
      }
    } on StateError catch (e) {
      error = e.message;
      rethrow;
    } catch (_) {
      error = 'Could not save listing. Please try again.';
      rethrow;
    } finally {
      loading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
