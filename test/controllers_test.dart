import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pathfitfinder/controllers/auth_controller.dart';
import 'package:pathfitfinder/controllers/chat_controller.dart';
import 'package:pathfitfinder/controllers/listing_editor_controller.dart';
import 'package:pathfitfinder/controllers/marketplace_controller.dart';
import 'package:pathfitfinder/models/auth_models.dart';
import 'package:pathfitfinder/models/chat_message.dart';
import 'package:pathfitfinder/models/listing.dart';
import 'package:pathfitfinder/services/auth_service.dart';
import 'package:pathfitfinder/services/chat_repository.dart';
import 'package:pathfitfinder/services/marketplace_repository.dart';

Listing _uniform(String id, {bool sold = false}) => Listing(
  id: id,
  title: 'Basketball uniform $id',
  price: 250,
  sport: 'Basketball',
  size: 'M',
  wornBy: 'Male',
  condition: 'Like new',
  images: const ['assets/figma/8b601.png'],
  owned: true,
  sold: sold,
);

class RecordingMarketplaceRepository extends Fake
    implements MarketplaceRepository {
  final rows = [for (var i = 0; i < 9; i++) _uniform('$i')];
  final requests =
      <({int limit, int offset, ListingFilter filter, String search})>[];
  final List<Completer<List<Listing>>> pending = [];
  bool deferBrowse = false;

  @override
  Future<List<Listing>> fetchBrowse({
    required int limit,
    required int offset,
    required ListingFilter filter,
    required String search,
  }) async {
    requests.add((
      limit: limit,
      offset: offset,
      filter: filter,
      search: search,
    ));
    if (deferBrowse) {
      final response = Completer<List<Listing>>();
      pending.add(response);
      return response.future;
    }
    return rows.where((row) => !row.sold).skip(offset).take(limit).toList();
  }

  @override
  Future<List<Listing>> fetchOwned() async => [...rows];

  @override
  Future<Listing?> fetchDetails(String id) async => rows
      .where((row) => row.id == id)
      .firstOrNull
      ?.copyWith(images: const ['assets/figma/8b601.png', 'another-photo']);

  @override
  Future<Listing> createListing(Listing draft) async {
    rows.insert(0, draft);
    return draft;
  }

  @override
  Future<Listing> updateListing(Listing updated, {Listing? previous}) async {
    rows[rows.indexWhere((row) => row.id == updated.id)] = updated;
    return updated;
  }

  @override
  Future<void> markAsSold(String listingId, {Listing? previous}) async {
    final index = rows.indexWhere((row) => row.id == listingId);
    rows[index] = rows[index].copyWith(sold: true);
  }
}

class PendingAuthService implements AuthService {
  final completer = Completer<void>();
  RegistrationRequest? request;
  @override
  Future<void> register(RegistrationRequest request) {
    this.request = request;
    return completer.future;
  }

  @override
  Future<void> login({required String email, required String password}) =>
      completer.future;
}

class RecordingChatRepository extends Fake implements ChatRepository {
  final loadedConversationIds = <String?>[];
  final sentConversationIds = <String?>[];

  @override
  List<ConversationSummary> get conversations => const [];

  @override
  List<ChatMessage> messages(String threadId) => [ChatMessage(threadId)];

  @override
  String otherPartyName(String threadId, {String? fallbackName}) =>
      fallbackName ?? threadId;

  @override
  Future<List<ConversationSummary>> fetchConversations() async => const [];

  @override
  Future<void> loadThread(String listingId, {String? conversationId}) async {
    loadedConversationIds.add(conversationId);
  }

  @override
  Future<void> sendMessage({
    required String listingId,
    required String content,
    String? conversationId,
  }) async {
    sentConversationIds.add(conversationId);
  }
}

void main() {
  test('username boundaries and allowed characters', () {
    for (final name in ['', 'ab', 'a b', 'name!', 'a' * 21, ' name']) {
      expect(AuthValidators.username(name), isNotNull, reason: name);
    }
    for (final name in ['abc', 'user.name_12', 'a' * 20]) {
      expect(AuthValidators.username(name), isNull, reason: name);
    }
  });
  test('UST email accepts student subdomains and rejects lookalikes', () {
    for (final email in ['student@ust.edu.ph', 'student@cics.ust.edu.ph']) {
      expect(AuthValidators.email(email), isNull);
    }
    for (final email in [
      'student@gmail.com',
      'student@fakeust.edu.ph',
      'a@ust.edu.ph.evil',
      'a@@ust.edu.ph',
    ]) {
      expect(AuthValidators.email(email), isNotNull);
    }
    expect(AuthValidators.password('1234567'), isNotNull);
    expect(AuthValidators.password('12345678'), isNull);
    expect(AuthValidators.password('', registration: false), isNotNull);
  });
  test(
    'auth has loading/error states and carries username into service request',
    () async {
      final service = PendingAuthService();
      final auth = AuthController(service: service);
      final future = auth.submit(
        registration: true,
        email: 'a@ust.edu.ph',
        password: 'password1',
        username: 'student_1',
        verificationPath: 'id.png',
      );
      expect(auth.loading, isTrue);
      expect(service.request!.username, 'student_1');
      service.completer.completeError(const AuthUnavailable());
      await future;
      expect(auth.loading, isFalse);
      expect(auth.error, contains('not connected'));
      auth.dispose();
    },
  );
  test('default login never claims success', () async {
    final auth = AuthController();
    await auth.submit(
      registration: false,
      email: 'a@ust.edu.ph',
      password: 'password1',
    );
    expect(auth.error, contains('not been signed in'));
    auth.dispose();
  });
  test(
    'Browse sends offsets and keeps saved and owned listings separate',
    () async {
      final repository = RecordingMarketplaceRepository();
      final market = MarketplaceController(repository: repository);
      addTearDown(market.dispose);

      await market.load();
      expect(repository.requests.single.limit, 7);
      expect(market.browseListings.map((listing) => listing.id), [
        '0',
        '1',
        '2',
        '3',
        '4',
        '5',
      ]);
      expect(market.hasNextBrowsePage, isTrue);
      market.toggleSaved('0');

      await market.load(page: 1);
      expect(repository.requests.last.offset, 6);
      expect(market.browseListings.map((listing) => listing.id), [
        '6',
        '7',
        '8',
      ]);
      expect(market.hasNextBrowsePage, isFalse);
      expect(market.saved.single.id, '0');
      expect(market.details('0'), isNull);
      expect((await market.loadDetails('0'))?.images, hasLength(2));
      await market.loadOwned();
      expect(market.ownedListings, hasLength(9));
      await market.markSold('0');
      expect(market.saved, isEmpty);
      expect(market.ownedListings.first.sold, isTrue);
      expect(market.details('0')?.sold, isTrue);
    },
  );

  test(
    'changing filters restarts Browse and ignores stale responses',
    () async {
      final repository = RecordingMarketplaceRepository()..deferBrowse = true;
      final market = MarketplaceController(repository: repository);
      addTearDown(market.dispose);
      final previous = market.load(page: 1);
      const filter = ListingFilter(
        sport: 'Basketball',
        sizes: {'M'},
        sort: 'Low to high',
      );
      market.applyFilter(filter);
      expect(repository.requests.last.offset, 0);
      expect(repository.requests.last.filter, same(filter));
      repository.pending.last.complete([_uniform('current')]);
      await Future<void>.delayed(Duration.zero);
      repository.pending.first.complete([_uniform('stale')]);
      await previous;
      expect(market.browseListings.single.id, 'current');
      expect(market.browsePage, 0);
    },
  );

  test('draft, publishing and editing preserve listing identity', () async {
    final editor = ListingEditorController();
    expect(editor.validatePhotos(), isFalse);
    editor.addSamplePhotos();
    editor.price = '250';
    editor.description = 'Used for one term.';

    final market = MarketplaceController(
      repository: RecordingMarketplaceRepository(),
    );
    final draft = editor.buildListing();
    market.saveDraft(draft);
    final restored = ListingEditorController(initial: market.draft);
    expect(restored.images.length, 2);
    expect(restored.price, '250');
    await market.save(restored.buildListing());
    expect(market.draft, isNull);
    await market.save(draft.copyWith(price: 200));
    expect(market.find(draft.id)!.price, 200);
    expect(market.ownedListings.where((l) => l.id == draft.id).length, 1);
    editor.dispose();
    restored.dispose();
    market.dispose();
  });
  test('listing size filter matches any selected size', () {
    const listing = Listing(
      id: 'size-test',
      title: 'Uniform',
      price: 250,
      sport: 'Basketball',
      size: 'M',
      wornBy: 'Male',
      condition: 'Good',
      images: [],
    );

    expect(const ListingFilter(sizes: {'S', 'M'}).matches(listing), isTrue);
    expect(const ListingFilter(sizes: {'S', 'L'}).matches(listing), isFalse);
    expect(const ListingFilter().matches(listing), isTrue);
  });
  test('messages stay isolated by listing and blank messages are ignored', () {
    final chat = ChatController();
    chat.send('volleyball', 'Hello!');
    chat.send('volleyball', '  ');
    expect(chat.messages('volleyball').single.text, 'Hello!');
    expect(chat.messages('basketball').length, 4);
    chat.dispose();
  });
  test('inbox thread identity is retained while loading and sending', () async {
    final repository = RecordingChatRepository();
    final chat = ChatController(repository: repository);
    await chat.openThread('listing-1', conversationId: 'conversation-1');
    await chat.send('listing-1', 'Hello', conversationId: 'conversation-1');
    expect(repository.loadedConversationIds, ['conversation-1']);
    expect(repository.sentConversationIds, ['conversation-1']);
    expect(chat.messages('conversation-1').single.text, 'conversation-1');
    expect(chat.messages('conversation-2').single.text, 'conversation-2');
    chat.closeThread();
    chat.dispose();
  });
  test('chat header can fall back to the listing seller name', () {
    final chat = ChatController(repository: RecordingChatRepository());
    expect(
      chat.otherPartyName('listing-1', fallbackName: 'Seller Profile'),
      'Seller Profile',
    );
    chat.dispose();
  });
  test('editing price preserves a specific listing title and sold status', () {
    final original = _uniform('sold-shirt', sold: true);
    final editor = ListingEditorController(initial: original);
    editor.price = '160';
    final edited = editor.buildListing();
    expect(edited.title, original.title);
    expect(edited.sold, isTrue);
    expect(edited.price, 160);
    editor.dispose();
  });
}
