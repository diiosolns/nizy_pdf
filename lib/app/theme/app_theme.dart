import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Spacing on a 4-point grid.
abstract final class Space {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Corners {
  static const button = 14.0;
  static const card = 16.0;
}

/// Content stops growing here, so rows stay readable on tablets.
const maxContentWidth = 720.0;

/// From this width a screen may use two columns.
const wideLayoutWidth = 840.0;

ThemeData buildTheme(ColorScheme scheme) {
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
  );
  final heading = scheme.onSurface;
  final secondary = scheme.onSurfaceVariant;
  final text = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium!.copyWith(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: heading,
    ),
    titleLarge: base.textTheme.titleLarge!.copyWith(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: heading,
    ),
    titleMedium: base.textTheme.titleMedium!.copyWith(
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: heading,
    ),
    titleSmall: base.textTheme.titleSmall!.copyWith(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: heading,
    ),
    bodyLarge: base.textTheme.bodyLarge!.copyWith(
      fontSize: 16,
      height: 1.5,
      letterSpacing: 0,
      color: heading,
    ),
    bodySmall: base.textTheme.bodySmall!.copyWith(
      fontSize: 13,
      height: 1.35,
      letterSpacing: 0,
      color: secondary,
    ),
    labelMedium: base.textTheme.labelMedium!.copyWith(
      fontSize: 13,
      height: 1.35,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: secondary,
    ),
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(Corners.button),
  );
  final buttonText = text.titleSmall;

  return base.copyWith(
    textTheme: text,
    filledButtonTheme: FilledButtonThemeData(
      // The brand blue in both themes. White on it has a contrast of 5.17.
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurface.withValues(alpha: 0.12)
              : Palette.blue,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant
              : Palette.white,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? scheme.onSurfaceVariant
              : Palette.white,
        ),
        overlayColor: WidgetStatePropertyAll(
          Palette.white.withValues(alpha: 0.12),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
        shape: WidgetStatePropertyAll(buttonShape),
        textStyle: WidgetStatePropertyAll(buttonText),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onPrimaryContainer,
        backgroundColor: scheme.surfaceContainer,
        side: BorderSide(color: scheme.outlineVariant),
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size.square(48)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      foregroundColor: heading,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainer,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : secondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onPrimaryContainer : secondary,
        );
      }),
    ),
  );
}

/// The phone's own bars above and below an app with a bar at the bottom.
SystemUiOverlayStyle systemBarsFor(ColorScheme scheme) {
  final icons = scheme.brightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: scheme.brightness,
    systemNavigationBarColor: scheme.surfaceContainer,
    systemNavigationBarIconBrightness: icons,
  );
}

final lightTheme = buildTheme(lightScheme);
final darkTheme = buildTheme(darkScheme);
