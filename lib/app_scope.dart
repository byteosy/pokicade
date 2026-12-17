import 'package:flutter/material.dart';

import 'data/catalog.dart';
import 'data/store.dart';

/// Gives every screen the catalogue and the saved lists.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.catalog, required this.store, required super.child});
  final Catalog catalog;
  final Store store;

  static AppScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!;

  @override
  bool updateShouldNotify(AppScope old) => catalog != old.catalog || store != old.store;
}

extension AppContext on BuildContext {
  Catalog get catalog => AppScope.of(this).catalog;
  Store get store => AppScope.of(this).store;
}

// Web Arkade colours (src/app/site.css on the website).
abstract final class Palette {
  static const bg = Color(0xFF252526);
  static const s1 = Color(0xFF2F2F31);
  static const s2 = Color(0xFF3C3C3C);
  static const s3 = Color(0xFF4A4A4E);
  static const line = Color(0xFF444448);
  static const muted = Color(0xFFB6B6BD);
  static const pri = Color(0xFF84CC16);
  static const pri2 = Color(0xFFA3E635);
  static const onPri = Color(0xFF142305);
}

ThemeData buildTheme() {
  final scheme = const ColorScheme.dark(
    primary: Palette.pri, onPrimary: Palette.onPri, secondary: Palette.pri2, onSecondary: Palette.onPri,
    surface: Palette.bg, onSurface: Colors.white, surfaceContainerHighest: Palette.s2, outline: Palette.line,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.bg,
    appBarTheme: const AppBarTheme(backgroundColor: Palette.bg, surfaceTintColor: Colors.transparent, elevation: 0, centerTitle: false),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.s1,
      indicatorColor: Palette.pri.withValues(alpha: .22),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? Palette.pri2 : Palette.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: s.contains(WidgetState.selected) ? Colors.white : Palette.muted)),
    ),
    chipTheme: const ChipThemeData(backgroundColor: Palette.s2, side: BorderSide.none, labelStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: Palette.s2, hintStyle: const TextStyle(color: Palette.muted),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: Palette.s3, contentTextStyle: TextStyle(color: Colors.white)),
  );
}
