import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_scope.dart';
import 'data/catalog.dart';
import 'data/store.dart';
import 'screens/browse_screens.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const WebArkadeApp());
}

class WebArkadeApp extends StatefulWidget {
  const WebArkadeApp({super.key});

  @override
  State<WebArkadeApp> createState() => _WebArkadeAppState();
}

class _WebArkadeAppState extends State<WebArkadeApp> {
  late Future<(Catalog, Store)> _boot = _load();

  static Future<(Catalog, Store)> _load() async => (await Catalog.load(), await Store.load());

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: siteName,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: FutureBuilder(
          future: _boot,
          builder: (context, snap) {
            if (snap.hasData) {
              final (catalog, store) = snap.data!;
              return AppScope(catalog: catalog, store: store, child: const Shell());
            }
            return Scaffold(
              body: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset('assets/logo.png', width: 110, height: 110),
                  const SizedBox(height: 20),
                  if (snap.hasError) ...[
                    const Text('Could not load the games.', style: TextStyle(color: Palette.muted)),
                    TextButton(onPressed: () => setState(() => _boot = _load()), child: const Text('Try again')),
                  ] else
                    const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3)),
                ]),
              ),
            );
          },
        ),
      );
}

/// The four tabs. Each keeps its own navigation stack, so going to another tab and back
/// leaves you where you were.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  final _navs = List.generate(4, (_) => GlobalKey<NavigatorState>());
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _tab) {
      // Tapping the current tab again goes back to its start.
      _navs[i].currentState?.popUntil((r) => r.isFirst);
    }
    setState(() => _tab = i);
    if (i == 2) Future.delayed(const Duration(milliseconds: 50), _searchFocus.requestFocus);
  }

  @override
  Widget build(BuildContext context) {
    final roots = <Widget>[
      HomeScreen(onSearch: () => _select(2)),
      const CategoriesScreen(),
      SearchScreen(focus: _searchFocus),
      const MyGamesScreen(),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _navs[_tab].currentState!;
        if (nav.canPop()) {
          nav.pop();
        } else if (_tab != 0) {
          setState(() => _tab = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            for (var i = 0; i < roots.length; i++)
              Navigator(
                key: _navs[i],
                onGenerateRoute: (s) => MaterialPageRoute(settings: s, builder: (_) => Scaffold(body: roots[i])),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Browse'),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'My games'),
          ],
        ),
      ),
    );
  }
}
