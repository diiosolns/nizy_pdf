import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Says what a list is for while it has nothing to show. A sliver that fills
/// the rest of the page, and scrolls when the text needs more room.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.illustration,
    required this.title,
    required this.body,
    this.action,
    this.note,
    super.key,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? action;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: max(
              0,
              constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent -
                  Space.xl,
            ),
          ),
          child: Center(child: _content(text)),
        ),
      ),
    );
  }

  Widget _content(TextTheme text) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          illustration,
          const SizedBox(height: Space.xl),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: Space.m),
          Text(body, style: text.bodyLarge, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: Space.xl),
            SizedBox(width: double.infinity, child: action),
          ],
          if (note != null) ...[
            const SizedBox(height: Space.xl),
            Text(note!, style: text.bodySmall, textAlign: TextAlign.center),
          ],
        ],
      ),
    ),
  );
}
