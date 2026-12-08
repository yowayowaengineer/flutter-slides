// 自己紹介2（集合写真＋右上の丸い顔写真）を、タップしたらプロフィールが
// 出ることを確かめる。16:9 と、縦が詰まったブラウザの窓の両方で試す。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_kit/slide_kit.dart';

void main() {
  for (final size in const [Size(1920, 1080), Size(1536, 830)]) {
    testWidgets('自己紹介2: タップでプロフィールが出る ($size)', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(SlideDeckApp(slides: [AbsentPhotoIntroSlide()]));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);

      await tester.tapAt(size.center(Offset.zero));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text(SpeakerProfile.yowayowa.name), findsOneWidget);

      // スポットライトを閉じて、残りのアニメーションを終わらせる。
      await tester.tap(find.text('閉じる'));
      await tester.pump(const Duration(seconds: 2));
    });
  }
}
