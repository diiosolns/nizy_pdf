import 'dart:io';
import 'dart:typed_data';

import 'jpeg.dart';
import 'pdf_compression.dart';
import 'pdf_objects.dart';
import 'pdf_writer.dart';

enum ImagePageSize {
  /// Each page has the shape of its picture.
  image(null),
  a4((595.28, 841.89)),
  letter((612, 792));

  const ImagePageSize(this.points);

  /// Width and height, upright.
  final (double, double)? points;
}

enum ImagePageOrientation { automatic, portrait, landscape }

/// A picture that could not be read.
class UnreadableImage implements Exception {
  const UnreadableImage(this.index);

  /// Counted from 0.
  final int index;
}

const _margin = 18.0;

/// Pictures that have to be stored again get at most this many pixels on the
/// longer side: 300 dots per inch on A4.
const _longSide = 3508;

/// Writes one page for every picture in [images], in that order.
Future<void> writeImagesPdf({
  required List<String> images,
  required String target,
  required ImagePageSize size,
  required ImagePageOrientation orientation,
  required DecodePicture decode,
  void Function(double done)? onProgress,
}) async {
  final writer = PdfWriter(target);
  try {
    final tree = writer.reserve();
    final pages = <PdfRef>[];
    for (final (index, path) in images.indexed) {
      final picture = await _addPicture(
        writer,
        File(path).readAsBytesSync(),
        decode,
      );
      if (picture == null) throw UnreadableImage(index);
      pages.add(_addPage(writer, tree, picture, size, orientation));
      onProgress?.call((index + 1) / images.length);
    }
    writer.set(tree, {
      'Type': const PdfName('Pages'),
      'Kids': pages,
      'Count': pages.length,
    });
    final root = writer.add({'Type': const PdfName('Catalog'), 'Pages': tree});
    writer.finish(root: root);
  } catch (_) {
    writer.abandon();
    rethrow;
  }
}

typedef _Picture = ({
  PdfRef ref,
  int width,
  int height,
  int turn,
  bool mirrored,
});

Future<_Picture?> _addPicture(
  PdfWriter writer,
  Uint8List data,
  DecodePicture decode,
) async {
  PdfDict describe(int width, int height, Object space) => {
    'Type': const PdfName('XObject'),
    'Subtype': const PdfName('Image'),
    'Width': width,
    'Height': height,
    'ColorSpace': space,
    'BitsPerComponent': 8,
  };

  // A photo goes in as it is, so it loses nothing.
  final jpeg = JpegInfo.read(data);
  if (jpeg != null && (jpeg.components == 1 || jpeg.components == 3)) {
    final plain = PdfName(jpeg.components == 1 ? 'DeviceGray' : 'DeviceRGB');
    final profile = jpeg.profile;
    final space = profile == null
        ? plain
        : [
            const PdfName('ICCBased'),
            writer.addCompressed({
              'N': jpeg.components,
              'Alternate': plain,
            }, profile),
          ];
    final ref = writer.addStream({
      ...describe(jpeg.width, jpeg.height, space),
      'Filter': const PdfName('DCTDecode'),
    }, jpeg.bare);
    return (
      ref: ref,
      width: jpeg.width,
      height: jpeg.height,
      turn: jpeg.turn,
      mirrored: jpeg.mirrored,
    );
  }

  final pixels = await decode(data, _longSide);
  if (pixels == null) return null;
  final (:width, :height, :rgba) = pixels;
  final rgb = Uint8List(width * height * 3);
  for (var from = 0, to = 0; from < rgba.length; from += 4) {
    rgb[to++] = rgba[from];
    rgb[to++] = rgba[from + 1];
    rgb[to++] = rgba[from + 2];
  }
  final values = describe(width, height, const PdfName('DeviceRGB'));
  // Drawings and screenshots are often smaller without loss.
  final exact = PdfWriter.deflate(rgb);
  final lossy = encodeJpeg(pixels, 90);
  final ref = exact.length <= lossy.length
      ? writer.addStream({
          ...values,
          'Filter': const PdfName('FlateDecode'),
        }, exact)
      : writer.addStream({
          ...values,
          'Filter': const PdfName('DCTDecode'),
        }, lossy);
  return (ref: ref, width: width, height: height, turn: 0, mirrored: false);
}

PdfRef _addPage(
  PdfWriter writer,
  PdfRef tree,
  _Picture picture,
  ImagePageSize size,
  ImagePageOrientation orientation,
) {
  final sideways = picture.turn.isOdd;
  final width = (sideways ? picture.height : picture.width).toDouble();
  final height = (sideways ? picture.width : picture.height).toDouble();
  final double pageWidth;
  final double pageHeight;
  var margin = _margin;
  if (size.points case (final short, final long)?) {
    final landscape = switch (orientation) {
      ImagePageOrientation.automatic => width > height,
      ImagePageOrientation.portrait => false,
      ImagePageOrientation.landscape => true,
    };
    (pageWidth, pageHeight) = landscape ? (long, short) : (short, long);
  } else {
    // As long as an A4 page, so that all pages look alike in a reader.
    final scale = 841.89 / (width > height ? width : height);
    (pageWidth, pageHeight) = (width * scale, height * scale);
    margin = 0;
  }
  final across = (pageWidth - 2 * margin) / width;
  final up = (pageHeight - 2 * margin) / height;
  final scale = across < up ? across : up;
  final drawnWidth = width * scale;
  final drawnHeight = height * scale;
  final left = (pageWidth - drawnWidth) / 2;
  final bottom = (pageHeight - drawnHeight) / 2;

  // A picture fills the square from 0 to 1. Mirror and turn that square, then
  // stretch it over its place on the page.
  final mirror = picture.mirrored ? '-1 0 0 1 1 0 cm ' : '';
  final turn = switch (picture.turn) {
    1 => '0 -1 1 0 0 1 cm ',
    2 => '-1 0 0 -1 1 1 cm ',
    3 => '0 1 -1 0 1 0 cm ',
    _ => '',
  };
  final place = [drawnWidth, 0.0, 0.0, drawnHeight, left, bottom];
  final content =
      'q ${place.map(formatPdfNumber).join(' ')} cm $turn$mirror/Im0 Do Q';
  return writer.add({
    'Type': const PdfName('Page'),
    'Parent': tree,
    'MediaBox': [0, 0, pageWidth, pageHeight],
    'Resources': {
      'XObject': {'Im0': picture.ref},
    },
    'Contents': writer.addCompressed(const {}, content.codeUnits),
  });
}
