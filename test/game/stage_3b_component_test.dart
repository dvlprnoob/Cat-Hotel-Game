import 'package:cat_hotel_rush/game/enums/service_type.dart';
import 'package:cat_hotel_rush/game/models/cat_model.dart';
import 'package:cat_hotel_rush/game/views/components/cat_component.dart';
import 'package:cat_hotel_rush/game/views/components/coin_effect_component.dart';
import 'package:cat_hotel_rush/game/views/components/combo_effect_component.dart';
import 'package:cat_hotel_rush/game/views/components/floating_text_component.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CatComponent clamps opacity and uses MoveEffect for movement', () {
    final component = CatComponent(
      cat: CatModel(
        id: 'cat-1',
        name: 'Milo',
        requestedService: ServiceType.feeding,
        variant: 'orange',
      ),
      position: Vector2.zero(),
      onPressed: (_) {},
    );

    component.opacity = 2;
    expect(component.opacity, 1);
    component.opacity = -1;
    expect(component.opacity, 0);

    component.moveTo(Vector2(100, 50));
    expect(component.children.whereType<MoveEffect>(), hasLength(1));
  });

  test('FloatingTextComponent reports animation progress', () {
    final component = FloatingTextComponent(
      text: 'Bukan layanan ini',
      position: Vector2.zero(),
      lifetime: 2,
    );

    component.update(0.5);

    expect(component.progress, closeTo(0.25, 0.001));
    expect(component.position.y, lessThan(0));
  });

  test('coin and combo effects expose the expected feedback text', () {
    final coin = CoinEffectComponent(reward: 32, position: Vector2.zero());
    final combo = ComboEffectComponent(combo: 4, position: Vector2.zero());

    expect(coin.text, '+32 COINS');
    expect(combo.text, 'COMBO x4!');
  });
}
