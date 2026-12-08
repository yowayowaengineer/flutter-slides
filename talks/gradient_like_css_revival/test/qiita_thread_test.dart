// Qiita のコメント欄スライド。コメントを 0〜5 件出した状態で崩れないか、
// クリック・→ で 1 件ずつ増えるかを確かめる。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css_revival/slides/qiita_thread.dart';
import 'package:slide_kit/slide_kit.dart';

void main() {
  for (var count = 0; count <= qiitaComments.length; count++) {
    testWidgets('コメント $count 件で例外もはみ出しもない', (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            backgroundColor: AppColors.deckBackground,
            body: Center(
              child: SizedBox(
                width: 1888,
                height: 960,
                child: QiitaThreadContent(visibleCount: count),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      for (var i = 0; i < count; i++) {
        expect(find.text(qiitaComments[i].author), findsWidgets);
      }
    });
  }

  // 次のスライドのフッターは歩き続けるので、pumpAndSettle ではなく時間で進める。
  testWidgets('クリックと → でコメントが 1 件ずつ出る', (tester) async {
    tester.view.physicalSize = const Size(1536, 830);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SlideDeckApp(
        slides: [
          QiitaThreadSlide(),
          const BigMessageLayout(message: 'next').asSlide('/next'),
        ],
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('@shinriyo'), findsNothing);

    // 中身の余白をタップしても、外側の GestureDetector（opaque）が受け取る。
    await tester.tap(find.byType(QiitaThreadContent), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('@shinriyo'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('@azukisiromochi(あずきしろもち)'), findsOneWidget);

    for (var i = 2; i < qiitaComments.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('next'), findsNothing);
    expect(
      find.textContaining('角度よくわかりませんね', findRichText: true),
      findsOneWidget,
    );

    // 最後のコメントのあとの → で次のスライドへ（切り替えを待つ）。
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('next'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('ハイライトしても文字は 1 文字も変わらない', () {
    for (final comment in qiitaComments) {
      for (final block in comment.blocks.whereType<CommentCode>()) {
        final joined = highlightCode(block.code).map((s) => s.text).join();
        expect(joined, block.code);
      }
    }
  });
}
