import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class QueueAreaComponent extends PositionComponent {
  QueueAreaComponent({required Vector2 position, required Vector2 size})
    : super(position: position, size: size, priority: -20);

  static const int capacity = 4;
  static const double _headerHeight = 72;

  final Paint _panelPaint = Paint()..color = const Color(0xCCFFF9ED);
  final Paint _borderPaint = Paint()
    ..color = const Color(0xFFB58A67)
    ..strokeWidth = 4
    ..style = PaintingStyle.stroke;
  final Paint _slotPaint = Paint()
    ..color = const Color(0x229A7655)
    ..style = PaintingStyle.fill;
  final Paint _slotBorderPaint = Paint()
    ..color = const Color(0x559A7655)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  Vector2 positionFor(int index) {
    final safeIndex = index.clamp(0, capacity - 1);
    final availableHeight = size.y - _headerHeight - 28;
    final slotHeight = availableHeight / capacity;
    return Vector2(
      position.x + size.x / 2,
      position.y + _headerHeight + slotHeight * (safeIndex + 0.5),
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final panel = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(30),
    );
    canvas
      ..drawRRect(panel, _panelPaint)
      ..drawRRect(panel, _borderPaint);

    final title = TextPainter(
      text: const TextSpan(
        text: 'CAT QUEUE',
        style: TextStyle(
          color: Color(0xFF5D4037),
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    title.paint(canvas, Offset((size.x - title.width) / 2, 22));

    final availableHeight = size.y - _headerHeight - 28;
    final slotHeight = availableHeight / capacity;
    for (var index = 0; index < capacity; index++) {
      final center = Offset(
        size.x / 2,
        _headerHeight + slotHeight * (index + 0.5),
      );
      final slot = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: size.x - 34,
          height: (slotHeight - 10).clamp(72, 112).toDouble(),
        ),
        const Radius.circular(22),
      );
      canvas
        ..drawRRect(slot, _slotPaint)
        ..drawRRect(slot, _slotBorderPaint);

      final number = TextPainter(
        text: TextSpan(
          text: '${index + 1}',
          style: const TextStyle(
            color: Color(0x669A7655),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      number.paint(canvas, Offset(22, center.dy - number.height / 2));
    }
  }
}
