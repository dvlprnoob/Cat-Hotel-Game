import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../../enums/cat_state.dart';
import '../../models/cat_model.dart';
import 'patience_bar_component.dart';
import 'request_bubble_component.dart';

class CatComponent extends PositionComponent
    with TapCallbacks
    implements OpacityProvider {
  CatComponent({
    required this.cat,
    required Vector2 position,
    required void Function(String catId) onPressed,
  }) : _onPressed = onPressed,
       _targetPosition = position.clone(),
       _lastState = cat.state,
       super(
         position: position,
         size: Vector2(140, 128),
         anchor: Anchor.center,
         priority: 10,
       );

  final CatModel cat;
  final void Function(String catId) _onPressed;
  Vector2 _targetPosition;
  CatState _lastState;
  MoveEffect? _moveEffect;
  ScaleEffect? _scaleEffect;
  double _elapsed = 0;
  bool _isExiting = false;
  double _opacity = 1;

  @override
  double get opacity => _opacity;

  @override
  set opacity(double value) {
    _opacity = value.clamp(0, 1);
  }

  Color get _catColor => switch (cat.variant) {
    'orange' => const Color(0xFFFFA95C),
    'grey' => const Color(0xFF9AA6B2),
    _ => const Color(0xFFF7F4EF),
  };

  void moveTo(Vector2 target) {
    if ((_targetPosition - target).length2 < 0.25) {
      return;
    }
    _targetPosition = target.clone();
    _moveEffect?.removeFromParent();
    final distance = (position - target).length;
    final duration = (distance / 700).clamp(0.18, 0.45).toDouble();
    final effect = MoveEffect.to(
      target,
      EffectController(duration: duration, curve: Curves.easeOutCubic),
    );
    _moveEffect = effect;
    add(effect);
  }

  void startExit({required VoidCallback onComplete}) {
    if (_isExiting) {
      return;
    }
    _isExiting = true;
    add(
      MoveEffect.by(
        Vector2(80, -12),
        EffectController(duration: 0.55, curve: Curves.easeIn),
      ),
    );
    add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.55),
        onComplete: onComplete,
      ),
    );
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      RequestBubbleComponent(
        serviceTypeProvider: () => cat.currentRequestedService,
        isVisible: () =>
            cat.state == CatState.waiting || cat.state == CatState.selected,
      )..position = Vector2(33, -18),
    );
    add(PatienceBarComponent(cat: cat)..position = Vector2(15, 115));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (cat.state != _lastState) {
      _handleStateChanged(cat.state);
      _lastState = cat.state;
    }
  }

  void _handleStateChanged(CatState state) {
    _scaleEffect?.removeFromParent();
    if (state == CatState.completed) {
      add(
        SequenceEffect([
          ScaleEffect.to(
            Vector2.all(1.14),
            EffectController(duration: 0.12, curve: Curves.easeOut),
          ),
          ScaleEffect.to(
            Vector2.all(1),
            EffectController(duration: 0.15, curve: Curves.easeIn),
          ),
        ]),
      );
      return;
    }

    final targetScale = state == CatState.selected ? 1.08 : 1.0;
    final scaleEffect = ScaleEffect.to(
      Vector2.all(targetScale),
      EffectController(duration: 0.18, curve: Curves.easeOutBack),
    );
    _scaleEffect = scaleEffect;
    add(scaleEffect);

    if (state == CatState.angry) {
      add(
        SequenceEffect([
          RotateEffect.by(0.08, EffectController(duration: 0.06)),
          RotateEffect.by(-0.16, EffectController(duration: 0.1)),
          RotateEffect.by(0.08, EffectController(duration: 0.06)),
        ], repeatCount: 2),
      );
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final idleState =
        cat.state == CatState.waiting || cat.state == CatState.selected;
    final bob = idleState ? math.sin(_elapsed * 3) * 1.6 : 0.0;
    canvas
      ..save()
      ..translate(0, bob);

    final selected = cat.state == CatState.selected;
    final angry = cat.state == CatState.angry;
    final completed = cat.state == CatState.completed;
    if (selected) {
      canvas.drawCircle(
        const Offset(70, 61),
        56,
        Paint()
          ..color = _withOpacity(const Color(0x3344A5FF))
          ..style = PaintingStyle.fill,
      );
    }

    final bodyColor = angry ? const Color(0xFFE96868) : _catColor;
    final bodyPaint = Paint()..color = _withOpacity(bodyColor);
    final outlinePaint = Paint()
      ..color = _withOpacity(
        selected ? const Color(0xFF44A5FF) : const Color(0xFF5D4037),
      )
      ..strokeWidth = selected ? 5 : 3
      ..style = PaintingStyle.stroke;

    _drawTail(canvas, bodyPaint, outlinePaint);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(32, 56, 78, 45),
      const Radius.circular(24),
    );
    canvas
      ..drawRRect(body, bodyPaint)
      ..drawRRect(body, outlinePaint);

    final leftEar = Path()
      ..moveTo(43, 33)
      ..lineTo(47, 7)
      ..lineTo(62, 27)
      ..close();
    final rightEar = Path()
      ..moveTo(78, 27)
      ..lineTo(94, 7)
      ..lineTo(98, 34)
      ..close();
    canvas
      ..drawPath(leftEar, bodyPaint)
      ..drawPath(rightEar, bodyPaint)
      ..drawPath(leftEar, outlinePaint)
      ..drawPath(rightEar, outlinePaint)
      ..drawCircle(const Offset(70, 43), 31, bodyPaint)
      ..drawCircle(const Offset(70, 43), 31, outlinePaint);

    _drawFace(canvas, angry: angry, completed: completed);
    _drawName(canvas, angry: angry, completed: completed);
    canvas.restore();
  }

  void _drawTail(Canvas canvas, Paint fill, Paint outline) {
    final tailSwing = math.sin(_elapsed * 2.2) * 12;
    final tail = Path()
      ..moveTo(105, 75)
      ..cubicTo(132, 70, 129, 42 + tailSwing, 119, 39 + tailSwing);
    final tailFill = Paint()
      ..color = fill.color
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final tailOutline = Paint()
      ..color = outline.color
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas
      ..drawPath(tail, tailOutline)
      ..drawPath(tail, tailFill);
  }

  void _drawFace(
    Canvas canvas, {
    required bool angry,
    required bool completed,
  }) {
    final facePaint = Paint()
      ..color = _withOpacity(const Color(0xFF3D3030))
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final blinking = (_elapsed % 3.4) > 3.22 && !angry;
    if (blinking || completed) {
      canvas
        ..drawLine(const Offset(55, 42), const Offset(62, 42), facePaint)
        ..drawLine(const Offset(78, 42), const Offset(85, 42), facePaint);
    } else {
      final eyeFill = Paint()..color = facePaint.color;
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: const Offset(58, 42),
            width: 6,
            height: angry ? 5 : 9,
          ),
          eyeFill,
        )
        ..drawOval(
          Rect.fromCenter(
            center: const Offset(82, 42),
            width: 6,
            height: angry ? 5 : 9,
          ),
          eyeFill,
        );
    }

    if (angry) {
      canvas
        ..drawLine(const Offset(51, 34), const Offset(63, 38), facePaint)
        ..drawLine(const Offset(77, 38), const Offset(89, 34), facePaint)
        ..drawArc(
          const Rect.fromLTWH(63, 53, 14, 9),
          math.pi,
          math.pi,
          false,
          facePaint,
        );
    } else {
      canvas.drawArc(
        const Rect.fromLTWH(63, 49, 14, 11),
        0,
        math.pi,
        false,
        facePaint,
      );
    }
  }

  void _drawName(
    Canvas canvas, {
    required bool angry,
    required bool completed,
  }) {
    final suffix = completed
        ? ' ♥'
        : angry
        ? ' !'
        : '';
    final painter = TextPainter(
      text: TextSpan(
        text: '${cat.name}$suffix',
        style: TextStyle(
          color: _withOpacity(const Color(0xFF3D3030)),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 110);
    painter.paint(canvas, Offset((size.x - painter.width) / 2, 97));
  }

  Color _withOpacity(Color color) {
    return color.withValues(alpha: opacity);
  }

  @override
  void onTapDown(TapDownEvent event) {
    _onPressed(cat.id);
  }
}
