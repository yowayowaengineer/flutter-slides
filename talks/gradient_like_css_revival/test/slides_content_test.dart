// 各スライドの中身を 1920x1080 で描いて、はみ出しや例外がないかを確かめる。
// 登壇前にローカルの Flutter が無くても、CI で崩れに気づけるようにするためのもの。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css_revival/slides/demos.dart';
import 'package:gradient_like_css_revival/slides/widgets.dart';
import 'package:slide_kit/slide_kit.dart';

Future<void> _pumpContent(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: AppColors.deckBackground,
        // flutter_deck のヘッダー・フッター・余白の分を引いた大きさに近づける。
        body: Center(
          child: SizedBox(width: 1888, height: 960, child: child),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  final contents = <String, Widget>{
    'package': const PackageCardContent(),
    'lead-in': const LeadInContent('そして……\n4年半、放置しました'),
    'arrived': const ArrivedItemsContent(
      title: 'でも、まだ使ってくれている人がいた',
      items: [
        ArrivedItem(
          kind: 'PR',
          number: 4,
          summary: 'Android の namespace 対応（マージしたのに未リリース）',
          who: '2024',
        ),
        ArrivedItem(
            kind: 'Issue', number: 6, summary: '毎回文字列を解析すると重くない？', who: ''),
      ],
    ),
    'title': const TitleContent(
      title: '放置4年半のパッケージを\nAI と半日で 2.0.0 にした話',
      subtitle: 'gradient_like_css × Claude Duet',
    ),
    'timeline': const TimelineContent(
      title: '2026.12.08（月）の流れ',
      entries: [
        TimelineEntry('09:37', 'リポジトリを読んでもらい、相談スタート'),
        TimelineEntry('11:14', '1.1.0 をマージして公開', highlight: true),
        TimelineEntry('13:04', '2.0.0 をマージ', highlight: true),
      ],
      note: '朝に始めて、お昼過ぎには 2.0.0 がマージされていた',
    ),
    'before-after': const BeforeAfterCodeContent(
      title: 'title',
      beforeLabel: '1.x',
      beforeCode: 'before',
      afterLabel: '2.0.0',
      afterCode: 'after',
      note: 'note',
    ),
    'qiita-comment': const QiitaCommentContent(),
    'downloads': const DownloadsChartContent(),
    'bdd': const BddContent(),
    'compression': const CompressionContent(
      before: '放置 4年半 のところを 半日で',
      ratio: '約3300倍',
      note: '（1.1.0 も 2.0.0 も、同じ日のうちに）',
    ),
    'angle': const AngleComparison(),
    'cover': const CoverContent(),
    'thanks': const ThanksContent(),
    'demo': const CssPlayground(),
  };

  for (final entry in contents.entries) {
    testWidgets('${entry.key} が 1920x1080 で崩れずに描ける', (tester) async {
      await _pumpContent(tester, entry.value);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('実演: プリセットを全部切り替えても落ちない', (tester) async {
    await _pumpContent(tester, const CssPlayground());
    for (final preset in cssPresets) {
      await tester.tap(find.text(preset.label));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    // 最後の「わざと間違える」はエラーの表示になる。
    expect(find.textContaining('FormatException'), findsOneWidget);

    for (final shape in PreviewShape.values) {
      await tester.tap(find.text(shape.label));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('実演: 文字を打つとその場で描き直す', (tester) async {
    await _pumpContent(tester, const CssPlayground());
    await tester.enterText(find.byType(TextField), '45deg, red');
    await tester.pump();
    expect(find.textContaining('FormatException'), findsNothing);
    await tester.enterText(find.byType(TextField), '45deg, red, bleu');
    await tester.pump();
    expect(find.textContaining('FormatException'), findsOneWidget);
  });
}
