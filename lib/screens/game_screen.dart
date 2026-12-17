import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app_scope.dart';
import '../data/catalog.dart';
import '../widgets/game_card.dart';
import '../widgets/prose.dart';
import 'listing_screen.dart';
import 'player_screen.dart';

/// A game's page: cover, Play, favorite and share, then its description and related games.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.game});
  final Game game;

  Future<void> _play(BuildContext context) async {
    await context.store.played(game.slug);
    if (!context.mounted) return;
    // On the root navigator, so the game covers the tab bar too.
    await Navigator.of(context, rootNavigator: true).push(PageRouteBuilder(
      pageBuilder: (_, _, _) => PlayerScreen(game: game),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.catalog;
    final store = context.store;
    final related = c.related(game);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: width * 9 / 16,
          backgroundColor: Palette.bg,
          actions: [
            ListenableBuilder(
              listenable: store,
              builder: (context, _) {
                final fav = store.isFavorite(game.slug);
                return IconButton(
                  tooltip: fav ? 'Remove from favorites' : 'Add to favorites',
                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? const Color(0xFFFB7185) : null),
                  onPressed: () async {
                    final now = await store.toggleFavorite(game.slug);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(now ? 'Added to favorites' : 'Removed from favorites')));
                  },
                );
              },
            ),
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.ios_share),
              onPressed: () => SharePlus.instance.share(ShareParams(uri: Uri.parse(game.webUrl), subject: game.title)),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: GestureDetector(
              onTap: () => _play(context),
              child: Stack(fit: StackFit.expand, children: [
                CachedNetworkImage(imageUrl: game.image(600), fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x88000000), Colors.transparent, Color(0xEE252526)]),
                  ),
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(color: Palette.pri, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded, size: 44, color: Palette.onPri),
                  ),
                ),
              ]),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CachedNetworkImage(imageUrl: game.iconAt(150), width: 64, height: 64, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(game.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, height: 1.15)),
                  if (game.badge != GameBadge.none) ...[const SizedBox(height: 4), BadgeChip(game.badge)],
                ]),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: () => _play(context),
              icon: const Icon(Icons.play_arrow_rounded, size: 28),
              label: const Text('Play now'),
            ),
          ),
        ),
        if (game.cats.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                for (final cat in game.cats.take(12))
                  ActionChip(label: Text(label(cat)), onPressed: () => ListingScreen.openCategory(context, cat)),
              ]),
            ),
          ),
        if (game.how.trim().isNotEmpty)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Palette.s1, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.sports_esports, color: Palette.pri2, size: 20),
                  SizedBox(width: 8),
                  Text('How to play', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ]),
                const SizedBox(height: 6),
                Text(game.how.trim(), style: const TextStyle(color: Palette.muted, height: 1.45)),
              ]),
            ),
          ),
        if (related.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: GameRow(title: 'You may also like', games: related.take(18).toList()),
            ),
          ),
        if (game.desc.trim().isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _Description(text: game.desc),
            ),
          ),
        if (related.length > 18) ...[
          const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.only(top: 12), child: SectionHeader(title: 'More games like this'))),
          GameGrid(games: related.skip(18).toList(), padding: const EdgeInsets.fromLTRB(14, 0, 14, 14)),
        ],
        SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 12)),
      ]),
    );
  }
}

/// Feed descriptions are long; show the start and let people open the rest.
class _Description extends StatefulWidget {
  const _Description({required this.text});
  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final blocks = proseBlocks(widget.text);
    final short = !_open && blocks.length > 4;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('About this game', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Prose(blocks: short ? blocks.take(4).toList() : blocks),
      if (blocks.length > 4)
        TextButton(
          onPressed: () => setState(() => _open = !_open),
          child: Text(_open ? 'Show less' : 'Read more', style: const TextStyle(color: Palette.pri2, fontWeight: FontWeight.w700)),
        ),
    ]);
  }
}
