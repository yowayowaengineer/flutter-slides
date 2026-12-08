// デッキ全体を起動し、→ キーで最後のスライドまで送れることを確かめる。
// 実演スライドでは、文字入力中の → がスライド送りにならないことも確かめる。
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css_revival/slides/demos.dart';
import 'package:gradient_like_css_revival/slides/slides.dart';
import 'package:slide_kit/slide_kit.dart';

void main() {
  testWidgets('→ キーで最後のスライドまで送れる', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(SlideDeckApp(slides: slides));
    await tester.pump(const Duration(seconds: 1));

    var checkedDemo = false;
    for (var i = 1; i < slides.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: '${i + 1} 枚目');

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
  });
}
