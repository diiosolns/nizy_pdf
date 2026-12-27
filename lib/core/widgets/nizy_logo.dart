import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// The logo, drawn with the same geometry as branding/logo.svg.
class NizyLogo extends StatelessWidget {
  const NizyLogo({this.size = 36, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, 100, 100, const Radius.circular(24)),
      Paint()..color = Palette.blue,
    );
    canvas.drawPath(
      Path()
        ..moveTo(32, 72)
        ..lineTo(32, 30)
        ..lineTo(68, 72)
        ..lineTo(68, 49),
      Paint()
        ..color = Palette.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(const Offset(68, 31), 8, Paint()..color = Palette.red);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
