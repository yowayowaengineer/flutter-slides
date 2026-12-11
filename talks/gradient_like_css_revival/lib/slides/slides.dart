import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:slide_kit/slide_kit.dart';

import 'demos.dart';
import 'gradients.dart';
import 'qiita_thread.dart';
import 'widgets.dart';

/// 岡山.Flutter（2026-12-12, 20 分）
/// 放置していた gradient_like_css を Claude Duet と 2.0.0 まで出した話。
///
/// 時間配分の目安（合計 20 分）:
/// きっかけ 2 / パッケージ紹介と経緯 3 / 当時の事情 2 / BDD 2 /
/// Claude Duet で再始動 5 / 見どころ 4 / 学びとこれから 2
List<FlutterDeckSlideWidget> get slides => [
      // ══════════ つかみ: きっかけ（2分）══════════
      // タイトルは出さず、「放置していたのに届いていた」を先に見せる。

      const CoverSlide(),

      const PackageCardContent().asSlide('/package'),

      const LeadInContent('そして……\n4年半、放置しました').asSlide(
        '/abandoned',
      ),

      const DownloadsChartContent().asSlide('/still-used'),

      const ArrivedItemsContent(
        title: 'PR や Issue も届いていた',
        items: [
          ArrivedItem(
            kind: 'PR',
            number: 4,
            summary: 'Android の namespace 対応（マージしたのに未リリース）',
            who: '2024',
          ),
          ArrivedItem(
            kind: 'PR',
            number: 5,
            summary: 'プラグインをやめて純 Dart にしよう',
            who: '2023',
          ),
          ArrivedItem(
            kind: 'Issue',
            number: 6,
            summary: '毎回文字列を解析すると重くない？',
            who: '',
          ),
        ],
      ).asSlide('/arrived'),

      const LeadInContent('その結果……').asSlide('/result'),

      // タイトル（文字のグラデ自体が gradient_like_css 2.0.0 の出力）
      const TitleContent(
        title: '放置4年半のパッケージを\nAI と半日で 2.0.0 にした話',
        subtitle: 'gradient_like_css × Claude Duet',
      ).asSlide('/title'),

      // 自己紹介2: FlutterKaigi 2026 の集合写真に自分はいないので、
      // 集合写真の「お休みの人」のように右上に丸く載せる。タップでプロフィール。
      // 丸に入れる顔写真を差し替えるときは assets/images/ に置いて
      // face: const AssetImage('assets/images/xxx.jpg') を渡す。
      AbsentPhotoIntroSlide(),

      // ══════════ パッケージ紹介と作った経緯（3分）══════════

      const SectionContent(
        label: '01',
        title: 'gradient_like_css って？',
        subtitle: 'CSS の linear-gradient を、Flutter にそのまま貼れるパッケージ',
      ).asSlide('/section-package'),

      // 実演。プリセットのボタンでも切り替えられる。
      // 文字入力中は ← → がカーソル移動。Esc / Enter で抜けてから次へ。
      const CssPlayground().asSlide('/demo'),

      // Qiita のコメント欄ふうに「コメントが届いた」場面を見せる。
      QiitaThreadSlide(),

      const TimelineContent(
        title: '作ったきっかけは、Qiita のコメント',
        entries: [
          TimelineEntry('2020.01', 'Qiita「Flutter グラデーションいろいろ」を書く'),
          TimelineEntry(
            'コメント',
            'shinriyo さんからコメントが届く',
            highlight: true,
          ),
          TimelineEntry('2021.01', 'gradient_like_css を公開＋記事を書く'),
          TimelineEntry('2022.05', '1.0.1（null safety 対応）…を最後に止まる'),
        ],
      ).asSlide('/origin'),

      const BigMessageLayout(
        message: 'コミュニティの\nつながりから生まれたパッケージ',
      ).asSlide('/community'),

      // ══════════ 当時の事情（2分）══════════

      const CodeComparisonLayout(
        title: '本当は CSS をそのまま貼りたかった',
        badLabel: '😢 1.x（当時の妥協）',
        goodLabel: '😍 CSS（本当はこう書きたい）',
        badCode: '''linearGradient(162.42, [
  '#FFE5C5 17.61%',
  '#D2B38B 50.22%',
  '#F1DDC3 83.52%',
]);''',
        goodCode: '''background: linear-gradient(
  162.42deg,
  #FFE5C5 17.61%,
  #D2B38B 50.22%,
  #F1DDC3 83.52%
);''',
        fontSize: 34,
      ).asSlide('/compromise'),

      const BulletLayout(
        title: 'なぜ「角度＋配列」だったのか',
        accent: AppColors.pink,
        bullets: [
          Bullet('Dart には可変長引数がない（当時も今も）'),
          Bullet('文字列で受け取って解析する手もあった'),
          Bullet('……が、当時の自分には難易度が高すぎた', emphasis: true),
          Bullet('「CSS っぽく書ける」ところまでで妥協した'),
        ],
      ).asSlide('/why-list'),

      // ══════════ BDD（2分）══════════

      const BddContent().asSlide('/bdd'),

      const BulletLayout(
        title: 'BDD（勉強会・駆動・開発）とは',
        bullets: [
          Bullet('勉強会の募集が出たら、すぐセッション枠に応募する'),
          Bullet('開催 1 週間前までは、何もしない'),
          Bullet('ラスト 1 週間で、全力で作る'),
          Bullet('誰でも登壇できる、優れた開発手法です（※ネタです）', emphasis: true),
        ],
      ).asSlide('/bdd-what'),

      const BigMessageLayout(
        message: '今回は BDD を\nパッケージ実装にも適用',
      ).asSlide('/bdd-apply'),

      const PunchFrame(
        children: [
          Text('2.0.0 の公開日は', style: punchTextStyle),
          SizedBox(height: SlideSpacing.lg),
          GradientText('今日（12/12）', fontSize: 180),
          SizedBox(height: SlideSpacing.lg),
          Text(
            '登壇に、リリースをぶつけました',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w600,
              color: AppColors.deckText,
            ),
          ),
        ],
      ).asSlide('/release-today'),

      const CompressionContent(
        before: '放置 4年半 のところを 半日で',
        ratio: '約3300倍',
        note: '（1.1.0 も 2.0.0 も、同じ日のうちに）',
      ).asSlide('/compression'),

      // ══════════ Claude Duet で再始動（5分）══════════

      const SectionContent(
        label: '02',
        title: 'Claude Duet で再始動',
        subtitle: 'チャットで相談しながら、AI がブランチに実装していく',
      ).asSlide('/section-duet'),

      const QuoteLayout(
        quote: '文字列解析の難易度が高すぎて\n当時の僕にはできませんでしたが、\n'
            'もしかしたら、あなたなら出来るかもしれない',
        attribution: '当日、AI に送ったメッセージ',
        accent: AppColors.pink,
      ).asSlide('/ask'),

      const BigMessageLayout(message: '「できます。」').asSlide('/can-do'),

      const ComparisonLayout(
        title: '最初に、人が方針を決めた',
        leftTitle: '置き場所と公開',
        leftItems: [
          '元の azukisiromochi のリポジトリで続ける',
          'AI はブランチに push、PR は自分が出す',
          'pub.dev への公開は自分の手元から',
        ],
        rightTitle: 'バージョンの分け方',
        rightItems: [
          '1.1.0: 見た目は 1 ピクセルも変えない（Dart 3 対応と整理）',
          '2.0.0: CSS の文字列をそのまま解釈し、CSS どおりに描く',
          '配列の書き方は 2.x では残し、3.0.0 で削除',
        ],
      ).asSlide('/policy'),

      const TimelineContent(
        title: '2026.12.08（月）の流れ',
        entries: [
          TimelineEntry('09:37', 'リポジトリを読んでもらい、相談スタート'),
          TimelineEntry('09:55', '「あなたなら出来るかも」→「できます。」'),
          TimelineEntry('11:14', '1.1.0 をマージして公開', highlight: true),
          TimelineEntry('13:04', '2.0.0 をマージ', highlight: true),
          TimelineEntry('12.12', '2.0.0 を公開（今日）'),
        ],
        note: '朝に始めて、お昼過ぎには 2.0.0 がマージされていた',
      ).asSlide('/timeline'),

      const BulletLayout(
        title: '1.1.0: 見た目はそのまま、いまの Flutter へ',
        bullets: [
          Bullet('Dart 3 対応（Dart 3.0 / Flutter 3.10 以上）'),
          Bullet('`tuple` 依存をやめて Dart 3 の records に'),
          Bullet('空のネイティブ部分を消して純 Dart パッケージに',
              children: [Bullet('2023 年に届いていた PR #5 の提案。CHANGELOG でクレジット')]),
          Bullet('GitHub Actions の CI、英語＋日本語の README'),
          Bullet('グラデーションの見た目は 1.0.1 とまったく同じ', emphasis: true),
        ],
      ).asSlide('/v1-1-0'),

      const BeforeAfterCodeContent(
        title: '2.0.0: CSS の値をそのまま',
        beforeLabel: '1.x',
        beforeCode: '''linearGradient(162.42, [
  '#FFE5C5 17.61%',
  '#D2B38B 50.22%',
  '#F1DDC3 83.52%',
]);''',
        afterLabel: '2.0.0（デザインツールの値をそのまま）',
        afterCode: '''linearGradient(
  '$goldCss',
);''',
        note: 'linear-gradient() ごと・background: の行ごとでも OK。'
            'px・カラーヒント・rgb() / hsl()・repeating にも対応',
      ).asSlide('/v2-0-0'),

      // ══════════ 見どころ（4分）══════════

      const SectionContent(
        label: '03',
        title: '見どころ',
        subtitle: 'ブラウザと「同じ」と言い切るために',
      ).asSlide('/section-highlights'),

      const AngleComparison().asSlide('/angle'),

      // 1 行との対比。2.0.0 の中身（箱の大きさを見て begin / end を計算し直す）を
      // 色 2 つ・to bottom right だけに絞って、標準の LinearGradient で書いたもの。
      const CodeComparisonLayout(
        title: 'ブラウザと同じ見た目を、標準で書くと…',
        badLabel: '😢 Flutter 標準でブラウザと同じにすると',
        goodLabel: '😍 gradient_like_css なら1行',
        badCode: '''class ToBottomRight extends LinearGradient {
  const ToBottomRight({required super.colors});

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final w = rect.width, h = rect.height;
    // 角へ向かう線の向きは、箱の形で変わる
    final dir = Offset(h, w) / Offset(h, w).distance;
    final len = (w * dir.dx).abs() + (h * dir.dy).abs();
    final end = dir * (len / 2);
    return LinearGradient(
      begin: Alignment(-end.dx / (w / 2), -end.dy / (h / 2)),
      end: Alignment(end.dx / (w / 2), end.dy / (h / 2)),
      colors: colors,
    ).createShader(rect, textDirection: textDirection);
  }
}

// 使う側
ToBottomRight(colors: [Color(0xFFEF97B0), Color(0xFF5EC9F7)])''',
        goodCode: "linearGradient('to bottom right, #EF97B0, #5EC9F7')",
        note: '※ 左は色 2 つ・to bottom right だけ。% の位置・角度・rgb()・'
            'repeating まで書くと、もっと長くなる',
        fontSize: 26,
      ).asSlide('/standard-vs-one-line'),

      const FlowContent(
        title: 'ブラウザと画素単位で比べる CI',
        steps: [
          PointCard(
            emoji: '📝',
            title: '22 ケース',
            description: 'CSS と箱の大きさ',
          ),
          PointCard(
            emoji: '🌐',
            title: 'Chromium で描画',
            description: 'Playwright',
            color: AppColors.pink,
          ),
          PointCard(
            emoji: '💙',
            title: 'Flutter で描画',
            description: '同じ CSS を createShader',
          ),
          PointCard(
            emoji: '🔍',
            title: '画素を比較',
            description: '1 ピクセルずつ',
            color: AppColors.green,
          ),
        ],
        notes: [
          '平均の差が 1.5 / 255 以下、大きくずれた画素は 1% 以下なら合格',
          'Qiita のコメントの例（`162.42deg` 300×300、`27.61deg` 26×16）もケースに入れた',
          'カラーヒントは、ブラウザと同じ「9 個の色の点」で描くところまで合わせた',
        ],
      ).asSlide('/browser-compare'),

      const TwoColumnLayout(
        title: 'Issue #6 には、キャッシュで応えた',
        accent: AppColors.pink,
        leftFlex: 5,
        rightFlex: 4,
        left: PlainBullets(
          accent: AppColors.pink,
          items: [
            '`build` のたびに文字列を解析すると重いのでは？',
            '同じ文字列は 1 回だけ解析して覚えておく',
            '最大 256 件（LRU: 古いものから忘れる）',
            'CSS が同じなら `==` で等しくなる',
          ],
        ),
        right: CodeCard(
          filename: 'css_like.dart（簡略化）',
          code: '''final _cache =
    LruCache<Object, CssLinearGradient>(256);

CssLinearGradient linearGradient(
  String css,
) {
  return _cache.putIfAbsent(
    css,
    () => parse(css),
  );
}''',
        ),
      ).asSlide('/cache'),

      // ══════════ 学びとこれから（2分）══════════

      const ComparisonLayout(
        title: 'AI と進めてわかったこと',
        leftTitle: 'AI に任せたこと',
        leftItems: [
          'CSS の文字列を解析するパーサ',
          'CSS の仕様どおりの角度・位置の計算',
          'ブラウザと比べる CI',
          '英語の README、CHANGELOG',
        ],
        rightTitle: '人が決めたこと',
        rightItems: [
          'このパッケージで何を叶えたいか',
          '互換性の線引き（1.1.0 と 2.0.0 の分け方）',
          'マージ・公開・リリース日',
          '届いていた PR / Issue へのお礼と返事',
        ],
        leftColor: AppColors.blue,
        rightColor: AppColors.pink,
      ).asSlide('/learned'),

      const BulletLayout(
        title: 'これから',
        bullets: [
          Bullet('2.1.0: `radial-gradient`（円形）'),
          Bullet('2.2.0: `conic-gradient`（扇形）'),
          Bullet('3.0.0: 配列の書き方を削除'),
          Bullet('使ってみて、Issue・PR ください！', emphasis: true, color: AppColors.pink),
        ],
      ).asSlide('/next'),

      const PunchFrame(
        children: [
          Text('あの頃あきらめたパッケージも、システムも', style: punchTextStyle),
          SizedBox(height: SlideSpacing.lg),
          GradientText('いまなら、いけるかも', fontSize: 120),
          SizedBox(height: SlideSpacing.xl),
          Text(
            '放置しているパッケージやシステム、もう一度さわってみませんか？',
            style: TextStyle(fontSize: 40, color: AppColors.deckText),
          ),
        ],
      ).asSlide('/message'),

      // ══════════ クロージング ══════════

      const BulletLayout(
        title: 'リンク',
        bullets: [
          Bullet('pub.dev: `pub.dev/packages/gradient_like_css`'),
          Bullet('GitHub: `github.com/azukisiromochi/gradient_like_css`'),
          Bullet('Qiita: Flutter で CSS ライクにグラデーションを書く方法'),
        ],
      ).asSlide('/links'),

      const BulletLayout(
        title: '岡山.Flutter の取り組み 🍩☕',
        bullets: [
          Bullet('岡山で Flutter コミュニティやってます', emphasis: true),
          Bullet('もくもく会 / LT会 / 初学者歓迎'),
          Bullet('放置しているパッケージの話も、持ち寄ってください'),
          Bullet('気軽に参加してね！', color: AppColors.pink),
        ],
      ).asSlide('/okayama-flutter'),

      const ThanksSlide(),
    ];
