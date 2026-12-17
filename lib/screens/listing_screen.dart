import 'dart:math';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/catalog.dart';
import '../widgets/game_card.dart';

/// A full list of games: a category, New, Hot or All.
class ListingScreen extends StatelessWidget {
  const ListingScreen({super.key, required this.title, required this.games, this.subtitle, this.cat});
  final String title;
  final String? subtitle;
  final List<Game> games;
  final String? cat;

  factory ListingScreen.category(Catalog c, String cat) =>
      ListingScreen(title: catName(cat), cat: cat, games: c.cats[cat] ?? const [], subtitle: '${c.cats[cat]?.length ?? 0} games');

  static void open(BuildContext context, ListingScreen s) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => s));

  static void openCategory(BuildContext context, String cat) => open(context, ListingScreen.category(context.catalog, cat));

  @override
  Widget build(BuildContext context) {
    final catalog = context.catalog;
    final related = cat == null ? const <String>[] : _relatedCats(catalog, cat!);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar.medium(title: Text(title), floating: true),
        if (subtitle != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Text(subtitle!, style: const TextStyle(color: Palette.muted)),
            ),
          ),
        if (related.isNotEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                itemCount: related.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(label(related[i])),
                  onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => ListingScreen.category(catalog, related[i]))),
                ),
              ),
            ),
          ),
        GameGrid(games: games),
        SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
      ]),
    );
  }
}

// Categories that most often go with [c], weighted so big ones don't always win.
List<String> _relatedCats(Catalog catalog, String c) {
  final co = <String, int>{};
  for (final g in catalog.cats[c] ?? const <Game>[]) {
    for (final x in g.cats) {
      if (x != c) co[x] = (co[x] ?? 0) + 1;
    }
  }
  double score(MapEntry<String, int> e) => e.value / sqrt(catalog.cats[e.key]!.length);
  final list = co.entries.toList()..sort((a, b) => score(b).compareTo(score(a)));
  return list.take(10).map((e) => e.key).toList();
}
