import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../enums/service_type.dart';

class RequestBubbleComponent extends PositionComponent {
  RequestBubbleComponent({
    ServiceType? serviceType,
    ServiceType? Function()? serviceTypeProvider,
    this.isVisible,
  }) : assert(serviceType != null || serviceTypeProvider != null),
       _serviceType = serviceType,
       _serviceTypeProvider = serviceTypeProvider,
       super(size: Vector2(74, 34));

  final ServiceType? _serviceType;
  final ServiceType? Function()? _serviceTypeProvider;
  final bool Function()? isVisible;
  final Paint _bubblePaint = Paint()..color = Colors.white;
  final Paint _borderPaint = Paint()
    ..color = const Color(0xFF5D4A44)
    ..strokeWidth = 2
    ..style = PaintingStyle.stroke;

  ServiceType? get displayedServiceType =>
      _serviceTypeProvider?.call() ?? _serviceType;

  String _label(ServiceType serviceType) => switch (serviceType) {
    ServiceType.feeding => 'FOOD',
    ServiceType.cleaning => 'CLEAN',
    ServiceType.playing => 'PLAY',
  };

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (!(isVisible?.call() ?? true)) {
      return;
    }
    final serviceType = displayedServiceType;
    if (serviceType == null) {
      return;
    }
    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(12),
    );
    canvas
      ..drawRRect(bubble, _bubblePaint)
      ..drawRRect(bubble, _borderPaint);

    _drawIcon(canvas, serviceType);
    final textPainter = TextPainter(
      text: TextSpan(
        text: _label(serviceType),
        style: const TextStyle(
          color: Color(0xFF5D4A44),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(28, 9));
  }

  void _drawIcon(Canvas canvas, ServiceType serviceType) {
    final paint = Paint()..color = const Color(0xFFB86F52);
    switch (serviceType) {
      case ServiceType.feeding:
        canvas.drawCircle(const Offset(16, 17), 7, paint);
      case ServiceType.cleaning:
        canvas
          ..drawRect(const Rect.fromLTWH(14, 8, 3, 13), paint)
          ..drawRect(const Rect.fromLTWH(10, 20, 11, 5), paint);
      case ServiceType.playing:
        canvas.drawCircle(const Offset(16, 17), 8, paint);
        canvas.drawCircle(
          const Offset(13, 14),
          2,
          Paint()..color = Colors.white,
        );
    }
  }
}
