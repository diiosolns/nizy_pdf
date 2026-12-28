import 'dart:convert';
import 'dart:typed_data';

/// The file is damaged or uses something the tools do not understand.
class PdfFormatException implements Exception {
  const PdfFormatException(this.message);

  /// For developers. Never holds content of the document.
  final String message;

  @override
  String toString() => 'PdfFormatException: $message';
}

// PDF values as Dart objects: null, bool, int, List, Map with the bare name as
// key, and the classes below.

typedef PdfDict = Map<String, Object?>;

/// A name such as `/Type`, without the slash and still escaped.
class PdfName {
  const PdfName(this.value);

  final String value;

  @override
  bool operator ==(Object other) => other is PdfName && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Points at a numbered object.
class PdfRef {
  const PdfRef(this.number);

  final int number;

  @override
  bool operator ==(Object other) => other is PdfRef && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

/// A number with a fraction, kept as written so that nothing is rounded.
class PdfReal {
  const PdfReal(this.text);

  final String text;
}

/// A string, kept as written, including its brackets.
class PdfString {
  const PdfString(this.raw);

  /// Plain text without brackets or backslashes.
  PdfString.ofText(String text) : raw = latin1.encode('($text)');

  final Uint8List raw;

  /// The bytes it stands for.
  Uint8List decode() {
    final out = BytesBuilder(copy: false);
    if (raw.first == 0x3c) {
      var high = -1;
      for (final byte in raw) {
        final digit = _hexDigit(byte);
        if (digit < 0) continue;
        if (high < 0) {
          high = digit;
        } else {
          out.addByte(high << 4 | digit);
          high = -1;
        }
      }
      if (high >= 0) out.addByte(high << 4);
      return out.takeBytes();
    }
    const escapes = {0x6e: 10, 0x72: 13, 0x74: 9, 0x62: 8, 0x66: 12};
    final end = raw.length - 1;
    for (var i = 1; i < end; i++) {
      if (raw[i] != 0x5c) {
        out.addByte(raw[i]);
        continue;
      }
      if (++i >= end) break;
      final byte = raw[i];
      if (_isOctal(byte)) {
        var value = byte - 0x30;
        for (var n = 0; n < 2 && i + 1 < end && _isOctal(raw[i + 1]); n++) {
          value = value * 8 + raw[++i] - 0x30;
        }
        out.addByte(value & 0xff);
      } else if (byte == 13) {
        // A line that goes on.
        if (i + 1 < end && raw[i + 1] == 10) i++;
      } else if (byte != 10) {
        out.addByte(escapes[byte] ?? byte);
      }
    }
    return out.takeBytes();
  }

  static bool _isOctal(int byte) => byte >= 0x30 && byte <= 0x37;
}

double pdfNumber(Object? value) => switch (value) {
  final int number => number.toDouble(),
  PdfReal(:final text) => double.tryParse(text) ?? 0,
  _ => 0,
};

int _hexDigit(int byte) => switch (byte) {
  >= 0x30 && <= 0x39 => byte - 0x30,
  >= 0x41 && <= 0x46 => byte - 0x37,
  >= 0x61 && <= 0x66 => byte - 0x57,
  _ => -1,
};

/// Reads PDF values from bytes.
class PdfParser {
  PdfParser(this.bytes, [this.position = 0]);

  /// Deeper nesting than this is an attack, not a document.
  static const _deepest = 200;

  final Uint8List bytes;
  int position;

  static bool _isSpace(int byte) =>
      byte == 32 || (byte >= 9 && byte <= 13 && byte != 11) || byte == 0;

  static bool _isDelimiter(int byte) => switch (byte) {
    0x28 || 0x29 || 0x3c || 0x3e || 0x5b || 0x5d || 0x2f || 0x25 => true,
    _ => false,
  };

  int get _byte => position < bytes.length
      ? bytes[position]
      : throw const PdfFormatException('unexpected end');

  void skipSpace() {
    while (position < bytes.length) {
      final byte = bytes[position];
      if (byte == 0x25) {
        while (position < bytes.length &&
            bytes[position] != 10 &&
            bytes[position] != 13) {
          position++;
        }
      } else if (_isSpace(byte)) {
        position++;
      } else {
        return;
      }
    }
  }

  /// The next run of plain characters, which may be empty.
  String token() {
    skipSpace();
    final start = position;
    while (position < bytes.length &&
        !_isSpace(bytes[position]) &&
        !_isDelimiter(bytes[position])) {
      position++;
    }
    return latin1.decode(Uint8List.sublistView(bytes, start, position));
  }

  void expect(String word) {
    if (token() != word) throw PdfFormatException('expected $word');
  }

  int integer() =>
      int.tryParse(token()) ??
      (throw const PdfFormatException('expected a number'));

  Object? value([int depth = 0]) {
    if (depth > _deepest) throw const PdfFormatException('nested too deeply');
    skipSpace();
    switch (_byte) {
      case 0x2f:
        position++;
        final start = position;
        while (position < bytes.length &&
            !_isSpace(bytes[position]) &&
            !_isDelimiter(bytes[position])) {
          position++;
        }
        return PdfName(
          latin1.decode(Uint8List.sublistView(bytes, start, position)),
        );
      case 0x28:
        return _literalString();
      case 0x5b:
        position++;
        final list = <Object?>[];
        while (true) {
          skipSpace();
          if (_byte == 0x5d) {
            position++;
            return list;
          }
          list.add(value(depth + 1));
        }
      case 0x3c:
        if (position + 1 < bytes.length && bytes[position + 1] == 0x3c) {
          position += 2;
          return _dictionary(depth);
        }
        final start = position;
        while (_byte != 0x3e) {
          position++;
        }
        position++;
        return PdfString(Uint8List.sublistView(bytes, start, position));
    }
    final word = token();
    switch (word) {
      case 'true':
        return true;
      case 'false':
        return false;
      case 'null':
        return null;
    }
    if (int.tryParse(word) case final number?) {
      return number >= 0 ? _reference(number) ?? number : number;
    }
    if (double.tryParse(word) != null) return PdfReal(word);
    throw const PdfFormatException('unknown value');
  }

  PdfDict _dictionary(int depth) {
    final dict = <String, Object?>{};
    while (true) {
      skipSpace();
      if (_byte == 0x3e) {
        position += 2;
        return dict;
      }
      final key = value(depth + 1);
      if (key is! PdfName) throw const PdfFormatException('expected a name');
      dict[key.value] = value(depth + 1);
    }
  }

  PdfString _literalString() {
    final start = position++;
    for (var open = 1; open > 0; position++) {
      switch (_byte) {
        case 0x5c:
          position++;
        case 0x28:
          open++;
        case 0x29:
          open--;
      }
    }
    return PdfString(Uint8List.sublistView(bytes, start, position));
  }

  /// Reads `0 R` after [number], or nothing.
  PdfRef? _reference(int number) {
    final before = position;
    if (int.tryParse(token()) != null && token() == 'R') return PdfRef(number);
    position = before;
    return null;
  }
}

/// Writes one PDF value.
void writePdfValue(BytesBuilder out, Object? value) {
  void text(String text) => out.add(latin1.encode(text));
  switch (value) {
    case null:
      text('null');
    case bool() || int():
      text('$value');
    case double():
      text(formatPdfNumber(value));
    case PdfReal():
      text(value.text);
    case PdfName():
      text('/${value.value}');
    case PdfRef():
      text('${value.number} 0 R');
    case PdfString():
      out.add(value.raw);
    case List<Object?>():
      text('[');
      for (final (index, item) in value.indexed) {
        if (index > 0) text(' ');
        writePdfValue(out, item);
      }
      text(']');
    case PdfDict():
      text('<<');
      for (final MapEntry(:key, value: item) in value.entries) {
        if (item == null) continue;
        text('/$key ');
        writePdfValue(out, item);
      }
      text('>>');
    default:
      throw ArgumentError('not a PDF value: ${value.runtimeType}');
  }
}

/// Without an exponent, which PDF does not know.
String formatPdfNumber(double value) {
  final text = value.toStringAsFixed(4);
  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}
