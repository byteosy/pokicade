import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../data/catalog.dart';
import '../widgets/game_card.dart';
import 'listing_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSearch});
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final c = context.catalog;
    final home = c.home;
    return CustomScrollView(slivers: [
      SliverAppBar(
        floating: true,
        title: const Logo(),
        actions: [
          IconButton(tooltip: 'Search', icon: const Icon(Icons.search), onPressed: onSearch),
          IconButton(tooltip: 'Random game', icon: const Icon(Icons.shuffle), onPressed: () => openGame(context, c.random())),
        ],
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: SectionHeader(
            title: 'Top picks for you',
            onMore: () => ListingScreen.open(context, ListingScreen(title: 'Hot games', subtitle: 'What everyone should be playing right now.', games: c.hot)),
          ),
        ),
      ),
      _Mosaic(games: home.top),
      SliverList.list(children: [
        const SizedBox(height: 18),
        const _RecentRow(),
        GameRow(
          title: 'New games',
          games: home.fresh,
          onMore: () => ListingScreen.open(context, ListingScreen(title: 'New games', subtitle: 'The latest games to land in the arcade.', games: c.fresh)),
        ),
        const SectionHeader(title: 'Pick a mood'),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: home.collections.length,
            separatorBuilder: (_, _) => const SizedBox(width: 9),
            itemBuilder: (_, i) => _CollectionTile(entry: home.collections[i]),
          ),
        ),
        const SizedBox(height: 18),
        for (final (cat, games) in home.rows)
          GameRow(title: catName(cat), games: games, onMore: () => ListingScreen.openCategory(context, cat)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Free games, straight on your phone', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('${c.games.length} games to play. Nothing to install and no account to make. Pick one and press play.',
                style: const TextStyle(color: Palette.muted, height: 1.4)),
            const SizedBox(height: 10),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => launchUrl(Uri.parse(privacyPolicyUrl), mode: LaunchMode.externalApplication),
              child: const Text('Privacy policy', style: TextStyle(decoration: TextDecoration.underline)),
            ),
          ]),
        ),
      ]),
    ]);
  }
}

/// The big first block of the home page: every fifth card is double size.
class _Mosaic extends StatelessWidget {
  const _Mosaic({required this.games});
  final List<Game> games;

  @override
  Widget build(BuildContext context) {
    // Groups of five: one big card across the top, then four small ones in a 2x2 grid.
    final groups = [for (var i = 0; i < games.length; i += 5) games.sublist(i, (i + 5).clamp(0, games.length))];
    return SliverToBoxAdapter(
      child: LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth - 14 * 2).clamp(0.0, 560.0);
        final small = (w - 9) / 2;
        return SizedBox(
          height: w * 9 / 16 + 9 + (small * 9 / 16) * 2 + 9,
          width: box.maxWidth,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 14),
            itemCount: groups.length,
            itemBuilder: (_, gi) {
              final g = groups[gi];
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Column(children: [
                  SizedBox(width: w, height: w * 9 / 16, child: GameCard(game: g[0], big: true, badge: false)),
                  const SizedBox(height: 9),
                  for (var r = 0; r < 2; r++) ...[
                    Row(children: [
                      for (var k = 0; k < 2; k++) ...[
                        if (k == 1) const SizedBox(width: 9),
                        SizedBox(
                          width: small,
                          height: small * 9 / 16,
                          child: 1 + r * 2 + k < g.length ? GameCard(game: g[1 + r * 2 + k], badge: false) : null,
                        ),
                      ],
                    ]),
                    if (r == 0) const SizedBox(height: 9),
                  ],
                ]),
              );
            },
          ),
        );
      }),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow();

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final games = store.recent.map((s) => context.catalog.bySlug[s]).whereType<Game>().take(18).toList();
        return GameRow(title: 'Recently played', games: games);
      },
    );
  }
}

class _CollectionTile extends StatelessWidget {
  const _CollectionTile({required this.entry});
  final (Collection, int, List<Game>) entry;

  @override
  Widget build(BuildContext context) {
    final (c, count, pics) = entry;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => ListingScreen.openCategory(context, c.cat),
      child: Container(
        width: 230,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(colors: [c.from, c.to], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(c.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 2),
              Text('$count games', style: const TextStyle(fontSize: 12.5, color: Color(0xDDFFFFFF))),
            ]),
          ),
          if (pics.isEmpty)
            Icon(c.icon, size: 40, color: Colors.white70)
          else
            for (final g in pics)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(imageUrl: g.iconAt(150), width: 46, height: 46, fit: BoxFit.cover),
                ),
              ),
        ]),
      ),
    );
  }
}
