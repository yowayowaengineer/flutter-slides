import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gradient_like_css/gradient_like_css.dart';
import 'package:slide_kit/slide_kit.dart';

import 'gradients.dart';

// ══════════ 実演: CSS を貼るとその通りに描かれる ══════════

/// 実演で切り替えるプリセット。
class CssPreset {
  const CssPreset(this.label, this.css);

  final String label;
  final String css;
}

const cssPresets = [
  CssPreset('デザインツールの CSS', goldCss),
  CssPreset('to top right', 'to top right, #EF97B0, #5EC9F7'),
  CssPreset(
    'rgb() / hsl()',
    '90deg, rgb(255 136 0 / 80%), hsl(200deg 90% 60%)',
  ),
  CssPreset('カラーヒント', '90deg, red, 20%, blue'),
  CssPreset(
    'background: の行ごと',
    'background: linear-gradient(45deg, #E66465, #9198E5);',
  ),
  CssPreset(
    'repeating',
    'repeating-linear-gradient(45deg, #EF97B0 0px, #EF97B0 20px, '
        '#5EC9F7 20px, #5EC9F7 40px)',
  ),
  CssPreset('わざと間違える', '45deg, red, bleu'),
];

/// 箱の形。長方形にすると「CSS と同じ角度か」が分かる。
enum PreviewShape {
  square('正方形', 1),
  wide('横長 3:1', 3),
  design('26×16', 26 / 16);

  const PreviewShape(this.label, this.aspectRatio);

  final String label;
  final double aspectRatio;
}

/// `linearGradient('…')` の中身を入力すると、その場で描く。
///
/// 書き間違えると、2.0.0 の `FormatException`（どこが違うかを ^ で示す）を
/// そのまま表示する。
///
/// 文字入力中は ← → がカーソル移動になる（スライド送りより優先）。Esc か
/// Enter で入力を抜けると、また ← → でスライドを送れる。
class CssPlayground extends StatefulWidget {
  const CssPlayground({super.key});

  @override
  State<CssPlayground> createState() => _CssPlaygroundState();
}

class _CssPlaygroundState extends State<CssPlayground> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  Gradient? _gradient;
  String? _error;
  PreviewShape _shape = PreviewShape.square;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: cssPresets.first.css);
    _apply(cssPresets.first.css);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _apply(String css) {
    try {
      _gradient = linearGradient(css);
      _error = null;
    } on FormatException catch (e) {
      _error = e.toString();
    } catch (e) {
      // 登壇中に落ちないよう、想定外のエラーも画面に出すだけにする。
      _error = '$e';
    }
  }

  void _select(CssPreset preset) {
    _focusNode.unfocus();
    setState(() {
      _controller.text = preset.css;
      _apply(preset.css);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SlideHeading('CSS を貼ると、その通りに描かれる'),
          const SizedBox(height: SlideSpacing.lg),
          _buildInput(),
          const SizedBox(height: SlideSpacing.lg),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: _buildPreview()),
                const SizedBox(width: SlideSpacing.lg),
                SizedBox(width: 560, child: _buildControls()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    // 祖先（flutter_deck）のショートカットより先に、文字入力用のキー割り当て
    // を効かせる。Esc で入力を抜ける。
    return DefaultTextEditingShortcuts(
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _focusNode.unfocus,
        },
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: (text) => setState(() => _apply(text)),
          onSubmitted: (_) => _focusNode.unfocus(),
          style: SlideTextStyles.code.copyWith(fontSize: 30),
          cursorColor: AppColors.blue,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF161B22),
            // 入力欄そのものを `linearGradient('…')` の呼び出しに見せる。
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Text(
                "linearGradient('",
                style: SlideTextStyles.code.copyWith(
                  fontSize: 30,
                  color: AppColors.blue,
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Text(
                "')",
                style: SlideTextStyles.code.copyWith(
                  fontSize: 30,
                  color: AppColors.blue,
                ),
              ),
            ),
            suffixIconConstraints: const BoxConstraints(),
            contentPadding: const EdgeInsets.symmetric(vertical: 24),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.blue, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final error = _error;
    if (error != null) {
      return Container(
        padding: const EdgeInsets.all(SlideSpacing.lg),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEF5350), width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topLeft,
          child: Text(
            error,
            softWrap: false,
            style: SlideTextStyles.code.copyWith(
              fontSize: 28,
              color: const Color(0xFFFF8A80),
            ),
          ),
        ),
      );
    }
    return Center(
      child: AspectRatio(
        aspectRatio: _shape.aspectRatio,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('箱の形', style: SlideTextStyles.caption),
        const SizedBox(height: SlideSpacing.xs),
        SegmentedButton<PreviewShape>(
          segments: [
            for (final shape in PreviewShape.values)
              ButtonSegment(value: shape, label: Text(shape.label)),
          ],
          selected: {_shape},
          showSelectedIcon: false,
          style: ButtonStyle(
            textStyle: WidgetStatePropertyAll(
              SlideTextStyles.body.copyWith(fontSize: 24),
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          onSelectionChanged: (selection) =>
              setState(() => _shape = selection.first),
        ),
        const SizedBox(height: SlideSpacing.md),
        Text('プリセット', style: SlideTextStyles.caption),
        const SizedBox(height: SlideSpacing.xs),
        // 全部が 1 画面に収まるよう 2 列に並べる（スクロールさせない）。
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final preset in cssPresets)
              SizedBox(
                width: 275,
                child: OutlinedButton(
                  onPressed: () => _select(preset),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deckText,
                    side: BorderSide(
                      color: _controller.text == preset.css
                          ? AppColors.pink
                          : Colors.white.withValues(alpha: 0.2),
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 14,
                    ),
                    textStyle: SlideTextStyles.body.copyWith(fontSize: 22),
                  ),
                  child: Text(preset.label, maxLines: 1),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ══════════ 見どころ: 長方形で角度がずれていた ══════════

/// 同じ CSS を、1.x の描き方と 2.0.0 の描き方で長方形に描いて並べる。
class AngleComparison extends StatelessWidget {
  const AngleComparison({super.key});

  @override
  Widget build(BuildContext context) {
    return SlideFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SlideHeading('長方形だと、1.x は角度がずれていた'),
          const SizedBox(height: SlideSpacing.lg),
          Row(
            children: [
              const SizedBox(width: 360),
              Expanded(child: _columnLabel('1.x（Alignment に変換）', false)),
              const SizedBox(width: SlideSpacing.lg),
              Expanded(child: _columnLabel('2.0.0（CSS と同じ計算）', true)),
            ],
          ),
          const SizedBox(height: SlideSpacing.md),
          Expanded(
            child: _row(
              css: '45deg, red, blue',
              legacy: legacyLinearGradient(
                45,
                colors: const [Color(0xFFFF0000), Color(0xFF0000FF)],
                stops: const [0, 1],
              ),
              aspectRatio: 3,
            ),
          ),
          const SizedBox(height: SlideSpacing.lg),
          Expanded(
            child: _row(
              css: redCss,
              legacy: legacyLinearGradient(
                27.61,
                colors: const [Color(0xFFFF0000), Color(0xFFFF6883)],
                stops: const [0.2393, 0.9187],
              ),
              aspectRatio: 26 / 16,
            ),
          ),
          const SizedBox(height: SlideSpacing.md),
          Text(
            '右はブラウザ（Chromium）と画素単位で一致することを CI で確認済み',
            style: SlideTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _columnLabel(String text, bool good) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: SlideTextStyles.subtitle.copyWith(
        fontSize: 30,
        color: good ? AppColors.green : const Color(0xFFEF5350),
      ),
    );
  }

  Widget _row({
    required String css,
    required Gradient legacy,
    required double aspectRatio,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 360,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              css.replaceAll(', ', ',\n'),
              style: SlideTextStyles.code.copyWith(fontSize: 22),
            ),
          ),
        ),
        Expanded(child: _box(legacy, aspectRatio)),
        const SizedBox(width: SlideSpacing.lg),
        Expanded(child: _box(linearGradient(css), aspectRatio)),
      ],
    );
  }

  Widget _box(Gradient gradient, double aspectRatio) {
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
      ),
    );
  }
}
