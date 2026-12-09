import 'package:flutter/widgets.dart';

/// スライドを組んでいるキャンバスの大きさ（拡大縮小する前の大きさ）。
///
/// [SlideDeckApp] はスライドを 1920x1080 の固定サイズで組んで、画面に合わせて
/// 拡大縮小する。そのため `MediaQuery` の画面サイズとスライドの大きさは一致
/// しない（16:10 のノートや 125% 表示では画面の論理幅が 1920 より狭い）。
/// スライドの中で「スライドの右端」などを計算したいときは、画面ではなく
/// ここで渡される大きさを使う。
class SlideCanvas extends InheritedWidget {
  const SlideCanvas({super.key, required this.size, required super.child});

  /// 拡大縮小する前のスライドの大きさ。
  final Size size;

  /// 祖先の [SlideCanvas] の大きさ。無ければ（スライドを画面いっぱいに広げる
  /// 設定のとき）画面の大きさ。
  static Size sizeOf(BuildContext context) {
    final canvas = context.dependOnInheritedWidgetOfExactType<SlideCanvas>();
    return canvas?.size ?? MediaQuery.sizeOf(context);
  }

  @override
  bool updateShouldNotify(SlideCanvas oldWidget) => size != oldWidget.size;
}
