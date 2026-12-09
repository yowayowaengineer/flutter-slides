// フッターを歩くキャラクターの折り返し位置が、画面（ウィンドウ）の大きさに
// よらず、スライドの上で同じ場所になるかを確かめる。
//
// スライドは 1920x1080 で組んで画面に合わせて縮小するので、16:10 のノートでも
// 「スライドの右端から 100」の位置で折り返すのが正しい。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_kit/slide_kit.dart';

const _windowSizes = {
  '16:9 フル HD': Size(1920, 1080),
  '16:10 1920x1200': Size(1920, 1200),
  '16:10 1440x900': Size(1440, 900),
  '16:10 1280x800': Size(1280, 800),
  '16:10 1536x960（125% 表示）': Size(1536, 960),
};

const _logo =
    AssetImage('assets/images/logo_512x512.png', package: 'slide_kit');
const _idle = AssetImage('assets/images/player-idle.png', package: 'slide_kit');

Finder _image(ImageProvider provider) => find.byWidgetPredicate(
      (widget) => widget is Image && widget.image == provider,
    );

void main() {
  for (final entry in _windowSizes.entries) {
    testWidgets('キャラクターの右端の位置がスライド上で同じ: ${entry.key}', (
      tester,
    ) async {
      final window = entry.value;
      tester.view.physicalSize = window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        SlideDeckApp(
          slides: [
            const BigMessageLayout(message: 'first').asSlide('/first'),
            const BigMessageLayout(message: 'second').asSlide('/second'),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final logo = tester.getRect(_image(_logo));
      final character = tester.getRect(_image(_idle));
      // ロゴは 40x40 で描いているので、実際の幅から縮小率がわかる。
      final scale = logo.width / 40;

      // 1 枚目では右端で止まっている。ロゴの箱の左から 1920 − 100 の位置。
      expect((character.left - logo.left) / scale, closeTo(1820, 0.5));
      expect((character.top - logo.top) / scale, closeTo(-10.8, 0.5));
      // 画面の外にははみ出さない。
      expect(character.right, lessThanOrEqualTo(window.width + 0.5));
      expect(tester.takeException(), isNull);
    });
  }
}
