import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// The scrolling frame of a tab: a title row, then [slivers].
///
/// With a [banner], the title and the banner stay in place above the scrolling
/// part. On a screen too low for that, as on a phone held sideways, the banner
/// is left out.
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    required this.slivers,
    this.leading,
    this.actions = const [],
    this.banner,
    this.maxWidth = maxContentWidth,
    super.key,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final Widget? banner;
  final double maxWidth;

  static const _minHeightForBanner = 480.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spare = (constraints.maxWidth - maxWidth) / 2;
          final side = spare > Space.l ? spare : Space.l;
          final header = Padding(
            padding: EdgeInsets.fromLTRB(side, Space.m, side, Space.l),
            child: _title(text),
          );
          final pinned =
              banner != null &&
              MediaQuery.sizeOf(context).height >= _minHeightForBanner;
          return Column(
            children: [
              if (pinned) ...[header, banner!],
              Expanded(
                // Keeps the scroll position when the phone is turned.
                key: const ValueKey('content'),
                child: CustomScrollView(
                  slivers: [
                    if (!pinned) SliverToBoxAdapter(child: header),
                    for (final sliver in slivers)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: side),
                        sliver: sliver,
                      ),
                    const SliverPadding(
                      padding: EdgeInsets.only(bottom: Space.xl),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _title(TextTheme text) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Space.m)],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: leading == null ? text.headlineMedium : text.titleLarge,
            ),
          ),
        ),
        ...actions,
      ],
    ),
  );
}
