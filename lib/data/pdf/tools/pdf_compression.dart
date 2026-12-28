import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'jpeg.dart';
import 'pdf_assembly.dart';
import 'pdf_filters.dart';
import 'pdf_objects.dart';
import 'pdf_source_file.dart';
import 'pdf_writer.dart';

/// Decodes a picture to at most the given longer side. Pixels are RGBA.
typedef DecodePicture = Future<Pixels?> Function(Uint8List data, int longSide);
typedef Pixels = ({int width, int height, Uint8List rgba});

enum PdfQuality {
  /// Packs the file better and touches no picture.
  keep(null, 0),

  /// Clear on screen and in normal prints.
  balanced(150, 75),
  smallest(96, 55);

  const PdfQuality(this.dotsPerInch, this.jpegQuality);

  final int? dotsPerInch;
  final int jpegQuality;
}

/// Makes the streams of one document smaller while it is copied.
class PdfCompressor {
  PdfCompressor(PdfSourceFile source, this.quality, this._decode)
    : _source = source,
      _longSide = _pictureLimit(source, quality);

  /// Smaller pictures gain too little.
  static const _smallest = 8 * 1024;

  /// Unpacked pictures above this could use up a phone's memory.
  static const _mostPixels = 40 * 1000 * 1000;

  final PdfSourceFile _source;
  final PdfQuality quality;
  final DecodePicture _decode;
  final int? _longSide;

  /// A picture that fills the largest page needs no more pixels than this.
  static int? _pictureLimit(PdfSourceFile source, PdfQuality quality) {
    final density = quality.dotsPerInch;
    if (density == null) return null;
    final longest = source.pages
        .map((page) => page.longSide(source.resolve))
        .fold(0.0, max);
    return (longest.clamp(400, 5000) / 72 * density).round();
  }

  Future<ChangedStream?> change(PdfStream stream, PdfDict dict) async {
    final isPicture = stream.dict['Subtype'] == const PdfName('Image');
    if (isPicture && _longSide != null && stream.length > _smallest) {
      final smaller = await _picture(stream, dict, _longSide);
      if (smaller != null) return smaller;
    }
    return _repacked(stream, dict);
  }

  /// The same data with better packing.
  ChangedStream? _repacked(PdfStream stream, PdfDict dict) {
    if (stream.length > 64 << 20) return null;
    final filters = filtersOf(stream.dict);
    final plain = filters.isEmpty;
    final wasteful = filters.length > 1 && filters.first.startsWith('A');
    if (!plain &&
        !wasteful &&
        !filters.every((name) => name == 'FlateDecode')) {
      return null;
    }
    // A predictor has already prepared the data for packing.
    if (filterParameters(stream.dict, 0).isNotEmpty) return null;
    final undone = undoFilters(stream);
    if (undone == null) return null;
    final (:data, :left) = undone;
    final values = {...dict}
      ..remove('Filter')
      ..remove('DecodeParms');
    if (left.isNotEmpty) {
      final parameters = dict['DecodeParms'];
      final kept = parameters is List<Object?>
          ? parameters.sublist(
              min(parameters.length, filters.length - left.length),
            )
          : const <Object?>[];
      return (
        dict: {
          ...values,
          'Filter': [for (final name in left) PdfName(name)],
          if (kept.isNotEmpty) 'DecodeParms': kept,
        },
        data: data,
      );
    }
    final packed = PdfWriter.deflate(data);
    if (packed.length >= stream.length) return null;
    return (
      dict: {...values, 'Filter': const PdfName('FlateDecode')},
      data: packed,
    );
  }

  Future<ChangedStream?> _picture(
    PdfStream stream,
    PdfDict dict,
    int longSide,
  ) async {
    final values = {
      for (final key in [
        'Width', 'Height', 'BitsPerComponent', 'ColorSpace', 'ImageMask', //
        'Mask', 'Decode', 'SMask',
      ])
        key: _source.resolve(stream.dict[key]),
    };
    final width = values['Width'];
    final height = values['Height'];
    if (width is! int || height is! int || width < 1 || height < 1) return null;
    if (width * height > _mostPixels) return null;
    final channels = _channels(values['ColorSpace']);
    if (channels == null ||
        values['BitsPerComponent'] != 8 ||
        values['ImageMask'] == true ||
        values['Decode'] != null ||
        // Picks out colours by their exact value.
        values['Mask'] is List<Object?>) {
      return null;
    }
    // Edges already mixed with a background need the exact size.
    if (values['SMask'] case PdfStream(:final dict)
        when dict['Matte'] != null) {
      return null;
    }

    final undone = undoFilters(stream);
    if (undone == null) return null;
    final (:data, :left) = undone;
    final Pixels? pixels;
    final fromJpeg = left.length == 1 && left.single == 'DCTDecode';
    if (fromJpeg) {
      final info = JpegInfo.read(data);
      if (info == null || info.components != channels) return null;
      pixels = await _decode(info.bare, longSide);
    } else if (left.isEmpty && data.length >= width * height * channels) {
      pixels = shrinkPixels(data, width, height, channels, longSide);
    } else {
      return null;
    }
    if (pixels == null) return null;

    final jpeg = encodeJpeg(pixels, quality.jpegQuality);
    // Drawings and screenshots without loss are worth keeping unless the
    // difference is large.
    final limit = fromJpeg ? stream.length * 0.9 : stream.length * 0.5;
    if (jpeg.length > limit) return null;
    return (
      dict: {
        ...dict,
        'Width': pixels.width,
        'Height': pixels.height,
        'Filter': const PdfName('DCTDecode'),
        'DecodeParms': null,
        // The encoder always writes colour.
        if (channels == 1) 'ColorSpace': const PdfName('DeviceRGB'),
      },
      data: jpeg,
    );
  }

  /// 1 for grey, 3 for red, green and blue, null for anything else.
  int? _channels(Object? space) => switch (space) {
    PdfName(value: 'DeviceGray' || 'G') => 1,
    PdfName(value: 'DeviceRGB' || 'RGB') => 3,
    [PdfName(value: 'CalGray'), ...] => 1,
    [PdfName(value: 'CalRGB'), ...] => 3,
    [PdfName(value: 'ICCBased'), final profile, ...] => switch (_source.resolve(
      profile,
    )) {
      PdfStream(:final dict) when dict['N'] == 1 || dict['N'] == 3 =>
        dict['N']! as int,
      _ => null,
    },
    _ => null,
  };
}

Uint8List encodeJpeg(Pixels pixels, int quality) => img.encodeJpg(
  img.Image.fromBytes(
    width: pixels.width,
    height: pixels.height,
    bytes: pixels.rgba.buffer,
    bytesOffset: pixels.rgba.offsetInBytes,
    numChannels: 4,
  ),
  quality: quality,
);

/// Averages blocks of pixels down to [longSide], and writes RGBA.
Pixels shrinkPixels(
  Uint8List data,
  int width,
  int height,
  int channels,
  int longSide,
) {
  final scale = min(1.0, longSide / max(width, height));
  final newWidth = max(1, (width * scale).round());
  final newHeight = max(1, (height * scale).round());
  final out = Uint8List(newWidth * newHeight * 4);
  var to = 0;
  for (var y = 0; y < newHeight; y++) {
    final top = y * height ~/ newHeight;
    final bottom = max(top + 1, (y + 1) * height ~/ newHeight);
    for (var x = 0; x < newWidth; x++) {
      final left = x * width ~/ newWidth;
      final right = max(left + 1, (x + 1) * width ~/ newWidth);
      final count = (bottom - top) * (right - left);
      for (var channel = 0; channel < channels; channel++) {
        var sum = 0;
        for (var row = top; row < bottom; row++) {
          var at = (row * width + left) * channels + channel;
          for (var column = left; column < right; column++) {
            sum += data[at];
            at += channels;
          }
        }
        out[to + channel] = sum ~/ count;
      }
      if (channels == 1) out[to + 1] = out[to + 2] = out[to];
      out[to + 3] = 255;
      to += 4;
    }
  }
  return (width: newWidth, height: newHeight, rgba: out);
}
