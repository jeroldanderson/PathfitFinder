import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controllers/chat_controller.dart';
import '../controllers/marketplace_controller.dart';
import '../controllers/notification_controller.dart';
import '../models/listing.dart';
import '../services/chat_repository.dart';
import '../services/saved_listings_store.dart';
import '../theme.dart';
import '../widgets/listing_card.dart';
import '../widgets/shared.dart';
import 'chat_screen.dart';
import 'filter_sheet.dart';
import 'listing_details_screen.dart';
import 'notifications_sheet.dart';
import 'profile_screen.dart';
import 'sell_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});
  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _market = MarketplaceController(savedStore: const SavedListingsStore());
  late final _chat = ChatController(
    repository: ChatRepository(lookupListing: _market.find),
  );
  final _notifications = NotificationController();
  final _search = TextEditingController();
  Timer? _inboxPollTimer;
  int _tab = 0;
  bool _isSelectingConversations = false;
  bool _isDeletingConversations = false;
  final Set<String> _selectedConversationIds = {};

  @override
  void initState() {
    super.initState();
    _market.load();
    // Saved hearts are kept per account on this phone ('guest' = preview).
    _market.restoreSaved(FirebaseAuth.instance.currentUser?.uid ?? 'guest');
    _chat.loadInbox();
    _notifications.start();
    _inboxPollTimer = Timer.periodic(const Duration(hours: 1), (_) {
      if (mounted) _chat.loadInbox();
    });
  }

  @override
  void dispose() {
    _inboxPollTimer?.cancel();
    _market.dispose();
    _chat.dispose();
    _notifications.dispose();
    _search.dispose();
    super.dispose();
  }

  void _details(String id) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          ListingDetailsScreen(id: id, market: _market, chat: _chat),
    ),
  );

  void _applyBrowseFilter(ListingFilter filter) => _market.applyFilter(filter);

  List<Widget> _activeFilterChips() {
    final filter = _market.filter;
    final chips = <Widget>[];

    void addChip(String label, ListingFilter updatedFilter) {
      chips.add(
        InputChip(
          label: Text(label),
          labelStyle: const TextStyle(fontSize: 11, color: ink),
          backgroundColor: cream,
          side: const BorderSide(color: line),
          visualDensity: VisualDensity.compact,
          onPressed: () => _applyBrowseFilter(updatedFilter),
        ),
      );
    }

    if (filter.sport != 'All sports') {
      addChip('Sport: ${filter.sport}', filter.copyWith(sport: 'All sports'));
    }

    for (final size in const ['XS', 'S', 'M', 'L', 'XL', '2XL', '3XL']) {
      if (filter.sizes.contains(size)) {
        addChip(
          'Size: $size',
          filter.copyWith(sizes: {...filter.sizes}..remove(size)),
        );
      }
    }

    if (filter.wornBy != 'Any') {
      addChip('Worn by: ${filter.wornBy}', filter.copyWith(wornBy: 'Any'));
    }
    if (filter.number != 'Any') {
      addChip('Jersey: ${filter.number}', filter.copyWith(number: 'Any'));
    }
    if (filter.condition != 'Any') {
      addChip(
        'Condition: ${filter.condition}',
        filter.copyWith(condition: 'Any'),
      );
    }
    if (filter.included != 'Any') {
      addChip('Includes: ${filter.included}', filter.copyWith(included: 'Any'));
    }
    if (filter.sort != 'Newest') {
      addChip('Sort: ${filter.sort}', filter.copyWith(sort: 'Newest'));
    }
    return chips;
  }

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => FilterSheet(controller: _market),
    );
  }

  void _sell() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => SellScreen(market: _market)),
  );

  void _toggleConversationSelection(String conversationId) {
    setState(() {
      if (!_selectedConversationIds.add(conversationId)) {
        _selectedConversationIds.remove(conversationId);
      }
    });
  }

  void _startSelectingConversations([String? conversationId]) {
    setState(() {
      _isSelectingConversations = true;
      if (conversationId != null) {
        _selectedConversationIds.add(conversationId);
      }
    });
  }

  void _cancelSelectingConversations() {
    setState(() {
      _isSelectingConversations = false;
      _selectedConversationIds.clear();
    });
  }

  Future<void> _confirmDeleteSelectedConversations() async {
    if (_selectedConversationIds.isEmpty || _isDeletingConversations) return;
    final selectedIds = Set<String>.of(_selectedConversationIds);
    final count = selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete $count ${count == 1 ? 'conversation' : 'conversations'}?',
        ),
        content: Text(
          'Remove the selected ${count == 1 ? 'conversation' : 'conversations'} from your inbox? The other participant keeps their messages. If they message again, the conversation will return with a fresh view for you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete $count',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _isDeletingConversations = true);
      try {
        await _chat.deleteConversations(selectedIds);
        if (mounted) {
          _cancelSelectingConversations();
          showNotice(
            context,
            '$count ${count == 1 ? 'conversation' : 'conversations'} deleted from your inbox.',
          );
        }
      } on FirebaseException {
        if (mounted) {
          showNotice(context, 'Could not delete conversation. Try again.');
        }
      } finally {
        if (mounted) setState(() => _isDeletingConversations = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _market,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: switch (_tab) {
          0 => _browse(),
          1 => _saved(),
          3 => _inbox(),
          _ => ProfileScreen(market: _market, chat: _chat),
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _chat,
          builder: (context, _) {
            final hasUnreadInbox = _chat.conversations.any((c) => c.hasUnread);
            final allConversationsSelected =
                _chat.conversations.isNotEmpty &&
                _chat.conversations.every(
                  (conversation) =>
                      _selectedConversationIds.contains(conversation.id),
                );
            return Container(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: line)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_tab == 3 && _isSelectingConversations)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                      child: Row(
                        children: [
                          TextButton(
                            onPressed: _isDeletingConversations
                                ? null
                                : () => setState(() {
                                    if (allConversationsSelected) {
                                      _selectedConversationIds.clear();
                                    } else {
                                      _selectedConversationIds
                                        ..clear()
                                        ..addAll(
                                          _chat.conversations.map((c) => c.id),
                                        );
                                    }
                                  }),
                            child: Text(
                              allConversationsSelected
                                  ? 'Deselect all'
                                  : 'Select all',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed:
                                  _selectedConversationIds.isEmpty ||
                                      _isDeletingConversations
                                  ? null
                                  : _confirmDeleteSelectedConversations,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.red.withValues(
                                  alpha: 0.35,
                                ),
                                disabledForegroundColor: Colors.white70,
                              ),
                              child: _isDeletingConversations
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Delete ${_selectedConversationIds.length}',
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: List.generate(5, (i) {
                        const labels = [
                          'Browse',
                          'Saved',
                          'Sell',
                          'Inbox',
                          'Profile',
                        ];
                        const icons = [
                          '77e7b.svg',
                          'a9e90.svg',
                          'b3ede.svg',
                          '5d4a9.svg',
                          '7674b.svg',
                        ];
                        return Expanded(
                          child: Semantics(
                            selected: i == _tab,
                            child: InkWell(
                              key: Key('nav-${labels[i]}'),
                              onTap: () {
                                if (i == 2) {
                                  _sell();
                                } else {
                                  setState(() => _tab = i);
                                  if (i == 3) _chat.loadInbox();
                                }
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: i == 2
                                              ? yellow
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: DesignIcon(icons[i]),
                                      ),
                                      if (i == 3 && hasUnreadInbox)
                                        Positioned(
                                          right: 6,
                                          top: 6,
                                          child: Container(
                                            width: 9,
                                            height: 9,
                                            decoration: BoxDecoration(
                                              color: yellow,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Text(
                                    labels[i],
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: _tab == i ? ink : muted,
                                      fontWeight: _tab == i
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _browse() {
    final pageListings = _market.browseListings;
    final currentPage = _market.browsePage;
    final firstIndex = currentPage * MarketplaceController.browsePageSize;
    final activeFilterChips = _activeFilterChips();

    return RefreshIndicator(
      color: ink,
      backgroundColor: Colors.white,
      onRefresh: () async {
        await Future.wait([
          _market.load(force: true),
          _chat.loadInbox(),
          _notifications.load(),
        ]);
      },
      child: PageBody(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        'assets/brand/pathfitfinder_logo.svg',
                        width: 40,
                        height: 40,
                        semanticsLabel: 'PathFitFinder logo',
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'PathFitFinder',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ListenableBuilder(
                  listenable: _notifications,
                  builder: (context, _) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * .75,
                          ),
                          backgroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(26),
                            ),
                          ),
                          builder: (_) => NotificationsSheet(
                            controller: _notifications,
                            onTapNotification: (n) {
                              if (n.type == 'NEW_MESSAGE') {
                                setState(() => _tab = 3);
                                _chat.loadInbox();
                              } else if (n.type == 'VERIFICATION_UPDATE') {
                                // Profile shows the new status and, if
                                // rejected, the Submit a new document button.
                                setState(() => _tab = 4);
                              } else if (n.referenceId != null) {
                                _details(n.referenceId!);
                              }
                            },
                          ),
                        ),
                        icon: const Icon(
                          Icons.notifications_outlined,
                          color: ink,
                        ),
                      ),
                      if (_notifications.unreadCount > 0)
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: yellow,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Good finds. Fellow Thomasians.',
              style: TextStyle(fontSize: 13, color: muted),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('search'),
                    controller: _search,
                    onChanged: _market.search,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'Search PATHFIT uniforms',
                      hintStyle: TextStyle(fontSize: 12, color: muted),
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(15),
                        child: DesignIcon('9393b.svg', size: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 50,
                  height: 50,
                  child: IconButton.filled(
                    tooltip: 'Open filters',
                    style: IconButton.styleFrom(
                      backgroundColor: ink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed: _openFilters,
                    icon: const DesignIcon('c8e9d.svg'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NEW SEMESTER, SAME SPIRIT',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .6,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'A new home for your old uniform.',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 22),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Sell a uniform',
                    onPressed: _sell,
                    style: IconButton.styleFrom(
                      backgroundColor: yellow,
                      foregroundColor: ink,
                    ),
                    icon: const Text(
                      '↗',
                      style: TextStyle(fontSize: 36, height: 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All uniforms', ...kPathFitSports].map((label) {
                  final selected = label == 'All uniforms'
                      ? _market.filter.sport == 'All sports'
                      : _market.filter.sport == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: ink,
                      backgroundColor: surface,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : ink,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        _applyBrowseFilter(
                          _market.filter.copyWith(
                            sport: label == 'All uniforms'
                                ? 'All sports'
                                : label,
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            if (activeFilterChips.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Filters (${activeFilterChips.length})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () =>
                              _applyBrowseFilter(const ListingFilter()),
                          style: TextButton.styleFrom(
                            foregroundColor: ink,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('Clear all'),
                        ),
                      ],
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: activeFilterChips
                            .map(
                              (chip) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: chip,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Fresh from the campus',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _search.clear();
                    _market.resetBrowse();
                  },
                  child: const Text(
                    'View all',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (pageListings.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Showing ${firstIndex + 1}–${firstIndex + pageListings.length}',
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ),
            if (_market.browseLoading) const LinearProgressIndicator(),
            if (_market.browseError case final message?)
              Row(
                children: [
                  Expanded(child: Text(message)),
                  TextButton(
                    onPressed: _market.retryBrowse,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            if (pageListings.isNotEmpty ||
                (!_market.browseLoading && _market.browseError == null))
              _grid(pageListings),
            if (currentPage > 0 || _market.hasNextBrowsePage)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Previous page',
                      onPressed: currentPage == 0 || _market.browseLoading
                          ? null
                          : () => _market.load(page: currentPage - 1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      'Page ${currentPage + 1}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next page',
                      onPressed:
                          !_market.hasNextBrowsePage || _market.browseLoading
                          ? null
                          : () => _market.load(page: currentPage + 1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _grid(List<Listing> listings, {bool centerSingle = false}) {
    if (listings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 50),
        child: Center(
          child: Text(
            'No uniforms found. Try a different filter.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 480 ? 3 : 2;
        final width = (constraints.maxWidth - 16 * (count - 1)) / count;
        final isCentered = centerSingle && listings.length == 1;
        final grid = Wrap(
          alignment: isCentered ? WrapAlignment.center : WrapAlignment.start,
          spacing: 16,
          runSpacing: 18,
          children: listings
              .map(
                (l) => SizedBox(
                  width: width,
                  child: ListingCard(
                    listing: l,
                    controller: _market,
                    onTap: () => _details(l.id),
                  ),
                ),
              )
              .toList(),
        );
        return isCentered
            ? SizedBox(width: constraints.maxWidth, child: grid)
            : grid;
      },
    );
  }

  Widget _saved() => RefreshIndicator(
    color: ink,
    backgroundColor: Colors.white,
    onRefresh: () async {
      try {
        await _market.refreshSaved();
      } catch (_) {
        if (mounted) showNotice(context, 'Could not refresh saved uniforms.');
      }
    },
    child: PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saved uniforms',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your next fit, kept in one place.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 24),
          if (_market.saved.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: Text('Tap a heart to save a uniform.')),
            )
          else
            SizedBox(
              width: double.infinity,
              child: _grid(_market.saved, centerSingle: false),
            ),
        ],
      ),
    ),
  );

  Widget _inbox() => ListenableBuilder(
    listenable: _chat,
    builder: (context, _) => RefreshIndicator(
      color: ink,
      backgroundColor: Colors.white,
      onRefresh: _chat.loadInbox,
      child: PageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Campus conversations',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                ),
                if (_chat.conversations.isNotEmpty)
                  TextButton(
                    key: const Key('toggle-conversation-delete-mode'),
                    onPressed: _isDeletingConversations
                        ? null
                        : _isSelectingConversations
                        ? _cancelSelectingConversations
                        : () => setState(() {
                            _isSelectingConversations = true;
                            _selectedConversationIds.clear();
                          }),
                    child: Text(
                      _isSelectingConversations ? 'Cancel' : 'Select',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Direct messages with fellow Thomasians.',
              style: TextStyle(fontSize: 12, color: muted),
            ),
            if (_isSelectingConversations) ...[
              const SizedBox(height: 8),
              const Text(
                'Select conversations to delete from your inbox.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
            const SizedBox(height: 24),
            if (_chat.inboxError != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    _chat.inboxError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted),
                  ),
                ),
              )
            else if (_chat.conversations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(
                  child: Text(
                    'No conversations yet. Message a seller from any listing!',
                  ),
                ),
              )
            else
              ..._chat.conversations.map((conv) {
                final selected = _selectedConversationIds.contains(conv.id);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  selected: selected,
                  selectedTileColor: cream.withValues(alpha: 0.45),
                  leading: Photo(
                    conv.listing.images.first,
                    width: 48,
                    height: 48,
                    radius: 12,
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.otherPartyName,
                          style: TextStyle(
                            fontWeight: conv.hasUnread
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (conv.hasUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: yellow,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    conv.listing.deleted
                        ? 'Listing deleted · ${conv.listing.title}'
                        : '${conv.listing.title} · ${conv.lastMessage}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: conv.listing.deleted ? Colors.red.shade700 : muted,
                    ),
                  ),
                  trailing: _isSelectingConversations
                      ? Checkbox(
                          value: selected,
                          visualDensity: VisualDensity.compact,
                          onChanged: _isDeletingConversations
                              ? null
                              : (_) => _toggleConversationSelection(conv.id),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: _isDeletingConversations
                      ? null
                      : _isSelectingConversations
                      ? () => _toggleConversationSelection(conv.id)
                      : () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => ChatScreen(
                                listing: conv.listing,
                                controller: _chat,
                                market: _market,
                                conversationId: conv.id,
                              ),
                            ),
                          );
                          _chat.loadInbox();
                        },
                  onLongPress:
                      _isSelectingConversations || _isDeletingConversations
                      ? null
                      : () => _startSelectingConversations(conv.id),
                );
              }),
          ],
        ),
      ),
    ),
  );
}
