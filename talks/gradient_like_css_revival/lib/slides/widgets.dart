import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:slide_kit/slide_kit.dart';

import 'gradients.dart';

// ══════════ 文字・枠の小物 ══════════

/// 文字にグラデーションを乗せる（強調ワード用）。
///
/// 既定は CSS で書いた [okayamaGradient]。`ShaderMask` に渡すと
/// `createShader` に文字の矩形が渡り、その大きさで CSS どおりに描かれる。
class GradientText extends StatelessWidget {
  const GradientText(
    this.text, {
    super.key,
    required this.fontSize,
    this.gradient,
    this.fontWeight = FontWeight.w900,
    this.height = 1.1,
  });

  final String text;
  final double fontSize;

  /// 省略時は [okayamaGradient]。
  final Gradient? gradient;
  final FontWeight fontWeight;
  final double height;

  @override
  Widget build(BuildContext context) {
    final shader = gradient ?? okayamaGradient;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => shader.createShader(bounds),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: Colors.white,
          height: height,
        ),
      ),
    );
  }
}

/// 中央寄せで縦に並べ、はみ出しそうなら縮める（決め台詞スライド用の枠）。
class PunchFrame extends StatelessWidget {
  const PunchFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }
}

TextStyle get punchStyle => SlideTextStyles.display.copyWith(fontSize: 72);

/// [punchStyle] の const 版（const のウィジェットツリーの中で使う）。
const punchTextStyle = TextStyle(
  fontSize: 72,
  fontWeight: FontWeight.bold,
  color: AppColors.deckText,
  height: 1.15,
);

/// 余白なしの箇条書き（2 カラムの片側などに置く用）。
class PlainBullets extends StatelessWidget {
  const PlainBullets({
    super.key,
    required this.items,
    this.accent = AppColors.blue,
    this.fontSize = 34,
  });

  /// バッククォートで囲んだ部分はコードチップになる。
  final List<String> items;
  final Color accent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: fontSize * 0.5),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: SlideSpacing.md),
              Expanded(
                child: InlineCodeText(
                  item,
                  codeColor: accent,
                  style: SlideTextStyles.body.copyWith(fontSize: fontSize),
                ),
              ),
            ],
          ),
          const SizedBox(height: SlideSpacing.lg),
        ],
      ],
    );
  }
}

/// 余白なしのコードカード。収まらなければ折り返さずに縮める。
class CodeCard extends StatelessWidget {
  const CodeCard({
    super.key,
    required this.code,
    this.filename,
    this.fontSize = 30,
  });

  final String code;
  final String? filename;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (filename != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SlideSpacing.md,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Text(
                filename!,
                style: SlideTextStyles.caption.copyWith(fontSize: 22),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(SlideSpacing.md),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: Text(
                  code,
                  softWrap: false,
                  style: SlideTextStyles.code.copyWith(fontSize: fontSize),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 等幅のコード片をチップ状に出す。
class CodeChip extends StatelessWidget {
  const CodeChip(this.code, {super.key, this.fontSize = 30});

  final String code;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        code,
        style: SlideTextStyles.code.copyWith(
          fontSize: fontSize,
          color: AppColors.blue,
        ),
      ),
    );
  }
}

// ══════════ つかみ ══════════

/// pub.dev のパッケージページ風のカード。
class PackageCardContent extends StatelessWidget {
  const PackageCardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final label = SlideTextStyles.caption.copyWith(fontSize: 28);
    return PunchFrame(
      children: [
        Text('昔、こんなパッケージを作りました', style: punchStyle),
        const SizedBox(height: SlideSpacing.xl),
        Container(
          width: 1200,
          padding: const EdgeInsets.all(SlideSpacing.xl),
          decoration: SlideDecoration.card(accent: AppColors.blue),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'gradient_like_css',
                style: SlideTextStyles.headline.copyWith(
                  color: AppColors.blue,
                  fontSize: 72,
                ),
              ),
              const SizedBox(height: SlideSpacing.sm),
              Text(
                'CSS っぽくグラデーションを書ける Flutter パッケージ',
                style: SlideTextStyles.body.copyWith(fontSize: 36),
              ),
              const SizedBox(height: SlideSpacing.lg),
              Row(
                children: [
                  Text('最終リリース', style: label),
                  const SizedBox(width: SlideSpacing.md),
                  Text(
                    '1.0.1（2022年5月）',
                    style: SlideTextStyles.subtitle.copyWith(
                      fontSize: 36,
                      color: AppColors.pink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// GitHub に届いていた Issue / PR を 1 枚に並べる。
class ArrivedItem {
  const ArrivedItem({
    required this.kind,
    required this.number,
    required this.summary,
    required this.who,
  });

  /// `PR` か `Issue`。
  final String kind;
  final int number;
  final String summary;

  /// 誰から・いつ頃。
  final String who;
}

class ArrivedItemsContent extends StatelessWidget {
  const ArrivedItemsContent({
    super.key,
    required this.title,
    required this.items,
  });

  final String title;
  final List<ArrivedItem> items;

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideHeading(title, accent: AppColors.pink),
          const SizedBox(height: SlideSpacing.xl),
          for (final item in items) ...[
            _ArrivedRow(item: item),
            const SizedBox(height: SlideSpacing.lg),
          ],
        ],
      ),
    );
  }
}

class _ArrivedRow extends StatelessWidget {
  const _ArrivedRow({required this.item});

  final ArrivedItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.kind == 'PR' ? AppColors.green : AppColors.pink;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SlideSpacing.lg,
        vertical: SlideSpacing.md,
      ),
      decoration: SlideDecoration.card(accent: color),
      child: Row(
        children: [
          Container(
            width: 200,
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${item.kind} #${item.number}',
              style: SlideTextStyles.subtitle.copyWith(
                color: color,
                fontSize: 34,
              ),
            ),
          ),
          const SizedBox(width: SlideSpacing.lg),
          Expanded(
            child: Text(
              item.summary,
              style: SlideTextStyles.body.copyWith(fontSize: 36),
            ),
          ),
          if (item.who.isNotEmpty)
            Text(
              item.who,
              style: SlideTextStyles.caption.copyWith(fontSize: 26),
            ),
        ],
      ),
    );
  }
}

/// 「◯◯……」→ 次で決め台詞、のような溜めのスライドの中身。
class LeadInContent extends StatelessWidget {
  const LeadInContent(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PunchFrame(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: SlideTextStyles.display.copyWith(fontSize: 96),
        ),
      ],
    );
  }
}

// ══════════ タイトル ══════════

/// タイトル。文字のグラデは gradient_like_css に CSS を渡したもの。
/// 下に「この色はこの 1 行」とその CSS を添える。
class TitleContent extends StatelessWidget {
  const TitleContent({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PunchFrame(
      children: [
        GradientText(title, fontSize: 104, height: 1.25),
        const SizedBox(height: SlideSpacing.lg),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: SlideTextStyles.subtitle.copyWith(
            fontSize: 44,
            fontWeight: FontWeight.w500,
            color: AppColors.deckText.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: SlideSpacing.xl),
        Text(
          'このタイトルの色は ↓ の 1 行で作っています',
          style: SlideTextStyles.caption.copyWith(fontSize: 26),
        ),
        const SizedBox(height: SlideSpacing.sm),
        const CodeChip("linearGradient('$okayamaGradientCss')", fontSize: 26),
      ],
    );
  }
}

// ══════════ 章扉 ══════════

/// 章扉。大きな通し番号＋アクセントバー付きのタイトル。
///
/// slide_kit の `SectionDividerLayout` は、タイトル行の
/// `CrossAxisAlignment.stretch` が縦の制約なしで描かれて例外になるため、
/// この登壇では同じ見た目のものをこちらで持つ。
class SectionContent extends StatelessWidget {
  const SectionContent({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
    this.accent = AppColors.blue,
  });

  final String label;
  final String title;
  final String? subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: accent,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: SlideSpacing.md),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SlideDecoration.accentBar(color: accent, width: 12, height: 96),
              const SizedBox(width: SlideSpacing.lg),
              Flexible(child: Text(title, style: SlideTextStyles.headline)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: SlideSpacing.lg),
            Text(subtitle!, style: SlideTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

// ══════════ タイムライン ══════════

class TimelineEntry {
  const TimelineEntry(this.time, this.label, {this.highlight = false});

  final String time;
  final String label;
  final bool highlight;
}

/// 時刻つきの縦タイムライン。
class TimelineContent extends StatelessWidget {
  const TimelineContent({
    super.key,
    required this.title,
    required this.entries,
    this.note,
  });

  final String title;
  final List<TimelineEntry> entries;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideHeading(title),
          const SizedBox(height: SlideSpacing.xl),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: SlideSpacing.md),
              child: Row(
                children: [
                  SizedBox(
                    width: 220,
                    child: Text(
                      entry.time,
                      style: SlideTextStyles.code.copyWith(
                        fontSize: 40,
                        color:
                            entry.highlight ? AppColors.pink : AppColors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entry.highlight ? AppColors.pink : AppColors.blue,
                    ),
                  ),
                  const SizedBox(width: SlideSpacing.lg),
                  Expanded(
                    child: Text(
                      entry.label,
                      style: SlideTextStyles.body.copyWith(
                        fontSize: 40,
                        fontWeight: entry.highlight
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (note != null) ...[
            const Spacer(),
            Text(note!, style: SlideTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

// ══════════ 見どころ: CI の流れ ══════════

/// 横に並ぶ手順（→ でつなぐ）＋下に補足の箇条書き。
class FlowContent extends StatelessWidget {
  const FlowContent({
    super.key,
    required this.title,
    required this.steps,
    required this.notes,
    this.accent = AppColors.blue,
  });

  final String title;
  final List<PointCard> steps;
  final List<String> notes;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideHeading(title, accent: accent),
          const SizedBox(height: SlideSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                Expanded(child: _FlowStep(card: steps[i])),
                if (i != steps.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 56,
                      color: accent,
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: SlideSpacing.xl),
          for (final note in notes) ...[
            InlineCodeText(
              '・$note',
              codeColor: accent,
              style: SlideTextStyles.body.copyWith(fontSize: 34),
            ),
            const SizedBox(height: SlideSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _FlowStep extends StatelessWidget {
  const _FlowStep({required this.card});

  final PointCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      padding: const EdgeInsets.all(SlideSpacing.md),
      decoration: SlideDecoration.card(accent: card.color),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (card.emoji != null)
            Text(card.emoji!, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: SlideSpacing.sm),
          Text(
            card.title,
            textAlign: TextAlign.center,
            style: SlideTextStyles.subtitle.copyWith(
              color: card.color,
              fontSize: 32,
            ),
          ),
          if (card.description != null) ...[
            const SizedBox(height: SlideSpacing.xs),
            Text(
              card.description!,
              textAlign: TextAlign.center,
              style: SlideTextStyles.caption.copyWith(fontSize: 24),
            ),
          ],
        ],
      ),
    );
  }
}

// ══════════ BDD ══════════

/// BDD（勉強会・駆動・開発）。FlutterKaigi mini の LT と同じ演出で、
/// サブタイトルは 3 秒後にふわっと（下から＋フェード）表示する。
class BddContent extends StatefulWidget {
  const BddContent({super.key});

  @override
  State<BddContent> createState() => _BddContentState();
}

class _BddContentState extends State<BddContent> {
  bool _reveal = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _reveal = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PunchFrame(
      children: [
        const GradientText('BDD', fontSize: 220),
        const SizedBox(height: SlideSpacing.md),
        // 非表示中も場所は確保（BDD が動かない）。
        AnimatedSlide(
          offset: _reveal ? Offset.zero : const Offset(0, 0.3),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _reveal ? 1 : 0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOut,
            child: Text(
              '（勉強会・駆動・開発）',
              textAlign: TextAlign.center,
              style: SlideTextStyles.subtitle.copyWith(
                fontSize: 48,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 1.x と 2.0.0 の書き方を上下に並べる。2.0.0 の 1 行が長いので、左右では
/// なく上下にして横幅を確保する。
class BeforeAfterCodeContent extends StatelessWidget {
  const BeforeAfterCodeContent({
    super.key,
    required this.title,
    required this.beforeLabel,
    required this.beforeCode,
    required this.afterLabel,
    required this.afterCode,
    this.note,
  });

  final String title;
  final String beforeLabel;
  final String beforeCode;
  final String afterLabel;
  final String afterCode;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlideHeading(title),
          const SizedBox(height: SlideSpacing.md),
          Expanded(
            flex: 5,
            child: CodeCard(filename: beforeLabel, code: beforeCode),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Icon(
              Icons.arrow_downward_rounded,
              color: AppColors.blue,
              size: 48,
            ),
          ),
          Expanded(
            flex: 4,
            child: CodeCard(filename: afterLabel, code: afterCode),
          ),
          if (note != null) ...[
            const SizedBox(height: SlideSpacing.md),
            Text(note, style: SlideTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

/// 「通常◯◯のところを△△ → つまり □□倍の期間圧縮！」（倍率だけグラデ）。
class CompressionContent extends StatelessWidget {
  const CompressionContent({
    super.key,
    required this.before,
    required this.ratio,
    this.note,
  });

  /// 1 行目（例: `通常1週間のところを3日間`）。
  final String before;

  /// グラデで出す倍率（例: `2倍`）。
  final String ratio;

  final String? note;

  @override
  Widget build(BuildContext context) {
    return PunchFrame(
      children: [
        Text(before, textAlign: TextAlign.center, style: punchStyle),
        const SizedBox(height: SlideSpacing.lg),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('つまり', style: punchStyle),
            GradientText(ratio, fontSize: 120),
            Text('の期間圧縮！', style: punchStyle),
          ],
        ),
        if (note != null) ...[
          const SizedBox(height: SlideSpacing.lg),
          Text(
            note!,
            textAlign: TextAlign.center,
            style: SlideTextStyles.subtitle.copyWith(fontSize: 40),
          ),
        ],
      ],
    );
  }
}

// ══════════ 背景グラデのスライド ══════════

/// オープニングのカバー。背景は CSS で書いたグラデ。
class CoverSlide extends FlutterDeckSlideWidget {
  const CoverSlide()
      : super(
          configuration: const FlutterDeckSlideConfiguration(route: '/cover'),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      backgroundBuilder: (context) => DecoratedBox(
        decoration: BoxDecoration(gradient: okayamaGradient),
      ),
      builder: (context) => const CoverContent(),
    );
  }
}

class CoverContent extends StatelessWidget {
  const CoverContent({super.key});

  @override
  Widget build(BuildContext context) {
    return PunchFrame(
      children: [
        const Text(
          '岡山.Flutter #3',
          style: TextStyle(
            fontSize: 200,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1,
          ),
        ),
        const SizedBox(height: SlideSpacing.lg),
        Text(
          '2026.12.12',
          style: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.9),
            letterSpacing: 4,
          ),
        ),
      ],
    );
  }
}

/// クロージング。背景は CSS で書いた岡山.Flutter のグラデ。
class ThanksSlide extends FlutterDeckSlideWidget {
  const ThanksSlide()
      : super(
          configuration: const FlutterDeckSlideConfiguration(route: '/closing'),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      backgroundBuilder: (context) => DecoratedBox(
        decoration: BoxDecoration(gradient: okayamaGradient),
      ),
      builder: (context) => const ThanksContent(),
    );
  }
}

class ThanksContent extends StatelessWidget {
  const ThanksContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const PunchFrame(
      children: [
        Text(
          'Thanks!!',
          style: TextStyle(
            fontSize: 240,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}

/// 「まだ使われていた」の証拠。pub.dev の Weekly Downloads のグラフ。
class DownloadsChartContent extends StatelessWidget {
  const DownloadsChartContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SlideHeading('でも、まだダウンロードされていた'),
          const SizedBox(height: SlideSpacing.lg),
          Expanded(
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(SlideSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Image.asset(
                  'assets/images/weekly_downloads.png',
                  filterQuality: FilterQuality.medium,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(height: SlideSpacing.md),
          Text(
            'pub.dev の Weekly Downloads（2026.01.10 – 2026.12.05）',
            textAlign: TextAlign.center,
            style: SlideTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

/// Qiita の記事にコメントが届いた場面。見た目だけ Qiita のコメント欄に寄せる。
///
/// 本文はコメントの要旨（原文ではない）。
class QiitaCommentContent extends StatelessWidget {
  const QiitaCommentContent({super.key});

  static const _qiitaGreen = Color(0xFF55C500);
  static const _ink = Color(0xFF333333);

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Center(
        child: SizedBox(
          width: 1500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 記事のヘッダー
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _qiitaGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Qiita',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: SlideSpacing.md),
                  Expanded(
                    child: Text(
                      'Flutter グラデーションいろいろ 🎨',
                      style: SlideTextStyles.subtitle.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '2020/01/15 投稿',
                    style: SlideTextStyles.caption.copyWith(fontSize: 26),
                  ),
                ],
              ),
              const SizedBox(height: SlideSpacing.lg),
              Text(
                '💬 コメントが届きました',
                style: SlideTextStyles.subtitle.copyWith(
                  fontSize: 36,
                  color: _qiitaGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: SlideSpacing.md),
              // コメント欄
              Container(
                padding: const EdgeInsets.all(SlideSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8F5D9),
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            's',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: _qiitaGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: SlideSpacing.md),
                        const Text(
                          '@shinriyo',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: _ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SlideSpacing.md),
                    const Text(
                      'デザインツールが出す CSS のグラデーション、'
                      'Flutter だとどう書けばいいでしょう？',
                      style: TextStyle(fontSize: 40, color: _ink, height: 1.5),
                    ),
                    const SizedBox(height: SlideSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(SlideSpacing.md),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F6F4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'background: linear-gradient($goldCss);\n'
                          'background: linear-gradient($redCss);',
                          style: SlideTextStyles.code.copyWith(
                            fontSize: 30,
                            color: _ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: SlideSpacing.sm),
              Text(
                '※ 本文は要旨です',
                style: SlideTextStyles.caption.copyWith(fontSize: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
