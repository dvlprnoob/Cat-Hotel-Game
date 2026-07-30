import 'package:flutter/material.dart';

import 'floating_text_component.dart';

class CoinEffectComponent extends FloatingTextComponent {
  CoinEffectComponent({required int reward, required super.position})
    : super(
        text: '+$reward COINS',
        color: const Color(0xFFFFC857),
        fontSize: 21,
        lifetime: 1.1,
        riseSpeed: 44,
      );
}
