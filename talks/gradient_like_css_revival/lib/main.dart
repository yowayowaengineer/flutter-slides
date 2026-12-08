import 'package:flutter/material.dart';
import 'package:slide_kit/slide_kit.dart';

import 'slides/slides.dart';

void main() {
  runApp(
    SlideDeckApp(
      slides: slides,
      // 持ち時間 20 分で 1 往復する。2 枚目に進んだ時点から歩き出す。
      footer: const WalkingFooter(lapDuration: Duration(minutes: 20)),
    ),
  );
}
