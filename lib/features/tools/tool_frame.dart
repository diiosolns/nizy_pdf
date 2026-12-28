import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Settings that scroll, with the one button that starts the work below them.
class ToolFrame extends StatelessWidget {
  const ToolFrame({
    required this.slivers,
    required this.action,
    this.onAction,
    this.note,
    super.key,
  });

  final List<Widget> slivers;
  final String action;

  /// Null while something is still missing.
  final VoidCallback? onAction;
  final String? note;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final spare = (constraints.maxWidth - maxContentWidth) / 2;
      final side = spare > Space.l ? spare : Space.l;
      // On a phone held sideways the button would cover half of the screen.
      final low = constraints.maxHeight < 420;
      final bar = ToolBottomBar(
        side: side,
        note: note,
        framed: !low,
        children: [FilledButton(onPressed: onAction, child: Text(action))],
      );
      final content = CustomScrollView(
        slivers: [
          for (final sliver in slivers)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: side),
              sliver: sliver,
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: Space.l)),
          if (low) SliverToBoxAdapter(child: bar),
        ],
      );
      return low
          ? content
          : Column(
              children: [
                Expanded(child: content),
                bar,
              ],
            );
    },
  );
}

class ToolBottomBar extends StatelessWidget {
  const ToolBottomBar({
    required this.children,
    this.side = Space.l,
    this.note,
    this.framed = true,
    super.key,
  });

  final double side;
  final String? note;
  final bool framed;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: framed ? theme.colorScheme.surfaceContainer : null,
        border: framed
            ? Border(top: BorderSide(color: theme.colorScheme.outlineVariant))
            : null,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, Space.m, side, Space.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.m),
                  child: Text(note!, style: theme.textTheme.bodySmall),
                ),
              for (final (index, child) in children.indexed) ...[
                if (index > 0) const SizedBox(height: Space.s),
                child,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A heading between groups of settings.
class ToolHeading extends StatelessWidget {
  const ToolHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, Space.xl, 0, Space.s),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}

/// One of a few ways, each with a line that explains it.
class ToolOption<T> extends StatelessWidget {
  const ToolOption({
    required this.value,
    required this.selected,
    required this.title,
    required this.hint,
    super.key,
  });

  final T value;
  final bool selected;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.m),
      child: Material(
        color: scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corners.card),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: 2,
          ),
        ),
        child: RadioListTile<T>(
          value: value,
          title: Text(title, style: Theme.of(context).textTheme.titleSmall),
          subtitle: Text(hint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ),
    );
  }
}
