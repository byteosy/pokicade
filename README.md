# Web Arkade (Flutter)

The mobile app version of [webarkade.net](https://webarkade.net): the same games, categories and look (dark grey and lime), for Android and iOS.

    flutter run

- **Games:** `assets/games.json` is the Playgama export from the Game Island folder. To update the games, replace it and rebuild. Games the feed doesn't mark for the phone's platform ("For Android" / "For IOS") are left out.
- **Rules:** `lib/data/catalog.dart` is a port of the website's `src/lib/games.ts`: the same junk-tag filter, categories (6+ games), home rows, mood collections, related games. "New" is the highest Playgama id; "Hot" is the feed's own order.
- **Tabs:** Home, Browse (sidebar + all categories), Search, My games (favorites and recently played, saved on the phone).
- **Playing:** `lib/screens/player_screen.dart` opens the game's Playgama embed full screen in a web view, turns the phone the way the game is made (landscape-only, portrait-only, or either) and keeps the page on playgama.com.
- **Look:** colours in `Palette` in `lib/app_scope.dart`. App icon from `assets/logo.png` (`dart run flutter_launcher_icons`).
