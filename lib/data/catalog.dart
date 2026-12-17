// The game catalogue, read from assets/games.json (a Playgama export, the same
// file webarkade.net is built from). To update the games: replace that file and rebuild.
//
// This is a port of the website's src/lib/games.ts, so the app picks the same
// categories, home rows, "new" and "hot" games and related games as the site.
import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart' show Color, IconData, Icons;

const siteName = 'Pokecade';
const privacyPolicyUrl = 'https://webarkade.net/privacy_policy';
const siteUrl = 'https://webarkade.net';
const tagline = 'Free online games. No downloads, no login.';

// ---- What appears where (same lists as the website) ----------------------
const sidebarCats = <(String, IconData)>[
  ('action', Icons.sports_martial_arts), ('adventure', Icons.explore), ('arcade', Icons.videogame_asset),
  ('board', Icons.casino), ('cards', Icons.style), ('clicker', Icons.touch_app), ('dress-up', Icons.checkroom),
  ('driving', Icons.directions_car), ('horror', Icons.nights_stay), ('io', Icons.public), ('merge', Icons.merge),
  ('obby', Icons.directions_run), ('puzzle', Icons.extension), ('shooting', Icons.gps_fixed),
  ('simulation', Icons.apartment), ('sports', Icons.emoji_events), ('strategy', Icons.psychology),
  ('tower-defense', Icons.castle),
];
const _homeRows = ['driving', 'puzzle', 'shooting', 'obby', 'multiplayer', 'two-player', 'simulation', 'merge', 'horror', 'io', 'sports', 'idle', 'dress-up', 'tower-defense', 'cards', 'animals'];

class Collection {
  const Collection(this.cat, this.title, this.icon, this.from, this.to);
  final String cat, title;
  final IconData icon;
  final Color from, to;
}

const _collections = [
  Collection('brain', 'Train your brain', Icons.psychology, Color(0xFF3F6212), Color(0xFF84CC16)),
  Collection('racing', 'Full throttle', Icons.directions_car, Color(0xFFB91C1C), Color(0xFFF97316)),
  Collection('two-player', 'Grab a friend', Icons.group, Color(0xFF0369A1), Color(0xFF22D3EE)),
  Collection('cozy', 'Cozy corner', Icons.coffee, Color(0xFF9D174D), Color(0xFFFB7185)),
  Collection('survival', 'Stay alive', Icons.shield, Color(0xFF166534), Color(0xFF4ADE80)),
  Collection('classic', 'Old favourites', Icons.sports_esports, Color(0xFFA16207), Color(0xFFFACC15)),
  Collection('rpg', 'Level up', Icons.auto_awesome, Color(0xFF3730A3), Color(0xFF60A5FA)),
  Collection('story', 'Good stories', Icons.menu_book, Color(0xFF86198F), Color(0xFFE879F9)),
];

// Feed labels that are not useful as browse categories (tech, SEO filler, rival portals).
final _junk = 'mobile mouse easy difficult popular unity unblocked crazy-games cool-games flash video mini 1-player casual addictive webgl unity-games-online borwser for-pc games-for-pc android iphone touchscreen gam-supported amazing exciting construct-games-online godot-games-online cocos-games-online fullscreen challenge simple fast-paced kizi high-quality 67-obby car-for-kids ai controller-compatible teams characters'.split(' ').toSet();
const _names = {'io': '.io', '3d': '3D', '2d': '2D', 'rpg': 'RPG', 'action-rpg': 'Action RPG', 'pvp': 'PvP', 'pve': 'PvE', 'two-player': '2 Player', 'first-person-shooter': 'FPS', 'match-3': 'Match 3', 'gta': 'Crime City', 'rts': 'RTS', 'asmr': 'ASMR', 'cards': 'Card', 'words': 'Word', 'sports': 'Sports', '1v1': '1v1', 'hole-io': 'Hole.io', 'cats': 'Cat', 'tanks': 'Tank', 'animals': 'Animal', 'blocks': 'Block', 'numbers': 'Number'};

String label(String s) => _names[s] ?? s.split('-').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
String catName(String c) => '${label(c)} Games';

enum GameBadge { none, hot, isNew }

class Game {
  Game({
    required this.id, required this.slug, required this.title, required this.desc, required this.how,
    required this.url, required this.img, required this.icon, required this.cats, required this.horizontal,
    required this.vertical, required this.rank,
  });
  final int id, rank;
  final String slug, title, desc, how, url, img, icon;
  List<String> cats;
  final bool horizontal, vertical;
  GameBadge badge = GameBadge.none;

  String image([int width = 300]) => '$img?width=$width';
  String iconAt([int width = 150]) => '$icon?width=$width';
  String get webUrl => '$siteUrl/game/$slug/';
}

class Catalog {
  Catalog._(this.games, this.newest, this.bySlug, this.cats, this._idf);
  final List<Game> games; // feed order = "hot"
  final List<Game> newest;
  final Map<String, Game> bySlug;
  final Map<String, List<Game>> cats;
  final Map<String, double> _idf;

  static Future<Catalog> load() async {
    final text = await rootBundle.loadString('assets/games.json');
    final device = Platform.isIOS ? 'For IOS' : 'For Android';
    return compute(_build, (text, device));
  }

  List<(String, IconData)> get sidebar => sidebarCats.where((c) => cats.containsKey(c.$1)).toList();

  /// Every category, biggest first.
  List<String> get allCats => cats.keys.toList()..sort((a, b) => cats[b]!.length.compareTo(cats[a]!.length));

  List<Game> get hot => games.take(300).toList();
  List<Game> get fresh => newest.take(300).toList();
  List<Game> get az => [...games]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  Game random([Random? r]) => games[(r ?? Random()).nextInt(games.length)];

  /// Home rows. Each game shows up once, so the rows don't repeat each other.
  late final Home home = () {
    final used = <Game>{};
    List<Game> take(Iterable<Game> list, int n) {
      final r = <Game>[];
      for (final g in list) {
        if (r.length == n) break;
        if (used.add(g)) r.add(g);
      }
      return r;
    }

    final top = take(games, 25);
    final fresh = take(newest, 18);
    final colls = [
      for (final c in _collections)
        if (cats.containsKey(c.cat))
          (c, cats[c.cat]!.length, cats[c.cat]!.take(12).where((g) => !used.contains(g)).take(2).toList()),
    ];
    final rows = [for (final c in _homeRows) if (cats.containsKey(c)) (c, take(cats[c]!, 18))];
    return Home(top, fresh, colls, rows);
  }();

  /// Games that share the rarest categories with [g], popular ones first.
  List<Game> related(Game g, [int n = 30]) {
    final sc = <Game, double>{};
    for (final c in g.cats) {
      for (final o in cats[c]!) {
        if (o != g) sc[o] = (sc[o] ?? 0) + _idf[c]!;
      }
    }
    final rel = (sc.entries.map((e) => MapEntry(e.key, e.value + 2 * (1 - e.key.rank / games.length))).toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(n)
        .map((e) => e.key)
        .toList();
    for (final o in games) {
      if (rel.length >= n) break;
      if (o != g && !rel.contains(o)) rel.add(o);
    }
    return rel;
  }

  /// Simple ranked search over titles and categories.
  List<Game> search(String q) {
    final words = q.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return [];
    final scored = <(Game, int)>[];
    for (final g in games) {
      final t = g.title.toLowerCase();
      var s = 0;
      for (final w in words) {
        if (t.startsWith(w)) {
          s += 6;
        } else if (t.contains(' $w')) {
          s += 4;
        } else if (t.contains(w)) {
          s += 2;
        } else if (g.cats.any((c) => c.startsWith(w) || label(c).toLowerCase().startsWith(w))) {
          s += 1;
        } else {
          s = 0;
          break;
        }
      }
      if (s > 0) scored.add((g, s));
    }
    scored.sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : a.$1.rank.compareTo(b.$1.rank));
    return scored.map((e) => e.$1).toList();
  }
}

class Home {
  Home(this.top, this.fresh, this.collections, this.rows);
  final List<Game> top, fresh;
  final List<(Collection, int, List<Game>)> collections;
  final List<(String, List<Game>)> rows;
}

bool _https(Object? u) => Uri.tryParse('$u')?.scheme == 'https';

// Runs in a background isolate: the feed is ~10 MB.
Catalog _build((String, String) input) {
  final (text, device) = input;
  final feed = jsonDecode(text) as Map<String, dynamic>;
  final seen = <String>{};
  final games = <Game>[];
  String img(String u) => u.replaceFirst(RegExp(r'\?width=\d+$'), '');

  for (final seg in feed['segments'] as List) {
    for (final h in (seg['hits'] as List).cast<Map<String, dynamic>>()) {
      final slug = '${h['slug']}'.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '-');
      if (seen.contains(slug)) continue;
      final images = (h['images'] as List?)?.cast<String>() ?? const [];
      if (!_https(h['gameURL']) || images.isEmpty || !_https(images[0])) continue;
      // Leave out games the publisher has not made for this kind of phone.
      final devices = (h['mobileReady'] as List?)?.cast<String>() ?? const [];
      if (!devices.contains(device)) continue;
      seen.add(slug);
      final tags = ((h['tags'] as List?) ?? const []).map((t) => '$t'.replaceFirst(RegExp(r'-games$'), ''));
      final cats = <String>{...((h['genres'] as List?) ?? const []).map((e) => '$e'), ...tags}
          .where((c) => !_junk.contains(c) && RegExp(r'^[a-z0-9-]+$').hasMatch(c))
          .toList();
      final o = (h['screenOrientation'] as Map?) ?? const {};
      games.add(Game(
        id: int.tryParse('${h['id']}') ?? 0, slug: slug, title: '${h['title']}'.trim(),
        desc: '${h['description'] ?? ''}', how: '${h['howToPlayText'] ?? ''}', url: '${h['gameURL']}',
        img: img(images[0]), icon: img(images.length > 1 ? images[1] : images[0]), cats: cats,
        horizontal: o['horizontal'] == true, vertical: o['vertical'] == true, rank: games.length,
      ));
    }
  }

  // "New" means highest Playgama id, since the feed has no dates. "Hot" is the feed's own order.
  final newest = [...games]..sort((a, b) => b.id.compareTo(a.id));
  for (final g in newest.take(150)) {
    g.badge = GameBadge.isNew;
  }
  for (final g in games.take(60)) {
    if (g.badge == GameBadge.none) g.badge = GameBadge.hot;
  }

  final cats = <String, List<Game>>{};
  for (final g in games) {
    for (final c in g.cats) {
      (cats[c] ??= []).add(g);
    }
  }
  cats.removeWhere((_, l) => l.length < 6);
  for (final g in games) {
    g.cats = g.cats.where(cats.containsKey).toList();
  }
  final idf = {for (final e in cats.entries) e.key: log(games.length / e.value.length)};
  return Catalog._(games, newest, {for (final g in games) g.slug: g}, cats, idf);
}
