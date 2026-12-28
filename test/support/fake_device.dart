import 'package:nizy_pdf/data/device/device.dart';

class FakeDevice implements Device {
  bool screenKeptOn = false;
  final shared = <String>[];

  @override
  Future<void> keepScreenOn(bool on) async => screenKeptOn = on;

  @override
  Future<void> shareText(String text) async => shared.add(text);
}
