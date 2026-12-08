// 自己紹介2（集合写真＋右上の丸い顔写真）が、クリックや → で
// 丸い写真 → プロフィールの順に出ることを確かめる。
// 16:9 と、縦が詰まったブラウザの窓の両方で試す。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slide_kit/slide_kit.dart';

double _opacity(WidgetTester tester, Key key) =>
    tester.widget<AnimatedOpacity>(find.byKey(key)).opacity;

void main() {
  for (final size in const [Size(1920, 1080), Size(1536, 830)]) {
    testWidgets('自己紹介2: クリックで丸い写真、もう 1 回でプロフィール ($size)', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        SlideDeckApp(
          slides: [
            AbsentPhotoIntroSlide(),
            const BigMessageLayout(message: 'next').asSlide('/next'),
          ],
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(_opacity(tester, AbsentPhotoIntroSlide.faceKey), 0);
      expect(_opacity(tester, AbsentPhotoIntroSlide.profileKey), 0);

      // クリックで丸い写真が出る。
      await tester.tapAt(size.center(Offset.zero));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(_opacity(tester, AbsentPhotoIntroSlide.faceKey), 1);
      expect(_opacity(tester, AbsentPhotoIntroSlide.profileKey), 0);

      // → でプロフィールが出る。
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(_opacity(tester, AbsentPhotoIntroSlide.profileKey), 1);
      expect(find.text(SpeakerProfile.yowayowa.name), findsOneWidget);

      // もう 1 回で次のスライドへ。
      await tester.tapAt(size.center(Offset.zero));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('next'), findsOneWidget);
    });
  }
}
