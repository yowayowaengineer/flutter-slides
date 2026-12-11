// 「ブラウザと同じ見た目を、標準で書くと…」のスライドの左側のコードが、
// パッケージの 1 行と本当に同じグラデーションになるかを確かめる。
// 下の ToBottomRight は、スライドに載せたコードと同じもの。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

class ToBottomRight extends LinearGradient {
  const ToBottomRight({required super.colors});

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) =>
      resolve(rect).createShader(rect, textDirection: textDirection);

  /// スライドの createShader の中身。テストで begin / end を見るために分けた。
  LinearGradient resolve(Rect rect) {
    final w = rect.width, h = rect.height;
    final dir = Offset(h, w) / Offset(h, w).distance;
    final len = (w * dir.dx).abs() + (h * dir.dy).abs();
    final end = dir * (len / 2);
    return LinearGradient(
      begin: Alignment(-end.dx / (w / 2), -end.dy / (h / 2)),
      end: Alignment(end.dx / (w / 2), end.dy / (h / 2)),
      colors: colors,
    );
  }
}

void main() {
  const sizes = [Size(300, 100), Size(100, 300), Size(200, 200), Size(26, 16)];
  for (final size in sizes) {
    test('$size で 1 行と同じ begin / end になる', () {
      final rect = Offset.zero & size;
      final mine = const ToBottomRight(
        colors: [Color(0xFFEF97B0), Color(0xFF5EC9F7)],
      ).resolve(rect);
      final css = (linearGradient('to bottom right, #EF97B0, #5EC9F7')
              as CssLinearGradient)
          .resolve(size);

      final cssBegin = css.begin as Alignment;
      final cssEnd = css.end as Alignment;
      final myBegin = mine.begin as Alignment;
      final myEnd = mine.end as Alignment;
      expect(myBegin.x, closeTo(cssBegin.x, 1e-9));
      expect(myBegin.y, closeTo(cssBegin.y, 1e-9));
      expect(myEnd.x, closeTo(cssEnd.x, 1e-9));
      expect(myEnd.y, closeTo(cssEnd.y, 1e-9));
      expect(css.colors, mine.colors);
    });
  }
}
