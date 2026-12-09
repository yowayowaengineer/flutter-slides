import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../footer/walking_footer.dart';
import '../theme/slide_theme.dart';
import 'slide_canvas.dart';

/// 各登壇アプリのルートウィジェット。
///
/// flutter_deck の [FlutterDeckApp] を共通の設定（テーマ・歩くフッター・
/// キーボードショートカット・デザインサイズ 1920x1080）でラップする。
/// 登壇側は基本これに [slides] を渡すだけでよい。
///
/// スライドは既定で 16:9（1920x1080）の固定サイズで組み、画面に合わせて
/// 拡大縮小する。16:10 のノートやブラウザのバーで縦が詰まった窓では、
/// 上下（または左右）に余白が付くだけで、レイアウトははみ出さない。
///
/// ```dart
/// void main() => runApp(SlideDeckApp(slides: slides));
/// ```
class SlideDeckApp extends StatelessWidget {
  const SlideDeckApp({
    super.key,
    required this.slides,
    this.lightTheme,
    this.darkTheme,
    this.footer = const WalkingFooter(),
    this.designSize = const Size(1920, 1080),
    this.showSlideNumbers = true,
    this.transition = const FlutterDeckTransition.fade(),
    this.slideSize,
  });

  /// 表示するスライド一覧。
  final List<FlutterDeckSlideWidget> slides;

  /// ライトテーマ（省略時は [SlideTheme.light]）。
  final FlutterDeckThemeData? lightTheme;

  /// ダークテーマ（省略時は [SlideTheme.dark]）。
  final FlutterDeckThemeData? darkTheme;

  /// フッターウィジェット。既定は [WalkingFooter]。`null` で無効化。
  final Widget? footer;

  /// ScreenUtil の基準デザインサイズ。
  final Size designSize;

  /// フッターにスライド番号を出すか。
  final bool showSlideNumbers;

  /// スライド遷移アニメーション。
  final FlutterDeckTransition transition;

  /// スライドの大きさ。省略時は [defaultSlideSize]（16:9 の 1920x1080 を
  /// 画面に合わせて拡大縮小）。画面いっぱいに広げたいときは
  /// `FlutterDeckSlideSize.responsive()` を渡す（その場合、16:9 以外の画面で
  /// はみ出さないかは各スライド側で面倒を見ること）。
  final FlutterDeckSlideSize? slideSize;

  /// 既定のスライドの大きさ。slide_kit の部品はこの大きさを前提に組んでいる。
  static final defaultSlideSize = FlutterDeckSlideSize.fromAspectRatio(
    aspectRatio: const FlutterDeckAspectRatio.ratio16x9(),
    resolution: const FlutterDeckResolution.fhd(),
  );

  /// [defaultSlideSize] で組むときのスライドの大きさ（拡大縮小する前）。
  static const defaultCanvasSize = Size(1920, 1080);

  @override
  Widget build(BuildContext context) {
    final light = lightTheme ?? SlideTheme.light();
    final dark = darkTheme ?? SlideTheme.dark();

    final deck = ScreenUtilInit(
      designSize: designSize,
      builder: (context, child) => FlutterDeckApp(
        slides: slides,
        lightTheme: light,
        darkTheme: dark,
        configuration: FlutterDeckConfiguration(
          slideSize: slideSize ?? defaultSlideSize,
          transition: transition,
          controls: const FlutterDeckControlsConfiguration(
            presenterToolbarVisible: true,
            gestures: FlutterDeckGesturesConfiguration.mobileOnly(),
            shortcuts: FlutterDeckShortcutsConfiguration(
              enabled: true,
              nextSlide: {SingleActivator(LogicalKeyboardKey.arrowRight)},
              previousSlide: {SingleActivator(LogicalKeyboardKey.arrowLeft)},
              toggleMarker: {
                SingleActivator(
                  LogicalKeyboardKey.keyM,
                  control: true,
                  meta: true,
                ),
              },
              toggleNavigationDrawer: {
                SingleActivator(
                  LogicalKeyboardKey.period,
                  control: true,
                  meta: true,
                ),
              },
            ),
          ),
          footer: FlutterDeckFooterConfiguration(
            showSlideNumbers: showSlideNumbers,
            widget: footer ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );

    // 既定の固定サイズで組むときは、フッターなどが画面ではなくスライドの
    // 大きさで位置を計算できるように、キャンバスの大きさを渡しておく。
    if (slideSize != null) return deck;
    return SlideCanvas(size: defaultCanvasSize, child: deck);
  }
}
