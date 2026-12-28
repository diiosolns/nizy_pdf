import 'dart:typed_data';

/// What a JPEG says about itself, without decoding the picture.
class JpegInfo {
  const JpegInfo({
    required this.width,
    required this.height,
    required this.components,
    required this.turn,
    required this.mirrored,
    required this.profile,
    required this.bare,
  });

  final int width;
  final int height;

  /// 1 for grey, 3 for colour.
  final int components;

  /// Quarter turns to the right that a viewer should apply.
  final int turn;

  /// A viewer should mirror it from left to right before turning.
  final bool mirrored;

  /// ICC colour profile.
  final Uint8List? profile;

  /// The same picture without camera data, such as the place it was taken,
  /// and without turning and colour profile, which PDF readers ignore there.
  final Uint8List bare;

  /// Returns null for anything that is not a common JPEG.
  static JpegInfo? read(Uint8List data) {
    if (data.length < 4 || data[0] != 0xff || data[1] != 0xd8) return null;
    final view = ByteData.sublistView(data);
    final bare = BytesBuilder()..add(const [0xff, 0xd8]);
    final profile = BytesBuilder();
    var orientation = 1;
    (int, int, int)? frame;
    var at = 2;
    while (at + 4 <= data.length) {
      if (data[at] != 0xff) return null;
      final marker = data[at + 1];
      if (marker == 0xff) {
        at++;
        continue;
      }
      final end = at + 2 + view.getUint16(at + 2);
      if (end > data.length || end < at + 4) return null;
      final body = Uint8List.sublistView(data, at + 4, end);
      switch (marker) {
        // Baseline, extended and progressive.
        case 0xc0 || 0xc1 || 0xc2:
          if (body.length < 6 || body[0] != 8) return null;
          frame = (view.getUint16(at + 5), view.getUint16(at + 7), body[5]);
        case 0xc3 || 0xc5 || 0xc6 || 0xc7 || >= 0xc9 && <= 0xcb:
        case >= 0xcd && <= 0xcf:
          return null;
        case 0xe1:
          orientation = _orientation(body) ?? orientation;
        case 0xe2:
          if (_startsWith(body, 'ICC_PROFILE\x00') && body.length > 14) {
            profile.add(Uint8List.sublistView(body, 14));
          }
      }
      // Comments and application data, except the colour note of APP14.
      final dropped =
          marker == 0xfe || marker >= 0xe1 && marker <= 0xef && marker != 0xee;
      if (!dropped) bare.add(Uint8List.sublistView(data, at, end));
      at = end;
      if (marker != 0xda) continue;
      if (frame == null) return null;
      bare.add(Uint8List.sublistView(data, at));
      final (height, width, components) = frame;
      if (width == 0 || height == 0) return null;
      // Mirrored ones are 2, 4, 5 and 7.
      final (turn, mirrored) = switch (orientation) {
        2 => (0, true),
        3 => (2, false),
        4 => (2, true),
        5 => (3, true),
        6 => (1, false),
        7 => (1, true),
        8 => (3, false),
        _ => (0, false),
      };
      return JpegInfo(
        width: width,
        height: height,
        components: components,
        turn: turn,
        mirrored: mirrored,
        profile: profile.isEmpty ? null : profile.takeBytes(),
        bare: bare.takeBytes(),
      );
    }
    return null;
  }

  static bool _startsWith(Uint8List data, String text) {
    if (data.length < text.length) return false;
    for (var i = 0; i < text.length; i++) {
      if (data[i] != text.codeUnitAt(i)) return false;
    }
    return true;
  }

  static int? _orientation(Uint8List body) {
    if (!_startsWith(body, 'Exif\x00\x00') || body.length < 14) return null;
    final tiff = ByteData.sublistView(body, 6);
    final endian = tiff.getUint8(0) == 0x49 ? Endian.little : Endian.big;
    final start = tiff.getUint32(4, endian);
    if (start + 2 > tiff.lengthInBytes) return null;
    final count = tiff.getUint16(start, endian);
    for (var i = 0; i < count; i++) {
      final entry = start + 2 + i * 12;
      if (entry + 12 > tiff.lengthInBytes) return null;
      if (tiff.getUint16(entry, endian) == 0x0112) {
        return tiff.getUint16(entry + 8, endian);
      }
    }
    return null;
  }
}
