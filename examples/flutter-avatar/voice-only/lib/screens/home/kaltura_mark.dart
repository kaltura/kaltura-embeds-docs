import 'package:material_ui/material_ui.dart';

// The Kaltura mark: eight colored rays around a dot, drawn on a 32 x 32 grid.
class KalturaMark extends StatelessWidget {
  const KalturaMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _KalturaMarkPainter());
  }
}

class _KalturaMarkPainter extends CustomPainter {
  static const _rays = [
    (Offset(16, 10), Offset(16, 2), Color(0xFFE5392E)),
    (Offset(20.24, 11.76), Offset(25.9, 6.1), Color(0xFFF5821F)),
    (Offset(22, 16), Offset(30, 16), Color(0xFFF9B91E)),
    (Offset(20.24, 20.24), Offset(25.9, 25.9), Color(0xFF6CC04A)),
    (Offset(16, 22), Offset(16, 30), Color(0xFF2BB5A5)),
    (Offset(11.76, 20.24), Offset(6.1, 25.9), Color(0xFF3B7BF6)),
    (Offset(10, 16), Offset(2, 16), Color(0xFF6CC04A)),
    (Offset(11.76, 11.76), Offset(6.1, 6.1), Color(0xFFF9B91E)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32, size.height / 32);

    final paint = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (final (from, to, color) in _rays) {
      canvas.drawLine(from, to, paint..color = color);
    }

    canvas.drawCircle(
      const Offset(16, 16),
      2.5,
      Paint()..color = const Color(0xFF1C1C1E),
    );
  }

  @override
  bool shouldRepaint(_KalturaMarkPainter oldDelegate) => false;
}
