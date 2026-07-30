import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class FloatingTextComponent extends PositionComponent {
  FloatingTextComponent({
    required this.text,
    required Vector2 position,
    this.color = Colors.white,
    this.fontSize = 20,
    this.lifetime = 1,
    this.riseSpeed = 52,
  }) : super(
         position: position,
         size: Vector2(220, 44),
         anchor: Anchor.center,
         priority: 40,
       );

  final String text;
  final Color color;
  final double fontSize;
  final double lifetime;
  final double riseSpeed;
  double _elapsed = 0;

  double get progress => (_elapsed / lifetime).clamp(0, 1);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= riseSpeed * dt;
    if (_elapsed >= lifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final opacity = (1 - progress).clamp(0, 1).toDouble();
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: opacity),
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          shadows: const [
            Shadow(
              color: Color(0xAA3D3030),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: size.x);
    painter.paint(canvas, Offset((size.x - painter.width) / 2, 0));
  }
}
