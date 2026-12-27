import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// The scrolling frame of a tab: a title row, then [slivers].
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    required this.slivers,
    this.leading,
    this.actions = const [],
    this.maxWidth = maxContentWidth,
    super.key,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spare = (constraints.maxWidth - maxWidth) / 2;
          final side = spare > Space.l ? spare : Space.l;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, Space.m, side, Space.l),
                sliver: SliverToBoxAdapter(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: Space.m),
                        ],
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: leading == null
                                  ? text.headlineMedium
                                  : text.titleLarge,
                            ),
                          ),
                        ),
                        ...actions,
                      ],
                    ),
                  ),
                ),
              ),
              for (final sliver in slivers)
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  sliver: sliver,
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: Space.xl)),
            ],
          );
        },
      ),
    );
  }
}
