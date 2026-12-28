import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../data/ads/ad_platform.dart';
import '../../data/ads/ad_service.dart';
import '../../l10n/app_localizations.dart';

/// The place for a banner on the tab at [route].
///
/// There is an ad only while that tab is in front. It is thrown away as soon as
/// a document, a tool or another tab opens, so nothing loads or refreshes
/// behind them.
class AdSlot extends ConsumerStatefulWidget {
  const AdSlot({required this.route, super.key});

  final String route;

  /// How long the tab has to stay in front first.
  static const delay = Duration(milliseconds: 500);

  @override
  ConsumerState<AdSlot> createState() => _AdSlotState();
}

class _AdSlotState extends ConsumerState<AdSlot> {
  late final AppLifecycleListener _lifecycle;
  GoRouterDelegate? _router;
  Timer? _timer;

  /// The width to fill, once it is known.
  int? _width;
  bool _inFront = false;

  /// The room that is kept. It stays while the tab is covered, so that nothing
  /// moves when the user returns.
  Size? _room;
  LoadedBanner? _banner;

  /// Goes up with every change, which makes work still under way out of date.
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context).routerDelegate;
    if (router == _router) return;
    _router?.removeListener(_check);
    _router = router..addListener(_check);
  }

  @override
  void dispose() {
    _turn++;
    _timer?.cancel();
    _lifecycle.dispose();
    _router?.removeListener(_check);
    _drop();
    super.dispose();
  }

  void _measure(int width) {
    if (!mounted || width == _width) return;
    _width = width;
    _leave();
    setState(() => _room = null);
    _check();
  }

  /// Compares the screen with what this slot last knew.
  void _check() {
    if (!mounted) return;
    final app = WidgetsBinding.instance.lifecycleState;
    final visible =
        _width != null &&
        _router!.currentConfiguration.isNotEmpty &&
        _router!.state.matchedLocation == widget.route &&
        // Unknown until the first change.
        (app == null ||
            app == AppLifecycleState.resumed ||
            app == AppLifecycleState.inactive);
    if (visible == _inFront) return;
    if (visible) {
      _inFront = true;
      unawaited(_enter());
    } else {
      _leave();
    }
  }

  void _leave() {
    _inFront = false;
    _turn++;
    _timer?.cancel();
    if (_banner == null) return;
    setState(_drop);
  }

  /// The view leaves the screen before its ad is freed. In the background
  /// nothing is drawn, so waiting for that would keep the ad alive there.
  void _drop() {
    final banner = _banner;
    _banner = null;
    if (banner == null) return;
    final binding = WidgetsBinding.instance;
    if (!binding.framesEnabled) return banner.dispose();
    binding
      ..addPostFrameCallback((_) => banner.dispose())
      ..ensureVisualUpdate();
  }

  Future<void> _enter() async {
    final ads = ref.read(adServiceProvider);
    final turn = ++_turn;
    bool isWanted() => mounted && turn == _turn;

    final size = ads.isWorthTrying ? await ads.bannerSize(_width!) : null;
    if (!isWanted()) return;
    setState(() => _room = size);
    if (size == null) return;

    _timer = Timer(AdSlot.delay, () async {
      final banner = await ads.loadBanner(
        size,
        // Not on top of an open sheet or question.
        mayAsk: () => !_router!.canPop(),
        isWanted: isWanted,
      );
      if (!isWanted()) return banner?.dispose();
      setState(() {
        _banner = banner;
        if (banner == null) _room = null;
      });
      ref.invalidate(adChoicesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(0, maxContentWidth).toInt();
        if (width != _width) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _measure(width));
        }
        final room = _room;
        // Room appears at once with the tab, and closes softly without an ad.
        return AnimatedContainer(
          duration: room != null || MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          height: room == null ? 0 : room.height + Space.xl,
          alignment: Alignment.topCenter,
          child: _banner == null || room == null
              ? null
              : Semantics(
                  container: true,
                  label: AppLocalizations.of(context).advertisement,
                  child: SizedBox.fromSize(size: room, child: _banner!.view),
                ),
        );
      },
    );
  }
}
