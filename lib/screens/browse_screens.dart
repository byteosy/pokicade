import 'dart:async';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/catalog.dart';
import '../widgets/game_card.dart';
import 'listing_screen.dart';

/// The website's sidebar and its "All categories" page, in one tab.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.catalog;
    Widget tile(IconData icon, String text, VoidCallback onTap, [String? trailing]) => ListTile(
          leading: Icon(icon, color: Palette.pri2),
          title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: trailing == null ? null : Text(trailing, style: const TextStyle(color: Palette.muted)),
          onTap: onTap,
        );
    void list(String title, String sub, List<Game> games) =>
        ListingScreen.open(context, ListingScreen(title: title, subtitle: sub, games: games));

    return CustomScrollView(slivers: [
      const SliverAppBar(floating: true, title: Text('Browse', style: TextStyle(fontWeight: FontWeight.w800))),
      SliverList.list(children: [
        tile(Icons.auto_awesome, 'New', () => list('New games', 'The latest games to land in the arcade.', c.fresh)),
        tile(Icons.local_fire_department, 'Hot games', () => list('Hot games', 'What everyone should be playing right now.', c.hot)),
        tile(Icons.sort_by_alpha, 'All games', () => list('All games', 'Every game we have, A to Z. All ${c.games.length} of them.', c.az), '${c.games.length}'),
        if (c.cats.containsKey('multiplayer')) tile(Icons.groups, 'Multiplayer', () => ListingScreen.openCategory(context, 'multiplayer')),
        if (c.cats.containsKey('two-player')) tile(Icons.people, '2 Player', () => ListingScreen.openCategory(context, 'two-player')),
        const Divider(color: Palette.line),
        for (final (cat, icon) in c.sidebar) tile(icon, label(cat), () => ListingScreen.openCategory(context, cat), '${c.cats[cat]!.length}'),
        const Divider(color: Palette.line),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text('All categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final cat in c.allCats)
              ActionChip(label: Text('${label(cat)}  ${c.cats[cat]!.length}'), onPressed: () => ListingScreen.openCategory(context, cat)),
          ]),
        ),
      ]),
    ]);
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.focus});
  final FocusNode? focus;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  Timer? _debounce;
  List<Game> _results = const [];

  void _changed(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () => setState(() => _results = context.catalog.search(q)));
    setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.catalog;
    final q = _text.text.trim();
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverAppBar(
          floating: true,
          toolbarHeight: 68,
          title: TextField(
            controller: _text,
            focusNode: widget.focus,
            onChanged: _changed,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search ${c.games.length} games',
              prefixIcon: const Icon(Icons.search, color: Palette.muted),
              suffixIcon: q.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () { _text.clear(); _changed(''); }),
            ),
          ),
        ),
        if (q.isEmpty) ...[
          const SliverToBoxAdapter(child: SectionHeader(title: 'Popular categories')),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (cat, icon) in c.sidebar)
                  ActionChip(avatar: Icon(icon, size: 18, color: Palette.pri2), label: Text(label(cat)), onPressed: () => ListingScreen.openCategory(context, cat)),
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: SectionHeader(title: 'Hot right now')),
          GameGrid(games: c.games.take(24).toList(), padding: const EdgeInsets.fromLTRB(14, 0, 14, 14)),
        ] else if (_results.isEmpty)
          const SliverFillRemaining(hasScrollBody: false, child: EmptyState(icon: Icons.search_off, text: 'No games match that. Try another word.'))
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text('${_results.length} games', style: const TextStyle(color: Palette.muted)),
            ),
          ),
          GameGrid(games: _results),
        ],
      ],
    );
  }
}

/// Favorites and Recently played, saved on the phone.
class MyGamesScreen extends StatelessWidget {
  const MyGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final c = context.catalog;
    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (_, _) => [
          const SliverAppBar(
            floating: true,
            pinned: true,
            title: Text('My games', style: TextStyle(fontWeight: FontWeight.w800)),
            bottom: TabBar(
              indicatorColor: Palette.pri,
              labelColor: Colors.white,
              unselectedLabelColor: Palette.muted,
              tabs: [Tab(text: 'Favorites'), Tab(text: 'Recently played')],
            ),
          ),
        ],
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            List<Game> pick(List<String> slugs) => slugs.map((s) => c.bySlug[s]).whereType<Game>().toList();
            final favs = pick(store.favorites), recent = pick(store.recent);
            return TabBarView(children: [
              favs.isEmpty
                  ? const Center(child: EmptyState(icon: Icons.favorite_border, text: 'Tap the heart on a game to keep it here.'))
                  : CustomScrollView(slivers: [GameGrid(games: favs)]),
              recent.isEmpty
                  ? const Center(child: EmptyState(icon: Icons.history, text: 'Games you play show up here.'))
                  : CustomScrollView(slivers: [
                      GameGrid(games: recent),
                      SliverToBoxAdapter(
                        child: Center(
                          child: TextButton.icon(onPressed: store.clearRecent, icon: const Icon(Icons.delete_outline), label: const Text('Clear history')),
                        ),
                      ),
                    ]),
            ]);
          },
        ),
      ),
    );
  }
}
