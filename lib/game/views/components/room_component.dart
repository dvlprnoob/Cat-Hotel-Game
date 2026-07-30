import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class RoomComponent extends PositionComponent {
  RoomComponent({required Vector2 roomSize})
    : super(size: roomSize, priority: -100);

  final Paint _wallPaint = Paint()..color = const Color(0xFFFFF4D8);
  final Paint _floorPaint = Paint()..color = const Color(0xFFD8B38A);
  final Paint _rugPaint = Paint()..color = const Color(0xFFD98E78);
  final Paint _woodPaint = Paint()..color = const Color(0xFFA86F4C);
  final Paint _leafPaint = Paint()..color = const Color(0xFF72A77B);
  final Paint _windowPaint = Paint()..color = const Color(0xFFBDE3F2);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawRect(Offset.zero & Size(size.x, size.y * 0.58), _wallPaint);
    canvas.drawRect(
      Offset(0, size.y * 0.58) & Size(size.x, size.y * 0.42),
      _floorPaint,
    );

    final rug = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.x * 0.66, size.y * 0.72),
        width: size.x * 0.5,
        height: size.y * 0.28,
      ),
      const Radius.circular(50),
    );
    canvas.drawRRect(rug, _rugPaint);

    final window = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.x * 0.43, 116, 210, 128),
      const Radius.circular(18),
    );
    canvas
      ..drawRRect(window, _windowPaint)
      ..drawRect(
        Rect.fromLTWH(size.x * 0.43 + 100, 116, 10, 128),
        Paint()..color = Colors.white,
      )
      ..drawRect(
        Rect.fromLTWH(size.x * 0.43, 176, 210, 9),
        Paint()..color = Colors.white,
      );

    final desk = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.x - 275, 170, 210, 92),
      const Radius.circular(16),
    );
    canvas.drawRRect(desk, _woodPaint);

    canvas
      ..drawRect(Rect.fromLTWH(size.x - 92, 110, 18, 105), _woodPaint)
      ..drawCircle(Offset(size.x - 84, 105), 38, _leafPaint)
      ..drawCircle(Offset(size.x - 112, 126), 28, _leafPaint);

    _drawPawPoster(canvas, Offset(size.x * 0.72, 150));
    _drawPawPoster(canvas, Offset(size.x * 0.78, 135));
  }

  void _drawPawPoster(Canvas canvas, Offset center) {
    final posterPaint = Paint()..color = const Color(0xFFFFE0A3);
    final pawPaint = Paint()..color = const Color(0xFFB86F52);
    canvas.drawCircle(center, 32, posterPaint);
    canvas
      ..drawCircle(center + const Offset(0, 8), 11, pawPaint)
      ..drawCircle(center + const Offset(-12, -7), 6, pawPaint)
      ..drawCircle(center + const Offset(0, -12), 6, pawPaint)
      ..drawCircle(center + const Offset(12, -7), 6, pawPaint);
  }
}
