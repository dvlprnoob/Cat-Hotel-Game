import 'package:flutter/material.dart';

import 'floating_text_component.dart';

class ComboEffectComponent extends FloatingTextComponent {
  ComboEffectComponent({required int combo, required super.position})
    : super(
        text: 'COMBO x$combo!',
        color: const Color(0xFFFF8A55),
        fontSize: 28,
        lifetime: 1.15,
        riseSpeed: 34,
      );
}
