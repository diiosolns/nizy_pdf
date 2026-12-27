import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// The first page of a document, or a drawn page while there is no [image].
class PageThumbnail extends StatelessWidget {
  const PageThumbnail({
    required this.width,
    this.image,
    this.lockedLabel,
    super.key,
  });

  static const aspectRatio = 0.76;

  final double width;
  final ImageProvider? image;

  /// Shows a lock with this label. The page of a locked document stays private.
  final String? lockedLabel;

  @override
  Widget build(BuildContext context) {
    final placeholder = CustomPaint(
      size: Size(width, width / aspectRatio),
      painter: const _PagePainter(),
    );
    final page = ExcludeSemantics(
      child: Container(
        width: width,
        height: width / aspectRatio,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Palette.white,
          borderRadius: BorderRadius.circular(4),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: image == null
            ? placeholder
            : Image(
                image: image!,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
    if (lockedLabel == null) return page;
    return Stack(
      alignment: Alignment.center,
      children: [
        page,
        Container(
          padding: EdgeInsets.all(width * 0.1),
          decoration: const BoxDecoration(
            color: Palette.navy,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_rounded,
            size: width * 0.36,
            color: Palette.white,
            semanticLabel: lockedLabel,
          ),
        ),
      ],
    );
  }
}

class _PagePainter extends CustomPainter {
  const _PagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final line = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.025;
    for (final (index, length) in const [
      0.42,
      0.64,
      0.56,
      0.64,
      0.32,
    ].indexed) {
      final y = size.height * (0.12 + index * 0.09);
      canvas.drawLine(
        Offset(w * 0.15, y),
        Offset(w * (0.15 + length), y),
        line,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.84, w * 0.2, w * 0.05),
      Paint()..color = Palette.red,
    );
  }

  @override
  bool shouldRepaint(_PagePainter oldDelegate) => false;
}
