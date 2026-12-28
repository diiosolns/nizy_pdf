/// Which way pages follow each other. Horizontal shows one page at a time.
enum PageScrolling { vertical, horizontal }

/// What fills the screen before zooming.
enum PageFit { width, page }

/// How one document is shown.
class ReadingView {
  const ReadingView({
    this.scrolling = PageScrolling.vertical,
    this.fit = PageFit.width,
    this.turns = 0,
  });

  final PageScrolling scrolling;
  final PageFit fit;

  /// Quarter turns to the right, from 0 to 3.
  final int turns;

  ReadingView copyWith({PageScrolling? scrolling, PageFit? fit, int? turns}) =>
      ReadingView(
        scrolling: scrolling ?? this.scrolling,
        fit: fit ?? this.fit,
        turns: (turns ?? this.turns) % 4,
      );

  @override
  bool operator ==(Object other) =>
      other is ReadingView &&
      other.scrolling == scrolling &&
      other.fit == fit &&
      other.turns == turns;

  @override
  int get hashCode => Object.hash(scrolling, fit, turns);
}
