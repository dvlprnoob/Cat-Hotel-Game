import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../enums/cat_state.dart';
import '../../models/cat_model.dart';

class PatienceBarComponent extends PositionComponent {
  PatienceBarComponent({required this.cat}) : super(size: Vector2(110, 10));

  final CatModel cat;
  final Paint _backgroundPaint = Paint()..color = const Color(0x443D2F2F);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (cat.state != CatState.waiting && cat.state != CatState.selected) {
      return;
    }
    final progress = (cat.patience / 100).clamp(0, 1);
    final color = progress > 0.55
        ? const Color(0xFF65C466)
        : progress > 0.25
        ? const Color(0xFFFFB648)
        : const Color(0xFFE95B5B);
    final foregroundPaint = Paint()..color = color;
    final background = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(5),
    );
    final foreground = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x * progress, size.y),
      const Radius.circular(5),
    );
    canvas
      ..drawRRect(background, _backgroundPaint)
      ..drawRRect(foreground, foregroundPaint);
  }
}
