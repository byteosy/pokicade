import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/catalog.dart';
import '../screens/game_screen.dart';

void openGame(BuildContext context, Game g) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GameScreen(game: g)));

/// A 16:9 thumbnail with the title over it, like the cards on the website.
class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game, this.big = false, this.badge = true});
  final Game game;
  final bool big, badge;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Material(
      color: Palette.s2,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openGame(context, game),
        child: Stack(fit: StackFit.expand, children: [
          CachedNetworkImage(
            imageUrl: game.image(big ? 600 : 300),
            fit: BoxFit.cover,
            memCacheWidth: ((big ? 360 : 180) * dpr).round(),
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (_, _) => const ColoredBox(color: Palette.s2),
            errorWidget: (_, _, _) => const Center(child: Icon(Icons.videogame_asset, color: Palette.muted)),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment(0, .1), end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xDD000000)]),
            ),
          ),
          Positioned(
            left: 8, right: 8, bottom: 6,
            child: Text(game.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: big ? 15 : 12.5, color: Colors.white)),
          ),
          if (badge && game.badge != GameBadge.none)
            Positioned(top: 6, left: 6, child: BadgeChip(game.badge)),
        ]),
      ),
    );
  }
}

class BadgeChip extends StatelessWidget {
  const BadgeChip(this.badge, {super.key});
  final GameBadge badge;

  @override
  Widget build(BuildContext context) {
    final isNew = badge == GameBadge.isNew;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: isNew ? Palette.pri : const Color(0xFFF97316), borderRadius: BorderRadius.circular(6)),
      child: Text(isNew ? 'New' : 'Hot',
          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: isNew ? Palette.onPri : Colors.white)),
    );
  }
}

/// A titled, sideways-scrolling row of games, with an optional "View more".
class GameRow extends StatelessWidget {
  const GameRow({super.key, required this.title, required this.games, this.onMore, this.trailing});
  final String title;
  final List<Game> games;
  final VoidCallback? onMore;
  final Widget? trailing;

  static const cardWidth = 168.0;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionHeader(title: title, onMore: onMore, trailing: trailing),
      SizedBox(
        height: cardWidth * 9 / 16,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: games.length,
          separatorBuilder: (_, _) => const SizedBox(width: 9),
          itemBuilder: (_, i) => SizedBox(width: cardWidth, child: GameCard(game: games[i])),
        ),
      ),
      const SizedBox(height: 18),
    ]);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onMore, this.trailing});
  final String title;
  final VoidCallback? onMore;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 4, 6),
        child: Row(children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
          ?trailing,
          if (onMore != null)
            TextButton(onPressed: onMore, child: const Text('View more', style: TextStyle(color: Palette.pri2, fontWeight: FontWeight.w700))),
        ]),
      );
}

/// A grid of cards for listings, search results and saved games.
class GameGrid extends StatelessWidget {
  const GameGrid({super.key, required this.games, this.padding = const EdgeInsets.all(14)});
  final List<Game> games;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SliverPadding(
        padding: padding,
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220, childAspectRatio: 16 / 9, mainAxisSpacing: 9, crossAxisSpacing: 9),
          itemCount: games.length,
          itemBuilder: (_, i) => GameCard(game: games[i]),
        ),
      );
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Image.asset('assets/logo.png', width: size, height: size),
        const SizedBox(width: 8),
        const Text(siteName, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, letterSpacing: -.3)),
      ]);
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: Palette.muted),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Palette.muted, fontSize: 15)),
        ]),
      );
}
