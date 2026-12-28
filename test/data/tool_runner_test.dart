import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nizy_pdf/data/documents/document_failure.dart';
import 'package:nizy_pdf/data/documents/document_source.dart';
import 'package:nizy_pdf/data/pdf/pdf_engine.dart';
import 'package:nizy_pdf/data/pdf/tools/images_to_pdf.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_compression.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_filters.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_objects.dart';
import 'package:nizy_pdf/data/pdf/tools/pdf_source_file.dart';
import 'package:nizy_pdf/data/tools/pdf_tool.dart';
import 'package:nizy_pdf/data/tools/tool_runner.dart';
import 'package:nizy_pdf/features/tools/page_ranges.dart';
import 'package:nizy_pdf/features/tools/tool_jobs.dart';
import 'package:nizy_pdf/l10n/app_localizations_en.dart';
import 'package:pdfrx/pdfrx.dart';

import '../support/library.dart';

/// The tools on real files with the real PDF engine. Results are read back
/// through that engine, as the reader would.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final jobs = ToolJobs(AppLocalizationsEn());
  late TestLibrary library;

  setUp(() => library = TestLibrary());

  Future<OpenPdf> open(File file) async {
    final document = await PdfEngine().open(
      FileSource(file.path),
      askPassword: () async => 'siri',
    );
    addTearDown(document.close);
    await document.pdf.loadPagesProgressively<void>();
    return document;
  }

  Future<ToolResult> run(ToolJob job, {WorkStop? stop}) =>
      library.tools.run(job, stop: stop ?? WorkStop());

  Future<File> stored(int id) async {
    final record = await library.documents.record(id);
    return File('${library.copies.path}/${record.privateFile}');
  }

  /// Runs a job that makes one file.
  Future<File> make(ToolJob job) async =>
      stored((await run(job)).documents.single);

  Future<List<String>> texts(OpenPdf document) async => [
    for (final page in document.pdf.pages)
      (await (await page.ensureLoaded()).loadText())!.fullText.trim(),
  ];

  /// The first line of every page.
  Future<List<String>> titles(File file) async => [
    for (final text in await texts(await open(file)))
      text.split('\n').first.trim(),
  ];

  /// Every object of the file with its data unpacked, as one text.
  Future<String> everything(File file) async {
    final plain = '${library.folder.path}/plain.pdf';
    await (await open(file)).writeUnlocked(plain);
    final source = PdfSourceFile.open(plain);
    final out = BytesBuilder();
    for (var number = 1; number < 500; number++) {
      final value = source.object(number);
      writePdfValue(out, value is PdfStream ? value.dict : value);
      if (value is PdfStream) out.add(undoFilters(value)!.data);
    }
    source.close();
    return latin1.decode(out.takeBytes());
  }

  Future<List<String>> outline(OpenPdf document) async => [
    for (final node in await document.outline)
      '${node.title} ${node.dest?.pageNumber}',
  ];

  /// The target of every link inside the document.
  Future<List<int>> links(OpenPdf document) async => [
    for (final page in document.pdf.pages)
      for (final link in await page.loadLinks()) ?link.dest?.pageNumber,
  ];

  Future<Uint8List> pixels(OpenPdf document, int page, int width) async {
    final loaded = await document.pdf.pages[page - 1].ensureLoaded();
    final image = await loaded.render(
      width: width,
      height: (width * loaded.height / loaded.width).round(),
      fullWidth: width.toDouble(),
      fullHeight: width * loaded.height / loaded.width,
    );
    final copy = Uint8List.fromList(image!.pixels);
    image.dispose();
    return copy;
  }

  group('merge', () {
    test('keeps the chosen order, also of locked files', () async {
      final file = await make(
        jobs.merge([
          await open(lockedPdf),
          await open(threePages),
          await open(handbook),
        ], 'Locked.pdf'),
      );
      expect(await titles(file), [
        'Secret 1', 'Secret 2', //
        'Page 1', 'Page 2', 'Page 3',
        for (var n = 1; n <= 6; n++) 'Chapter $n',
      ]);
      final merged = await open(file);
      expect(merged.locked, isFalse);
      expect((await outline(merged)).take(3), [
        'Chapter 1 6',
        'Chapter 2 7',
        'Chapter 3 8',
      ]);
      // The link on the first page of the handbook goes to its chapter 3.
      expect(await links(merged), [8]);
    });

    test('keeps the answers of two copies of one form apart', () async {
      final form = await open(letters);
      final file = await make(jobs.merge([form, form], 'Form.pdf'));
      final merged = await open(file);
      expect(merged.pageCount, 8);
      expect(await links(merged), [2, 3, 4, 1, 6, 7, 8, 5]);
      final text = await everything(file);
      expect(RegExp(r'/V ?\(Secret 2\)').allMatches(text), hasLength(2));
      expect(text, contains('(file2)'));
    });

    test('stores shared fonts and pictures once', () async {
      final source = await open(letters);
      final file = await make(jobs.merge([source, source], 'a.pdf'));
      expect(file.lengthSync(), lessThan(2.2 * letters.lengthSync()));
    });
  });

  group('extract', () {
    test('takes the chosen pages in order', () async {
      final file = await make(
        jobs.extract(await open(handbook), 'Handbook.pdf', {5, 1, 3}),
      );
      expect(await titles(file), ['Chapter 1', 'Chapter 3', 'Chapter 5']);
      final document = await open(file);
      expect(await outline(document), [
        'Chapter 1 1',
        'Chapter 3 2',
        'Chapter 5 3',
      ]);
      expect(await links(document), [2]);
    });

    test('leaves nothing of the other pages in the file', () async {
      final whole = await everything(letters);
      expect(whole, allOf(contains('Secret 2'), contains('Letter 2')));
      final file = await make(
        jobs.extract(await open(letters), 'Letters.pdf', {1, 3}),
      );
      final text = await everything(file);
      for (final page in [1, 3]) {
        expect(text, contains('Secret $page'));
        expect(text, contains('Letter $page'));
        expect(text, contains('/Width ${40 + page}'));
      }
      for (final page in [2, 4]) {
        expect(text, isNot(contains('Secret $page')));
        expect(text, isNot(contains('Letter $page')));
        expect(text, isNot(contains('Part $page')));
        expect(text, isNot(contains('/Width ${40 + page}')));
      }
      // Their links led to pages 2 and 4.
      expect(await links(await open(file)), isEmpty);
    });

    test('looks the same as the original page', () async {
      final source = await open(letters);
      final file = await make(jobs.extract(source, 'a.pdf', {3}));
      expect(
        await pixels(await open(file), 1, 300),
        await pixels(source, 3, 300),
      );
    });
  });

  test('remove leaves out the chosen pages', () async {
    final file = await make(
      jobs.remove(await open(threePages), 'Pages.pdf', {2}),
    );
    expect(await titles(file), ['Page 1', 'Page 3']);
  });

  test('split makes one file for each range, with clear names', () async {
    final result = await run(
      jobs.split(
        await open(handbook),
        'Handbook.pdf',
        parsePageRanges('1-2, 3-5, 6', 6)!,
      ),
    );
    final names = <String>[];
    final pages = <List<String>>[];
    for (final id in result.documents) {
      names.add((await library.documents.record(id)).displayName);
      pages.add(await titles(await stored(id)));
    }
    expect(names, [
      'Handbook (pages 1-2).pdf',
      'Handbook (pages 3-5).pdf',
      'Handbook (page 6).pdf',
    ]);
    expect(pages, [
      ['Chapter 1', 'Chapter 2'],
      ['Chapter 3', 'Chapter 4', 'Chapter 5'],
      ['Chapter 6'],
    ]);
  });

  group('rotate', () {
    for (final turns in [1, 2, 3]) {
      test('turns only the chosen pages by ${turns * 90} degrees', () async {
        final source = await open(handbook);
        final file = await make(jobs.rotate(source, 'a.pdf', {2, 6}, turns));
        final document = await open(file);
        expect(document.pdf.pages.map((page) => page.rotation.index), [
          0, turns, 0, 0, 0, turns, //
        ]);
        for (final (index, text) in (await texts(document)).indexed) {
          expect(text, contains('Chapter ${index + 1}'));
        }
        expect(await outline(document), hasLength(6));
      });
    }

    test('adds to the turn a page already has', () async {
      final once = await make(
        jobs.rotate(await open(threePages), 'a.pdf', {1}, 3),
      );
      final twice = await make(jobs.rotate(await open(once), 'a.pdf', {1}, 2));
      final page = (await open(twice)).pdf.pages.first;
      expect(page.rotation, PdfPageRotation.clockwise90);
    });
  });

  group('compress', () {
    test('lower quality gives smaller files with the same look', () async {
      final source = await open(photos);
      final before = await pixels(source, 1, 150);
      final sizes = <int>[];
      for (final quality in PdfQuality.values) {
        final result = await run(jobs.compress(source, 'a.pdf', quality));
        expect(result.sizeBefore, photos.lengthSync());
        final file = await stored(result.documents.single);
        expect(result.sizeAfter, file.lengthSync());
        sizes.add(result.sizeAfter);
        final after = await pixels(await open(file), 1, 150);
        var difference = 0;
        for (var i = 0; i < before.length; i++) {
          difference += (before[i] - after[i]).abs();
        }
        expect(difference / before.length, lessThan(6));
      }
      expect(sizes[0], lessThan(photos.lengthSync()));
      expect(sizes[1], lessThan(sizes[0] / 2));
      expect(sizes[2], lessThan(sizes[1]));
    });

    test('soft edges of a picture stay', () async {
      final source = await open(photos);
      final file = await make(jobs.compress(source, 'a', PdfQuality.smallest));
      final before = await pixels(source, 2, 60);
      final after = await pixels(await open(file), 2, 60);
      // The top row is transparent, so the white page shows.
      expect(before.take(200).every((value) => value > 245), isTrue);
      expect(after.take(200).every((value) => value > 245), isTrue);
    });

    test('text, links and outline stay', () async {
      final source = await open(letters);
      final file = await make(jobs.compress(source, 'a', PdfQuality.smallest));
      final document = await open(file);
      expect(await texts(document), await texts(source));
      expect(await outline(document), await outline(source));
      expect(await links(document), [2, 3, 4, 1]);
    });

    test('says so when nothing can be saved, and saves nothing', () async {
      final small = await make(
        jobs.compress(await open(photos), 'a', PdfQuality.smallest),
      );
      final source = await open(small);
      final before = library.namesIn(library.copies);
      await expectLater(
        run(jobs.compress(source, 'a', PdfQuality.smallest)),
        throwsA(isA<NotSmaller>()),
      );
      expect(library.namesIn(library.copies), before);
      expect(library.namesIn(library.working), isEmpty);
    });
  });

  group('pictures', () {
    /// Red in the upper left corner when seen the right way up.
    img.Image example({int width = 60, int height = 40}) {
      final image = img.Image(width: width, height: height)
        ..clear(img.ColorRgb8(255, 255, 255));
      return img.fillRect(
        image,
        x1: 0,
        y1: 0,
        x2: width ~/ 3,
        y2: height ~/ 3,
        color: img.ColorRgb8(255, 0, 0),
      );
    }

    String save(String name, List<int> bytes) {
      final file = File('${library.folder.path}/$name')
        ..writeAsBytesSync(bytes);
      return file.path;
    }

    /// How a camera stores [image] when it is held in another way.
    img.Image asStored(img.Image image, int orientation) =>
        switch (orientation) {
          2 => img.flipHorizontal(image),
          3 => img.copyRotate(image, angle: 180),
          4 => img.flipVertical(image),
          5 => img.flipHorizontal(img.copyRotate(image, angle: 90)),
          6 => img.copyRotate(image, angle: 270),
          7 => img.flipHorizontal(img.copyRotate(image, angle: 270)),
          8 => img.copyRotate(image, angle: 90),
          _ => image,
        };

    bool isRed(Uint8List bgra, int width, int x, int y) {
      final at = (y * width + x) * 4;
      return bgra[at + 2] > 200 && bgra[at] < 80 && bgra[at + 1] < 80;
    }

    test('stand upright whatever way the camera was held', () async {
      final paths = [
        for (var orientation = 1; orientation <= 8; orientation++)
          save('$orientation.jpg', () {
            final stored =
                asStored(example(), orientation).clone(noAnimation: true)
                  ..exif.imageIfd.orientation = orientation
                  ..exif.imageIfd.make = 'Private camera';
            return img.encodeJpg(stored);
          }()),
      ];
      final file = await make(
        jobs.images(paths, ImagePageSize.image, ImagePageOrientation.automatic),
      );
      final document = await open(file);
      expect(document.pageCount, 8);
      for (var page = 1; page <= 8; page++) {
        final size = await document.pdf.pages[page - 1].ensureLoaded();
        expect(size.width, greaterThan(size.height), reason: 'picture $page');
        final seen = await pixels(document, page, 60);
        expect(isRed(seen, 60, 8, 6), isTrue, reason: 'picture $page');
        expect(isRed(seen, 60, 50, 6), isFalse, reason: 'picture $page');
        expect(isRed(seen, 60, 8, 34), isFalse, reason: 'picture $page');
      }
      final bytes = latin1.decode(file.readAsBytesSync());
      expect(bytes, isNot(contains('Private camera')));
    });

    test('get the chosen paper and orientation', () async {
      final paths = [
        save('wide.png', img.encodePng(example())),
        save('tall.png', img.encodePng(example(width: 40, height: 60))),
      ];
      Future<List<(int, int)>> sizes(
        ImagePageSize size,
        ImagePageOrientation orientation,
      ) async {
        final document = await open(
          await make(jobs.images(paths, size, orientation)),
        );
        return [
          for (final page in document.pdf.pages)
            await page.ensureLoaded().then(
              (page) => (page.width.round(), page.height.round()),
            ),
        ];
      }

      expect(await sizes(ImagePageSize.a4, ImagePageOrientation.automatic), [
        (842, 595),
        (595, 842),
      ]);
      expect(await sizes(ImagePageSize.a4, ImagePageOrientation.portrait), [
        (595, 842),
        (595, 842),
      ]);
      expect(
        await sizes(ImagePageSize.letter, ImagePageOrientation.landscape),
        [(792, 612), (792, 612)],
      );
      expect(await sizes(ImagePageSize.image, ImagePageOrientation.automatic), [
        (842, 561),
        (561, 842),
      ]);
    });

    test('that cannot be read are named, and nothing is saved', () async {
      final paths = [
        save('good.png', img.encodePng(example())),
        save('bad.jpg', utf8.encode('not a picture')),
      ];
      await expectLater(
        run(
          jobs.images(paths, ImagePageSize.a4, ImagePageOrientation.automatic),
        ),
        throwsA(isA<UnreadableImage>().having((e) => e.index, 'index', 1)),
      );
      expect(library.namesIn(library.copies), isEmpty);
      expect(library.namesIn(library.working), isEmpty);
    });
  });

  test('originals stay the same, byte for byte', () async {
    final before = [
      for (final file in [handbook, photos, lockedPdf]) file.readAsBytesSync(),
    ];
    final source = await open(handbook);
    await run(jobs.merge([source, await open(lockedPdf)], 'a.pdf'));
    await run(jobs.extract(source, 'a.pdf', {1}));
    await run(jobs.remove(source, 'a.pdf', {1}));
    await run(jobs.rotate(source, 'a.pdf', {1}, 1));
    await run(jobs.split(source, 'a.pdf', rangesOf(3, 6)));
    await run(jobs.compress(await open(photos), 'a', PdfQuality.balanced));
    expect([
      for (final file in [handbook, photos, lockedPdf]) file.readAsBytesSync(),
    ], before);
  });

  group('when it goes wrong', () {
    Future<void> expectNothingLeft() async {
      expect(library.namesIn(library.copies), isEmpty);
      expect(library.namesIn(library.working), isEmpty);
      expect(await library.documents.watchOutputs().first, isEmpty);
    }

    test('too little space is noticed before the start', () async {
      library.access.free = 1000;
      await expectLater(
        run(jobs.extract(await open(handbook), 'a.pdf', {1})),
        throwsA(
          isA<DocumentFailure>().having(
            (failure) => failure.problem,
            'problem',
            DocumentProblem.lowStorage,
          ),
        ),
      );
      await expectNothingLeft();
    });

    for (final moment in [0.0, 0.2, 0.5]) {
      test('stopping at $moment leaves nothing', () async {
        final stop = WorkStop();
        final job = jobs.split(await open(handbook), 'a.pdf', rangesOf(1, 6));
        if (moment == 0) stop.stop();
        await expectLater(
          library.tools.run(
            job,
            stop: stop,
            onProgress: (done) {
              if (done >= moment) stop.stop();
            },
          ),
          throwsA(isA<WorkCancelled>()),
        );
        await expectNothingLeft();
      });
    }

    test('a result with the wrong pages is not saved', () async {
      final right = jobs
          .extract(await open(handbook), 'a.pdf', {1})
          .files
          .first;
      final wrong = ToolJob(
        tool: PdfTool.extract,
        sources: [await open(handbook)],
        files: [PlannedFile(name: 'a.pdf', pageCount: 2, work: right.work)],
      );
      await expectLater(run(wrong), throwsA(isA<DocumentFailure>()));
      await expectNothingLeft();
    });

    test('leftovers of a closed app are deleted at the next start', () async {
      Directory('${library.working.path}/job-1').createSync(recursive: true);
      File('${library.working.path}/job-1/source.pdf').writeAsStringSync('x');
      await library.tools.cleanUp();
      expect(library.working.existsSync(), isFalse);
    });
  });

  test('progress only goes up and reaches the end', () async {
    final seen = <double>[];
    await library.tools.run(
      jobs.split(await open(handbook), 'a.pdf', rangesOf(2, 6)),
      stop: WorkStop(),
      onProgress: seen.add,
    );
    expect(seen, orderedEquals([...seen]..sort()));
    expect(seen.last, greaterThan(0.9));
    expect(seen.last, lessThanOrEqualTo(1));
  });
}
