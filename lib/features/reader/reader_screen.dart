import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../app/routes.dart';
import '../../core/documents/document_actions.dart';
import '../../core/widgets/message_view.dart';
import '../../data/documents/document_failure.dart';
import '../../l10n/app_localizations.dart';
import 'password_form.dart';
import 'reader_controller.dart';

/// Shows one document. Phase 4 adds search, zoom choices, page thumbnails and
/// the other reading controls.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({required this.target, super.key});

  final ReaderTarget target;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final AppLifecycleListener _lifecycle;
  int? _page;

  ReaderController get _controller =>
      ref.read(readerProvider(widget.target).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: () => _controller.savePage());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go(Routes.home);

  Future<void> _findFile(int id) async {
    if (await findDocument(context, ref, id)) {
      ref.invalidate(readerProvider(widget.target));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(readerProvider(widget.target));
    return PopScope(
      // Opened from another app there is no screen below, so Back goes Home.
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _leave),
          titleSpacing: 0,
          title: state is ReaderReady
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      l10n.pageOf(
                        _page ?? state.firstPage,
                        state.document.pageCount,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                )
              : null,
        ),
        body: switch (state) {
          ReaderLoading() => Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.opening),
          ),
          ReaderNeedsPassword(:final wasWrong) => PasswordForm(
            wasWrong: wasWrong,
            onSubmit: _controller.submitPassword,
          ),
          ReaderReady(:final document, :final firstPage) => PdfViewer(
            PdfDocumentRefDirect(
              document.pdf,
              autoDispose: false,
              key: PdfDocumentRefKey(document.label),
            ),
            initialPageNumber: firstPage,
            params: PdfViewerParams(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              onViewerReady: (_, _) => _controller.firstPageShown(),
              onPageChanged: (page) {
                if (page == null) return;
                _controller.pageChanged(page);
                setState(() => _page = page);
              },
            ),
          ),
          ReaderFailed(:final problem) => _failure(problem, l10n),
        },
      ),
    );
  }

  Widget _failure(DocumentProblem problem, AppLocalizations l10n) {
    final target = widget.target;
    final canFind =
        target is ListedTarget &&
        (problem == DocumentProblem.notFound ||
            problem == DocumentProblem.accessLost);
    return MessageView(
      title: l10n.openFailedTitle,
      body: problemText(problem, l10n),
      action: canFind
          ? FilledButton(
              onPressed: () => _findFile(target.id),
              child: Text(l10n.findFile),
            )
          : FilledButton(onPressed: _leave, child: Text(l10n.close)),
    );
  }
}
