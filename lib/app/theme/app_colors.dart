import 'package:material_ui/material_ui.dart';

/// The palette. Every text and icon pair is checked in test/app/theme_test.dart.
abstract final class Palette {
  static const blue = Color(0xFF2563EB);
  static const blueDeep = Color(0xFF1D4ED8);
  static const blueLight = Color(0xFF93B9FD);
  static const blueTint = Color(0xFFE8EFFD);
  static const blueShade = Color(0xFF24386A);
  static const navy = Color(0xFF0F172A);
  static const navyRaised = Color(0xFF1E293B);
  static const red = Color(0xFFEF4444);
  static const redDeep = Color(0xFFB91C1C);
  static const redLight = Color(0xFFFCA5A5);
  static const cloud = Color(0xFFF8FAFC);
  static const mist = Color(0xFFE2E8F0);
  static const slate = Color(0xFF64748B);
  static const slateLight = Color(0xFFA3B1C6);
  static const slateLine = Color(0xFF334155);
  static const snow = Color(0xFFF1F5F9);
  static const greenDeep = Color(0xFF166534);
  static const greenLight = Color(0xFFDCFCE7);
  static const white = Color(0xFFFFFFFF);
}

const lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Palette.blue,
  onPrimary: Palette.white,
  primaryContainer: Palette.blueTint,
  onPrimaryContainer: Palette.blueDeep,
  secondary: Palette.blue,
  onSecondary: Palette.white,
  secondaryContainer: Palette.blueTint,
  onSecondaryContainer: Palette.blueDeep,
  error: Palette.redDeep,
  onError: Palette.white,
  surface: Palette.cloud,
  onSurface: Palette.navy,
  onSurfaceVariant: Palette.slate,
  surfaceContainerLowest: Palette.white,
  surfaceContainerLow: Palette.white,
  surfaceContainer: Palette.white,
  surfaceContainerHigh: Palette.white,
  surfaceContainerHighest: Palette.mist,
  outline: Palette.slate,
  outlineVariant: Palette.mist,
  surfaceTint: Color(0x00000000),
);

const darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Palette.blueLight,
  onPrimary: Palette.navy,
  primaryContainer: Palette.blueShade,
  onPrimaryContainer: Palette.blueLight,
  secondary: Palette.blueLight,
  onSecondary: Palette.navy,
  secondaryContainer: Palette.blueShade,
  onSecondaryContainer: Palette.blueLight,
  error: Palette.redLight,
  onError: Palette.navy,
  surface: Palette.navy,
  onSurface: Palette.snow,
  onSurfaceVariant: Palette.slateLight,
  surfaceContainerLowest: Palette.navy,
  surfaceContainerLow: Palette.navyRaised,
  surfaceContainer: Palette.navyRaised,
  surfaceContainerHigh: Palette.navyRaised,
  surfaceContainerHighest: Palette.slateLine,
  outline: Palette.slateLight,
  outlineVariant: Palette.slateLine,
  surfaceTint: Color(0x00000000),
);
