import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The four tabs.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final iconBrightness = scheme.brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;

    return PopScope(
      // On Android, Back returns to Home first and leaves the app from there.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: iconBrightness,
          statusBarBrightness: scheme.brightness,
          systemNavigationBarColor: scheme.surfaceContainer,
          systemNavigationBarIconBrightness: iconBrightness,
        ),
        child: Scaffold(
          body: shell,
          bottomNavigationBar: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (index) => shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              ),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  label: l10n.tabHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.star_outline_rounded),
                  label: l10n.tabFavourites,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.build_outlined),
                  label: l10n.tabTools,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.tune_rounded),
                  label: l10n.tabSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
