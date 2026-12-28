import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/settings_repository.dart';

/// Small things only the phone itself can do.
abstract interface class Device {
  /// Stops the screen from switching off by itself while the app is in front.
  Future<void> keepScreenOn(bool on);

  /// Shows the system's share sheet with a text.
  Future<void> shareText(String text);
}

/// Talks to `DeviceControls.kt` and `DeviceControls.swift`.
class PlatformDevice implements Device {
  const PlatformDevice();

  static const _channel = MethodChannel('nizy_pdf/device');

  @override
  Future<void> keepScreenOn(bool on) =>
      _channel.invokeMethod('keepScreenOn', {'on': on});

  @override
  Future<void> shareText(String text) =>
      _channel.invokeMethod('shareText', {'text': text});
}

final deviceProvider = Provider<Device>((ref) => const PlatformDevice());

/// Watched by every open reader. One provider for all of them, so that going
/// from one document straight to another does not let the screen switch off.
final readingScreenProvider = Provider.autoDispose<void>((ref) {
  if (!ref.watch(keepScreenOnProvider)) return;
  final device = ref.watch(deviceProvider)..keepScreenOn(true);
  ref.onDispose(() => device.keepScreenOn(false));
});
