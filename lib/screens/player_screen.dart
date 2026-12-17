import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../app_scope.dart';
import '../data/catalog.dart';

/// Plays a game full screen, in a web view of its Playgama embed.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.game});
  final Game game;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final WebViewController _web;
  late final Uri _start = Uri.parse(widget.game.url);
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final g = widget.game;
    // Turn the phone the way the game is made to be played.
    SystemChrome.setPreferredOrientations(switch ((g.horizontal, g.vertical)) {
      (true, false) => [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
      (false, true) => [DeviceOrientation.portraitUp],
      _ => DeviceOrientation.values,
    });
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    final PlatformWebViewControllerCreationParams params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(allowsInlineMediaPlayback: true, mediaTypesRequiringUserAction: const {})
        : const PlatformWebViewControllerCreationParams();
    _web = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (e) {
          if (e.isForMainFrame == true && mounted) setState(() => _error = 'The game could not load. Check your connection.');
        },
        // Keep the player on the game: the page itself may not wander off to other sites
        // (ads and links). The game's own frames load as normal.
        onNavigationRequest: (r) {
          if (!r.isMainFrame) return NavigationDecision.navigate;
          final host = Uri.tryParse(r.url)?.host ?? '';
          return host == _start.host || host.endsWith('.playgama.com') || host == 'playgama.com'
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ));
    final platform = _web.platform;
    if (platform is AndroidWebViewController) platform.setMediaPlaybackRequiresUserGesture(false);
    if (platform is WebKitWebViewController) platform.setAllowsBackForwardNavigationGestures(false);
    _web.loadRequest(_start);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const []); // back to the app's default: any way up
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _error = null;
      _loading = true;
    });
    _web.loadRequest(_start);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return Scaffold(
      backgroundColor: Colors.black,
      // Expand, so the game fills the screen. (A Stack takes its size from its unpositioned
      // children: with the exit button unpositioned, the game shrank to the button's size.)
      body: Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: WebViewWidget(controller: _web)),
        if (_loading || _error != null)
          Positioned.fill(
            child: ColoredBox(
              color: Palette.bg,
              child: Stack(fit: StackFit.expand, children: [
                Opacity(opacity: .25, child: CachedNetworkImage(imageUrl: g.image(600), fit: BoxFit.cover)),
                Center(
                  child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CachedNetworkImage(imageUrl: g.iconAt(300), width: 110, height: 110, fit: BoxFit.cover),
                    ),
                    const SizedBox(height: 14),
                    Text(g.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 18),
                    if (_error == null)
                      const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3))
                    else ...[
                      Text(_error!, style: const TextStyle(color: Palette.muted)),
                      const SizedBox(height: 10),
                      FilledButton.icon(onPressed: _reload, icon: const Icon(Icons.refresh), label: const Text('Try again')),
                    ],
                  ])),
                ),
              ]),
            ),
          ),
        // Exit button, small and out of the way of the game's own controls.
        Positioned(
          left: 0,
          top: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Material(
                color: const Color(0x66000000),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Exit game',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
