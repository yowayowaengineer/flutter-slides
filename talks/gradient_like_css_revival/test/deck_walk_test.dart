// デッキ全体を起動し、→ キーで最後のスライドまで送れることを確かめる。
// 実演スライドでは、文字入力中の → がスライド送りにならないことも確かめる。
//
// 画面の大きさは 16:9 だけでなく、16:10 のノートや、ブラウザのバーで縦が
// 詰まった窓でも試す。どれかのスライドがはみ出すと失敗する。
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css_revival/slides/demos.dart';
import 'package:gradient_like_css_revival/slides/slides.dart';
import 'package:slide_kit/slide_kit.dart';

/// 試す画面の大きさ（論理ピクセル）。
const windowSizes = {
  '16:9 フル HD': Size(1920, 1080),
  '16:10 1920x1200': Size(1920, 1200),
  '16:10 1536x960（125% 表示）': Size(1536, 960),
  '16:10 1440x900': Size(1440, 900),
  '16:10 1280x800': Size(1280, 800),
  'ブラウザの窓（16:10 からバーの分だけ低い）': Size(1536, 830),
  '16:9 1280x720': Size(1280, 720),
};

void main() {
  for (final MapEntry(key: name, value: size) in windowSizes.entries) {
    testWidgets('→ キーで最後のスライドまで送れる: $name', (tester) async {
      await _walk(tester, size);
    });
  }
}

Future<void> _walk(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(SlideDeckApp(slides: slides));
  await tester.pump(const Duration(seconds: 1));

  // スライドの途中で段階表示（steps）があるので、Thanks に着くまで → を押す。
  var checkedDemo = false;
  final maxPresses = slides.length + 10;
  for (var press = 1; press <= maxPresses; press++) {
    if (find.text('Thanks!!').evaluate().isNotEmpty) break;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull, reason: '$size の $press 回目の →');

    if (!checkedDemo && find.byType(CssPlayground).evaluate().isNotEmpty) {
      checkedDemo = true;
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.byType(CssPlayground),
        findsOneWidget,
        reason: '文字入力中の → でスライドが送られてしまった',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
    }
  }

  expect(checkedDemo, isTrue);
  expect(find.text('Thanks!!'), findsOneWidget);
}
