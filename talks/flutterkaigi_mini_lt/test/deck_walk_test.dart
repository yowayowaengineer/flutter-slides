// デッキ全体を起動し、→ キーで最後のスライドまで送れることを確かめる。
// 16:9 だけでなく、16:10 のノートや縦が詰まったブラウザの窓でも試し、
// どれかのスライドがはみ出すと失敗する。
//
// あるあるの「画像が読み込めない」はわざと存在しない画像を読むネタなので、
// その画像の読み込みエラーだけは許す。
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterkaigi_mini_lt/slides/slides.dart';
import 'package:slide_kit/slide_kit.dart';

/// ネタとして、わざと置いていない画像。
const _intentionallyMissingAsset = 'assets/images/dashumaru_typo.png';

/// 試す画面の大きさ（論理ピクセル）。
const windowSizes = {
  '16:9 フル HD': Size(1920, 1080),
  '16:10 1920x1200': Size(1920, 1200),
  '16:10 1440x900': Size(1440, 900),
  'ブラウザの窓（16:10 からバーの分だけ低い）': Size(1536, 830),
};

void main() {
  for (final MapEntry(key: name, value: size) in windowSizes.entries) {
    testWidgets('→ キーで最後のスライドまで送れる: $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final deck = slides;
      await tester.pumpWidget(SlideDeckApp(slides: deck));
      await tester.pump(const Duration(seconds: 1));

      for (var i = 1; i < deck.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 4));
        final error = tester.takeException();
        if (error != null && '$error'.contains(_intentionallyMissingAsset)) {
          continue;
        }
        expect(error, isNull, reason: '$size の ${i + 1} 枚目');
      }
    });
  }
}
