import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../../controllers/service_controller.dart';
import '../../enums/service_type.dart';
import '../../models/facility_model.dart';
import 'service_progress_component.dart';

class FacilityComponent extends PositionComponent with TapCallbacks {
  FacilityComponent({
    required this.facility,
    required this.serviceController,
    required Vector2 position,
    required void Function(String facilityId) onPressed,
  }) : _onPressed = onPressed,
       super(
         position: position,
         size: Vector2(170, 110),
         anchor: Anchor.center,
         priority: 5,
       );

  final FacilityModel facility;
  final ServiceController serviceController;
  final void Function(String facilityId) _onPressed;
  double _elapsed = 0;
  bool _isPlayingFeedback = false;

  Vector2 get servicePosition => position - Vector2(0, 118);

  void showInvalidFeedback() {
    if (_isPlayingFeedback) {
      return;
    }
    _isPlayingFeedback = true;
    add(
      SequenceEffect(
        [
          RotateEffect.by(0.05, EffectController(duration: 0.05)),
          RotateEffect.by(-0.1, EffectController(duration: 0.08)),
          RotateEffect.by(0.05, EffectController(duration: 0.05)),
        ],
        repeatCount: 2,
        onComplete: () {
          angle = 0;
          _isPlayingFeedback = false;
        },
      ),
    );
  }

  void playCompletionEffect() {
    add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2.all(1.08),
          EffectController(duration: 0.12, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          Vector2.all(1),
          EffectController(duration: 0.16, curve: Curves.easeIn),
        ),
      ]),
    );
  }

  String get _label => switch (facility.serviceType) {
    ServiceType.feeding => 'FOOD STATION',
    ServiceType.cleaning => 'CLEANING',
    ServiceType.playing => 'PLAY ZONE',
  };

  Color get _color => switch (facility.serviceType) {
    ServiceType.feeding => const Color(0xFFFFC857),
    ServiceType.cleaning => const Color(0xFF70C1E8),
    ServiceType.playing => const Color(0xFFB78BE3),
  };

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      ServiceProgressComponent(
        facility: facility,
        serviceController: serviceController,
      )..position = Vector2(15, 86),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final bodyPaint = Paint()
      ..color = facility.isAvailable ? _color : _color.withValues(alpha: 0.6);
    final borderPaint = Paint()
      ..color = facility.isAvailable
          ? const Color(0xFF5D4A44)
          : Color.lerp(
              const Color(0xFF5D4A44),
              Colors.white,
              (math.sin(_elapsed * 6) + 1) / 2,
            )!
      ..strokeWidth = facility.isAvailable ? 3 : 5
      ..style = PaintingStyle.stroke;
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 170, 78),
      const Radius.circular(18),
    );
    canvas
      ..drawRRect(body, bodyPaint)
      ..drawRRect(body, borderPaint);

    _drawServiceIcon(canvas);

    final textPainter = TextPainter(
      text: TextSpan(
        text: facility.isAvailable ? _label : '$_label • BUSY',
        style: const TextStyle(
          color: Color(0xFF3D3030),
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset((size.x - textPainter.width) / 2, 50));
  }

  void _drawServiceIcon(Canvas canvas) {
    final iconPaint = Paint()..color = const Color(0xFF5D4037);
    switch (facility.serviceType) {
      case ServiceType.feeding:
        final bowl = RRect.fromRectAndRadius(
          const Rect.fromLTWH(61, 18, 48, 20),
          const Radius.circular(10),
        );
        canvas
          ..drawCircle(const Offset(73, 17), 5, iconPaint)
          ..drawCircle(const Offset(85, 14), 5, iconPaint)
          ..drawCircle(const Offset(97, 17), 5, iconPaint)
          ..drawRRect(bowl, iconPaint);
      case ServiceType.cleaning:
        canvas
          ..drawRect(const Rect.fromLTWH(81, 10, 7, 31), iconPaint)
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(66, 35, 37, 10),
              const Radius.circular(4),
            ),
            iconPaint,
          );
      case ServiceType.playing:
        canvas
          ..drawCircle(const Offset(85, 28), 17, iconPaint)
          ..drawCircle(const Offset(79, 23), 4, Paint()..color = _color);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    _onPressed(facility.id);
  }
}
