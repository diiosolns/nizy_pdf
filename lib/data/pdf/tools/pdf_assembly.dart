import 'dart:async';
import 'dart:collection';
import 'dart:typed_data';

import 'pdf_filters.dart';
import 'pdf_objects.dart';
import 'pdf_source_file.dart';
import 'pdf_writer.dart';

/// One page of the new document.
class PageChoice {
  const PageChoice(this.source, this.page, {this.turns = 0});

  /// Which source file, counted from 0.
  final int source;

  /// Counted from 1.
  final int page;

  /// Quarter turns to the right, added to the page's own.
  final int turns;
}

/// Replaces a stream while it is copied. The dictionary already belongs to the
/// new document. Null keeps the stream as it is.
typedef StreamChange = Future<ChangedStream?> Function(
  PdfStream stream,
  PdfDict dict,
);
typedef ChangedStream = ({PdfDict dict, Uint8List data});

/// Builds [target] from pages of [sources].
///
/// Only what the chosen pages use is copied. That keeps shared fonts and
/// pictures single, and a page that is left out is really gone: its text is
/// not in the new file, nor are its links, outline entries and form fields.
///
/// With [whole], every page of the only source is kept, and with it everything
/// else in the document.
Future<void> assemblePdf({
  required List<PdfSourceFile> sources,
  required List<PageChoice> pages,
  required String target,
  bool whole = false,
  StreamChange? changeStream,
  void Function(double done)? onProgress,
}) async {
  final writer = PdfWriter(target);
  try {
    final tree = writer.reserve();
    final copies = [
      for (final source in sources) _Copy(source, writer, whole: whole),
    ];
    final kids = <PdfRef>[];
    for (final choice in pages) {
      final ref = writer.reserve();
      copies[choice.source].keepPage(choice, ref);
      kids.add(ref);
    }
    final used = [
      for (final copy in copies)
        if (copy.isUsed) copy,
    ];
    for (final copy in used) {
      copy.writePages(tree);
    }
    final rootRef = writer.reserve();
    final root = <String, Object?>{
      'Type': const PdfName('Catalog'),
      'Pages': tree,
      ...whole ? used.single.wholeRoot() : _partialRoot(used, writer),
    };
    final total = used.fold(0, (sum, copy) => sum + copy.source.objectCount);
    var done = 0;
    for (final copy in used) {
      await copy.finish(changeStream, () => onProgress?.call(++done / total));
    }
    writer
      ..set(tree, {
        'Type': const PdfName('Pages'),
        'Kids': kids,
        'Count': kids.length,
      })
      ..set(rootRef, root);
    // The title and author belong to one document, not to a merged one.
    final info = sources.length == 1 ? await used.single.info() : null;
    writer.finish(root: rootRef, info: info);
  } catch (_) {
    writer.abandon();
    rethrow;
  }
}

PdfDict _partialRoot(List<_Copy> copies, PdfWriter writer) => {
  if (copies.length == 1)
    for (final key in ['Lang', 'ViewerPreferences', 'OutputIntents'])
      key: copies.single.copyRootValue(key),
  'Outlines': _writeOutline([
    for (final copy in copies) ...copy.outline(),
  ], writer),
  'AcroForm': _mergeForms(copies, writer),
  'OCProperties': _mergeLayers(copies),
};

// Outline

class _OutlineEntry {
  const _OutlineEntry(this.values, this.children);

  final PdfDict values;
  final List<_OutlineEntry> children;

  int get size =>
      children.fold(children.length, (sum, child) => sum + child.size);
}

PdfRef? _writeOutline(List<_OutlineEntry> entries, PdfWriter writer) {
  if (entries.isEmpty) return null;
  PdfDict family(List<_OutlineEntry> children, PdfRef parent) {
    if (children.isEmpty) return const {};
    final refs = [for (final _ in children) writer.reserve()];
    for (final (index, child) in children.indexed) {
      writer.set(refs[index], {
        ...child.values,
        'Parent': parent,
        if (index > 0) 'Prev': refs[index - 1],
        if (index + 1 < refs.length) 'Next': refs[index + 1],
        ...family(child.children, refs[index]),
        // Closed, whatever it was before.
        if (child.children.isNotEmpty) 'Count': -child.size,
      });
    }
    return {'First': refs.first, 'Last': refs.last};
  }

  final root = writer.reserve();
  writer.set(root, {
    'Type': const PdfName('Outlines'),
    ...family(entries, root),
    'Count': entries.length,
  });
  return root;
}

// Forms

PdfDict? _mergeForms(List<_Copy> copies, PdfWriter writer) {
  final fields = <Object?>[];
  PdfDict? form;
  for (final (index, copy) in copies.indexed) {
    final (:values, fields: kept) = copy.form();
    if (kept.isEmpty) continue;
    if (form == null) {
      form = values;
      fields.addAll(kept);
      continue;
    }
    // Fields of the same name share their value, so those of the next file
    // move below a name of their own.
    final parent = writer.reserve();
    copy.adoptFields(kept, parent);
    writer.set(parent, {
      'T': PdfString.ofText('file${index + 1}'),
      'Kids': kept,
    });
    fields.add(parent);
  }
  return form == null ? null : {...form, 'Fields': fields};
}

// Layers

/// Keeps hidden layers hidden.
PdfDict? _mergeLayers(List<_Copy> copies) {
  final layers = <Object?>[];
  final hidden = <Object?>[];
  final automatic = <Object?>[];
  PdfDict? first;
  for (final copy in copies) {
    final all = copy.copyRootValue('OCProperties');
    if (all is! PdfDict) continue;
    first ??= all;
    final view = all['D'];
    layers.addAll(_listIn(all, 'OCGs'));
    if (view is! PdfDict) continue;
    hidden.addAll(_listIn(view, 'OFF'));
    automatic.addAll(_listIn(view, 'AS'));
  }
  if (copies.length == 1 || first == null) return first;
  return {
    'OCGs': layers,
    'D': {'OFF': hidden, 'AS': automatic},
  };
}

List<Object?> _listIn(PdfDict dict, String key) => switch (dict[key]) {
  final List<Object?> list => list,
  _ => const [],
};

/// Copies objects of one source into the new document under new numbers.
class _Copy {
  _Copy(this.source, this.writer, {required this.whole});

  final PdfSourceFile source;
  final PdfWriter writer;
  final bool whole;

  /// Kept pages by their number in the source.
  final _pages = <int, PdfRef>{};
  final _choices = <(PdfSourcePage, PageChoice, PdfRef)>[];
  final _numbers = <int, PdfRef>{};
  final _waiting = Queue<int>();
  late final _pageNumbers = {for (final page in source.pages) page.number};

  /// Form parts that show on a kept page.
  final _shown = <int>{};

  /// Dictionaries that replace the ones in the source.
  final _replaced = <int, PdfDict>{};

  late final Map<String, Object?> _destinations = _readDestinations();

  bool get isUsed => _choices.isNotEmpty;

  void keepPage(PageChoice choice, PdfRef ref) {
    final page = source.pages[choice.page - 1];
    // The same page twice in one document gets one target for links.
    _pages.putIfAbsent(page.number, () => ref);
    _choices.add((page, choice, ref));
  }

  /// Without [whole], these would keep content of other pages alive.
  static const _droppedFromPages = ['B', 'StructParents'];

  void writePages(PdfRef tree) {
    for (final (page, choice, ref) in _choices) {
      final values = {...page.dict}..remove('Parent');
      if (!whole) {
        _droppedFromPages.forEach(values.remove);
        values['Annots'] = _annotations(values['Annots']);
        values['Resources'] = _usedResources(values);
      }
      writer.set(ref, {
        ...copyValue(values)! as PdfDict,
        'Parent': tree,
        'Rotate': (page.rotation + choice.turns * 90) % 360,
      });
    }
  }

  /// Many programs give all pages one list of pictures and fonts. Only those
  /// that the page names in its content are kept, so that a picture from a
  /// page that is left out does not stay in the file.
  Object? _usedResources(PdfDict page) {
    final original = page['Resources'];
    final resources = source.resolve(original);
    if (resources is! PdfDict) return original;
    final pictures = source.resolve(resources['XObject']);
    final fonts = source.resolve(resources['Font']);
    // Old forms and drawn fonts may use the list of the page they are on.
    for (final item in pictures is PdfDict ? pictures.values : const []) {
      final value = source.resolve(item);
      if (value is PdfStream &&
          value.dict['Subtype'] == const PdfName('Form') &&
          value.dict['Resources'] == null) {
        return original;
      }
    }
    for (final item in fonts is PdfDict ? fonts.values : const []) {
      final value = source.resolve(item);
      if (value is PdfDict && value['Subtype'] == const PdfName('Type3')) {
        return original;
      }
    }
    final names = _namesInContent(page['Contents']);
    if (names == null) return original;
    PdfDict used(PdfDict all) => {
      for (final MapEntry(:key, :value) in all.entries)
        // An escaped name can be written in more than one way.
        if (names.contains(key) || key.contains('#')) key: value,
    };
    return {
      ...resources,
      if (pictures is PdfDict) 'XObject': used(pictures),
      if (fonts is PdfDict) 'Font': used(fonts),
    };
  }

  /// Every name in the page's content, or null when it cannot be read.
  Set<String>? _namesInContent(Object? contents) {
    final value = source.resolve(contents);
    final names = <String>{};
    for (final part in value is List<Object?> ? value : [value]) {
      final stream = source.resolve(part);
      if (stream == null) continue;
      if (stream is! PdfStream) return null;
      final content = undoFilters(stream);
      if (content == null || content.left.isNotEmpty) return null;
      final text = String.fromCharCodes(content.data);
      for (final match in _name.allMatches(text)) {
        final name = match[1]!;
        if (name.contains('#')) return null;
        names.add(name);
      }
    }
    return names;
  }

  static final _name = RegExp(r'/([^\s()<>\[\]{}/%\x00]+)');

  /// Links by name are turned into links by page, because the list of names is
  /// not copied. Links to pages that are gone lose their target.
  List<Object?>? _annotations(Object? value) {
    final list = source.resolve(value);
    if (list is! List<Object?>) return null;
    final kept = <Object?>[];
    for (final item in list) {
      final annotation = source.resolve(item);
      if (annotation is! PdfDict) continue;
      if (item is PdfRef) _shown.add(item.number);
      final changed = _withPageLinks(annotation);
      if (item is PdfRef && changed != null) {
        _replaced[item.number] = changed;
      }
      kept.add(item is PdfRef ? item : changed ?? annotation);
    }
    return kept;
  }

  /// [holder] with its target as a page, or null when it has none.
  PdfDict? _withPageLinks(PdfDict holder) {
    final action = source.resolve(holder['A']);
    final jump = action is PdfDict && action['S'] == const PdfName('GoTo');
    if (holder['Dest'] == null && !jump) return null;
    final target = _target(jump ? action['D'] : holder['Dest']);
    return {...holder}
      ..remove('A')
      ..remove('Dest')
      ..['Dest'] = target;
  }

  /// The explicit form of a destination, or null when its page is gone.
  List<Object?>? _target(Object? value) {
    var target = source.resolve(value);
    final name = switch (target) {
      PdfName(:final value) => value,
      final PdfString text => String.fromCharCodes(text.decode()),
      _ => null,
    };
    if (name != null) target = source.resolve(_destinations[name]);
    if (target is PdfDict) target = source.resolve(target['D']);
    if (target is! List<Object?> || target.isEmpty) return null;
    final page = target.first;
    return page is PdfRef && _pages.containsKey(page.number) ? target : null;
  }

  Map<String, Object?> _readDestinations() {
    final found = <String, Object?>{};
    if (source.resolve(source.root['Dests']) case final PdfDict old) {
      found.addAll(old);
    }
    final names = source.resolve(source.root['Names']);
    if (names is! PdfDict) return found;
    final seen = <int>{};
    final waiting = [names['Dests']];
    while (waiting.isNotEmpty) {
      final item = waiting.removeLast();
      if (item is PdfRef && !seen.add(item.number)) continue;
      final node = source.resolve(item);
      if (node is! PdfDict) continue;
      if (source.resolve(node['Kids']) case final List<Object?> kids) {
        waiting.addAll(kids);
      }
      if (source.resolve(node['Names']) case final List<Object?> pairs) {
        for (var i = 0; i + 1 < pairs.length; i += 2) {
          if (source.resolve(pairs[i]) case final PdfString name) {
            found[String.fromCharCodes(name.decode())] = pairs[i + 1];
          }
        }
      }
    }
    return found;
  }

  // Outline

  /// Entries that lead to a kept page, or hold one that does.
  List<_OutlineEntry> outline() {
    final seen = <int>{};
    List<_OutlineEntry> read(Object? first, int depth) {
      final entries = <_OutlineEntry>[];
      var next = first;
      while (next is PdfRef && seen.add(next.number) && depth < 50) {
        final item = source.resolve(next);
        if (item is! PdfDict) break;
        final children = read(item['First'], depth + 1);
        final target = _withPageLinks(item)?['Dest'];
        // An entry that opens a website has an action and no page.
        final action = target == null ? source.resolve(item['A']) : null;
        final elsewhere =
            action is PdfDict && action['S'] == const PdfName('URI');
        if (target != null || elsewhere || children.isNotEmpty) {
          entries.add(
            _OutlineEntry({
              'Title': copyValue(source.resolve(item['Title'])),
              'Dest': copyValue(target),
              if (elsewhere) 'A': copyValue(action),
              'C': copyValue(item['C']),
              'F': copyValue(item['F']),
            }, children),
          );
        }
        next = item['Next'];
      }
      return entries;
    }

    final root = source.resolve(source.root['Outlines']);
    return root is PdfDict ? read(root['First'], 0) : const [];
  }

  // Forms

  /// The form without fields that are only on pages that are gone.
  ({PdfDict values, List<Object?> fields}) form() {
    const none = (values: <String, Object?>{}, fields: <Object?>[]);
    final form = source.resolve(source.root['AcroForm']);
    if (form is! PdfDict) return none;
    final seen = <int>{};
    List<PdfRef> filter(Object? value) {
      final fields = source.resolve(value);
      if (fields is! List<Object?> || seen.length > 100000) return const [];
      final kept = <PdfRef>[];
      for (final field in fields) {
        if (field is! PdfRef || !seen.add(field.number)) continue;
        final values = source.resolve(field);
        if (values is! PdfDict) continue;
        final children = filter(values['Kids']);
        if (children.isNotEmpty) {
          _replaced[field.number] = {...values, 'Kids': children};
        } else if (!_shown.contains(field.number)) {
          continue;
        }
        kept.add(field);
      }
      return kept;
    }

    final fields = filter(form['Fields']);
    if (fields.isEmpty) return none;
    final values = {...form}
      ..remove('XFA')
      ..remove('CO')
      ..remove('Fields')
      // The new file does not match an old signature.
      ..remove('SigFlags');
    return (
      values: copyValue(values)! as PdfDict,
      fields: copyValue(fields)! as List<Object?>,
    );
  }

  /// Puts the top [fields] below [parent] in the new document.
  void adoptFields(List<Object?> fields, PdfRef parent) {
    for (final field in fields) {
      _parents[(field! as PdfRef).number] = parent;
    }
  }

  final _parents = <int, PdfRef>{};

  // Copying

  PdfDict wholeRoot() {
    final values = {...source.root}
      ..remove('Type')
      ..remove('Pages')
      // The new file does not match an old signature.
      ..remove('Perms');
    return copyValue(values)! as PdfDict;
  }

  Object? copyRootValue(String key) =>
      copyValue(source.resolve(source.root[key]));

  /// The title, author and dates.
  Future<PdfRef?> info() async {
    final info = source.resolve(source.trailer['Info']);
    if (info is! PdfDict) return null;
    final ref = writer.add(copyValue(info));
    await finish(null, () {});
    return ref;
  }

  /// [value] with references into the new document. What they point at is
  /// copied by [finish].
  Object? copyValue(Object? value) => switch (value) {
    PdfRef() => _copyRef(value),
    final List<Object?> list => [for (final item in list) copyValue(item)],
    final PdfDict dict => {
      for (final MapEntry(:key, :value) in dict.entries) key: copyValue(value),
    },
    _ => value,
  };

  PdfRef? _copyRef(PdfRef ref) {
    final number = ref.number;
    if (_pages[number] case final page?) return page;
    // A page that is left out, or the old page tree.
    if (_pageNumbers.contains(number) || source.treeNodes.contains(number)) {
      return null;
    }
    return _numbers.putIfAbsent(number, () {
      _waiting.add(number);
      return writer.reserve();
    });
  }

  Future<void> finish(StreamChange? change, void Function() onObject) async {
    while (_waiting.isNotEmpty) {
      final number = _waiting.removeFirst();
      final ref = _numbers[number]!;
      final value = _replaced[number] ?? source.object(number);
      if (value is PdfStream) {
        final dict = copyValue({...value.dict}..remove('Length'))! as PdfDict;
        final changed = await change?.call(value, dict);
        if (changed != null) {
          final (:dict, :data) = changed;
          writer.writeStream(ref, dict, [data], data.length);
        } else {
          writer.writeStream(ref, dict, value.chunks(), value.length);
        }
      } else {
        var copied = copyValue(value);
        if (_parents[ref.number] case final parent? when copied is PdfDict) {
          copied = {...copied, 'Parent': parent};
        }
        writer.set(ref, copied);
      }
      onObject();
    }
  }
}
