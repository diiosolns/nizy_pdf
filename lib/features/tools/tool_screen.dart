import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/widgets/message_view.dart';
import '../../data/documents/document_failure.dart';
import '../../data/pdf/tools/images_to_pdf.dart';
import '../../data/tools/pdf_tool.dart';
import '../../data/tools/tool_runner.dart';
import '../../l10n/app_localizations.dart';
import 'compress_setup.dart';
import 'images_setup.dart';
import 'merge_setup.dart';
import 'pages_setup.dart';
import 'split_setup.dart';
import 'tool_files.dart';
import 'tool_result_view.dart';
import 'tool_texts.dart';

/// One tool from choosing files to the result.
class ToolScreen extends ConsumerStatefulWidget {
  const ToolScreen({required this.tool, super.key});

  final PdfTool tool;

  @override
  ConsumerState<ToolScreen> createState() => _ToolScreenState();
}

class _ToolScreenState extends ConsumerState<ToolScreen> {
  final _files = <ToolFile>[];
  final _images = <String>[];

  bool _choosing = false;
  WorkStop? _stop;
  Future<void>? _running;
  final _progress = ValueNotifier(0.0);
  ToolResult? _result;

  bool get _isRunning => _stop != null;
  bool get _takesMany => widget.tool == PdfTool.merge;

  @override
  void initState() {
    super.initState();
    // The first step is always a file, so the choice opens by itself.
    WidgetsBinding.instance.addPostFrameCallback((_) => _choose());
  }

  @override
  void dispose() {
    _stop?.stop();
    unawaited(_release(_running, [..._files], [..._images]));
    _progress.dispose();
    super.dispose();
  }

  /// Files stay open until the last work on them has ended.
  static Future<void> _release(
    Future<void>? running,
    List<ToolFile> files,
    List<String> images,
  ) async {
    await running;
    for (final file in files) {
      await file.close();
    }
    await _deletePictures(images);
  }

  /// The picker made these copies for the app.
  static Future<void> _deletePictures(List<String> images) async {
    for (final image in images) {
      try {
        await File(image).delete();
      } on FileSystemException {
        // The system clears them as well.
      }
    }
  }

  Future<void> _choose() async {
    if (_choosing || !mounted) return;
    setState(() => _choosing = true);
    try {
      if (widget.tool == PdfTool.images) {
        final picked = await ref.read(pickImagesProvider)();
        if (!mounted) return unawaited(_deletePictures(picked));
        setState(() => _images.addAll(picked));
        return;
      }
      final chosen = await chooseToolFiles(context, ref, many: _takesMany);
      if (chosen.isEmpty) return;
      if (!mounted) return unawaited(_release(null, chosen, const []));
      final old = _takesMany ? const <ToolFile>[] : [..._files];
      setState(() {
        old.forEach(_files.remove);
        _files.addAll(chosen);
      });
      unawaited(_release(null, old, const []));
    } on PlatformException {
      if (mounted) _say(AppLocalizations.of(context).problemUnknown);
    } finally {
      if (mounted) setState(() => _choosing = false);
    }
  }

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  void _run(ToolJob job) {
    FocusScope.of(context).unfocus();
    final stop = WorkStop();
    _progress.value = 0;
    setState(() => _stop = stop);
    _running = _carryOut(job, stop);
  }

  Future<void> _carryOut(ToolJob job, WorkStop stop) async {
    final l10n = AppLocalizations.of(context);
    ToolResult? result;
    Object? problem;
    try {
      result = await ref
          .read(toolRunnerProvider)
          .run(
            job,
            stop: stop,
            onProgress: (done) {
              if (mounted) _progress.value = done;
            },
          );
    } catch (error) {
      problem = error;
    }
    if (!mounted) return;
    setState(() {
      _stop = null;
      _result = result;
    });
    if (problem == null) return;
    if (problem is WorkCancelled) return _say(l10n.stopped);
    await _explain(problem, l10n);
  }

  Future<void> _explain(Object problem, AppLocalizations l10n) {
    final (title, body) = switch (problem) {
      NotSmaller() => (l10n.compressFailedTitle, l10n.compressFailedBody),
      UnreadableImage(:final index) => (
        l10n.toolFailedTitle,
        l10n.imagesUnreadable(index + 1),
      ),
      _ => (
        l10n.toolFailedTitle,
        [
          problemText(
            problem is DocumentFailure
                ? problem.problem
                : DocumentProblem.unknown,
            l10n,
          ),
          l10n.toolFailedNote,
        ].join('\n\n'),
      ),
    };
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _askToStop() async {
    final l10n = AppLocalizations.of(context);
    final stop = _stop;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.stopTitle),
        content: Text(l10n.stopBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.keepGoing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.stop),
          ),
        ],
      ),
    );
    if (confirmed ?? false) stop?.stop();
  }

  void _remove(int index) {
    if (widget.tool == PdfTool.images) {
      final image = _images[index];
      setState(() => _images.removeAt(index));
      unawaited(_deletePictures([image]));
    } else {
      final file = _files[index];
      setState(() => _files.removeAt(index));
      unawaited(file.close());
    }
  }

  void _move<T>(List<T> list, int from, int to) =>
      setState(() => list.insert(to, list.removeAt(from)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = describeTool(widget.tool, l10n);
    return PopScope(
      canPop: !_isRunning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToStop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(
            widget.tool == PdfTool.merge ? l10n.mergeTitle : texts.title,
          ),
        ),
        // The settings stay as they are while the work runs, for another try.
        body: IndexedStack(
          index: _isRunning || _result != null ? 1 : 0,
          sizing: StackFit.expand,
          children: [
            _setup(texts.start, l10n),
            if (_result case final result?)
              ToolResultView(tool: widget.tool, result: result)
            else
              _RunningView(progress: _progress, onStop: _askToStop),
          ],
        ),
      ),
    );
  }

  Widget _setup(String start, AppLocalizations l10n) {
    if (widget.tool == PdfTool.images ? _images.isEmpty : _files.isEmpty) {
      if (_choosing) {
        return Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.opening),
        );
      }
      return MessageView(
        title: start,
        body: l10n.toolOffline,
        action: FilledButton(
          onPressed: _choose,
          child: Text(switch (widget.tool) {
            PdfTool.images => l10n.imagesChoose,
            PdfTool.merge => l10n.choosePdfs,
            _ => l10n.choosePdf,
          }),
        ),
      );
    }
    switch (widget.tool) {
      case PdfTool.merge:
        return MergeSetup(
          files: _files,
          onAdd: _choose,
          onRemove: _remove,
          onMove: (from, to) => _move(_files, from, to),
          onRun: _run,
        );
      case PdfTool.images:
        return ImagesSetup(
          images: _images,
          onAdd: _choose,
          onRemove: _remove,
          onMove: (from, to) => _move(_images, from, to),
          onRun: _run,
        );
      case PdfTool.split || PdfTool.compress:
      case PdfTool.extract || PdfTool.rotate || PdfTool.remove:
        final file = _files.single;
        // Another file starts with fresh settings.
        final key = ObjectKey(file);
        return switch (widget.tool) {
          PdfTool.split => SplitSetup(
            key: key,
            file: file,
            onChange: _choose,
            onRun: _run,
          ),
          PdfTool.compress => CompressSetup(
            key: key,
            file: file,
            onChange: _choose,
            onRun: _run,
          ),
          _ => PagesSetup(
            key: key,
            tool: widget.tool,
            file: file,
            onChange: _choose,
            onRun: _run,
          ),
        };
    }
  }
}

class _RunningView extends StatelessWidget {
  const _RunningView({required this.progress, required this.onStop});

  final ValueNotifier<double> progress;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.working,
                  style: text.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Space.xl),
              ValueListenableBuilder(
                valueListenable: progress,
                builder: (context, done, _) => Column(
                  children: [
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: done == 0 ? null : done.clamp(0, 1),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      l10n.workingPercent((done * 100).floor()),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.l),
              Text(
                l10n.workingNote,
                style: text.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.xl),
              OutlinedButton(onPressed: onStop, child: Text(l10n.stop)),
            ],
          ),
        ),
      ),
    );
  }
}
