import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../controllers/service_controller.dart';
import '../../models/facility_model.dart';

class ServiceProgressComponent extends PositionComponent {
  ServiceProgressComponent({
    required this.facility,
    required this.serviceController,
  }) : super(size: Vector2(140, 12));

  final FacilityModel facility;
  final ServiceController serviceController;
  final Paint _backgroundPaint = Paint()..color = const Color(0x553D3030);
  final Paint _progressPaint = Paint()..color = const Color(0xFF56C596);

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final catId = facility.activeCatId;
    if (catId == null) {
      return;
    }
    final progress = serviceController.progressForCat(catId);
    final background = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      const Radius.circular(6),
    );
    final foreground = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x * progress, size.y),
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(background, _backgroundPaint)
      ..drawRRect(foreground, _progressPaint);

    final painter = TextPainter(
      text: TextSpan(
        text: '${(progress * 100).round()}%',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset((size.x - painter.width) / 2, (size.y - painter.height) / 2),
    );
  }
}
