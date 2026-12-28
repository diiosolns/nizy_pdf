import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme/app_theme.dart';
import '../../core/documents/document_actions.dart';
import '../../core/documents/password_form.dart';
import '../../core/widgets/message_view.dart';
import '../../data/documents/document_failure.dart';
import '../../l10n/app_localizations.dart';

import 'reader_controller.dart';
import 'reader_view.dart';

/// Opens one document: loading, password, problem, or [ReaderView].
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({required this.target, super.key});

  final ReaderTarget target;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final AppLifecycleListener _lifecycle;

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
    final found = await findDocument(context, ref, id);
    if (found == null || !mounted) return;
    if (found == id) {
      ref.invalidate(readerProvider(widget.target));
    } else {
      context.pushReplacement(Routes.document(found));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final state = ref.watch(readerProvider(widget.target));
    if (state is ReaderReady) {
      return AnnotatedRegion(
        value: systemBarsFor(scheme),
        child: Scaffold(
          backgroundColor: scheme.surfaceContainer,
          // The keyboard covers the page instead of moving it.
          resizeToAvoidBottomInset: false,
          body: ReaderView(
            target: widget.target,
            ready: state,
            onLeave: _leave,
          ),
        ),
      );
    }
    return PopScope(
      // Opened from another app there is no screen below, so Back goes Home.
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: _leave)),
        body: switch (state) {
          ReaderNeedsPassword(:final wasWrong) => PasswordForm(
            wasWrong: wasWrong,
            onSubmit: _controller.submitPassword,
          ),
          ReaderFailed(:final problem) => _failure(problem, l10n),
          _ => Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.opening),
          ),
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
