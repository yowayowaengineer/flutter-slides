import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

// ══════════ この登壇で使うグラデーション ══════════
//
// デッキ自体が gradient_like_css 2.0.0 の実演になるよう、グラデーションは
// できるだけ CSS の文字列のまま書く。

/// 岡山.Flutter のグラデ（slide_kit の `AppColors.primaryGradient` と同じ色）を
/// CSS で書いたもの。タイトル・決め台詞・Thanks に使う。
final okayamaGradient = linearGradient(
  'linear-gradient(to bottom right, #EF97B0, #5EC9F7)',
);

/// 上の CSS そのもの。スライドに「この色はこの 1 行」と見せるために使う。
const okayamaGradientCss = 'linear-gradient(to bottom right, #EF97B0, #5EC9F7)';

/// 放置していた 4 年半を表す、くすんだグラデ（つかみ用）。
final dustyGradient = linearGradient(
  'linear-gradient(160deg, #3A3F47 0%, #20242B 70%, #16191F 100%)',
);

/// Qiita のコメントで shinriyo さんが挙げてくれた、デザインツールの CSS（300×300）。
const goldCss =
    'linear-gradient(162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%, #F1DDC3 83.52%)';

/// 同じく shinriyo さんの例。26×16 の長方形で使われていたもの。
const redCss = 'linear-gradient(27.61deg, #FF0000 23.93%, #FF6883 91.87%)';

// ══════════ 1.x の描き方の再現 ══════════

/// 1.x（〜1.1.0）が角度から作っていた [LinearGradient] を再現する。
///
/// 1.x は角度を [Alignment] に変換していた。[Alignment] は箱の大きさに対する
/// 割合なので、正方形でない箱では傾きが CSS とずれる。2.0.0 は描画時に箱の
/// 大きさを受け取り、CSS と同じ計算で描くことでこれを直した。
///
/// 1.x の `_degreesToAlignment` と同じ計算（角度 - 90 度の cos / sin を、
/// 大きい方が 1 になるよう拡大）をしている。
LinearGradient legacyLinearGradient(
  double angle, {
  required List<Color> colors,
  required List<double> stops,
}) {
  final radians = (angle - 90) / 180 * math.pi;
  final x = math.cos(radians);
  final y = math.sin(radians);
  final scale = 1 / math.max(x.abs(), y.abs());
  final end = Alignment(x * scale, y * scale);
  return LinearGradient(
    begin: -end,
    end: end,
    colors: colors,
    stops: stops,
  );
}
