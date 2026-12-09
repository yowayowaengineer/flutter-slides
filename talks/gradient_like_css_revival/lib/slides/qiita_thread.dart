import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:gradient_like_css/gradient_like_css.dart';
import 'package:slide_kit/slide_kit.dart';

// ══════════ Qiita のコメント欄（クリックごとに吹き出しで出す）══════════
//
// 記事「Flutter グラデーションいろいろ 🎨」に届いたコメントのやりとり。
// 本文はコメントの原文のまま（:ok_hand: は Qiita の表示どおり 👌 にした）。

/// コメントの中身のひとかたまり。
sealed class CommentBlock {
  const CommentBlock();
}

/// 地の文。`` ` `` で囲んだ部分はコード表記になる。
class CommentText extends CommentBlock {
  const CommentText(this.text);
  final String text;
}

/// 引用（Qiita の `>`）。
class CommentQuote extends CommentBlock {
  const CommentQuote(this.text);
  final String text;
}

/// コードブロック。簡単なシンタックスハイライトを付ける。
class CommentCode extends CommentBlock {
  const CommentCode(this.code, {this.preview, this.maxLines});
  final String code;

  /// これより長いコードは、ここで切って下をフェードさせる（全文は載せきれない）。
  final int? maxLines;

  /// コードの右に並べる見本（元のコメントに付いていた画像の代わり）。
  final Widget? preview;
}

class QiitaComment {
  const QiitaComment({
    required this.author,
    required this.blocks,
    this.isMe = false,
  });

  final String author;
  final List<CommentBlock> blocks;

  /// 自分（記事を書いた側）のコメント。吹き出しを右に寄せる。
  final bool isMe;
}

/// 4 件目のコメントで書いたゴールドの `LinearGradient`（当時のコードそのまま）。
const _goldAnswerGradient = LinearGradient(
  begin: Alignment(-0.5, -1),
  end: Alignment(0.5, 1),
  colors: [
    Color(0xffFFE5C5),
    Color(0xffFFE5C5),
    Color(0xffD2B38B),
    Color(0xffF1DDC3),
    Color(0xffF1DDC3),
  ],
  stops: [0, 0.1761, 0.5022, 0.8352, 1],
);

const qiitaComments = [
  QiitaComment(
    author: '@shinriyo',
    blocks: [
      CommentText('CSSのグラデーションを完全に再現できないですよね。\n画像にするしかないんですかね？'),
    ],
  ),
  QiitaComment(
    author: '@azukisiromochi(あずきしろもち)',
    isMe: true,
    blocks: [
      CommentText(
        'そうですね、なかなか CSS のように気軽には設定できないんですよね～。\n'
        'この記事を書いたあとも色々とグラデーション試しているのですが、'
        'ちなみにどのようなグラデーションを Flutter で実現させたいんですか？\n'
        '試してみようと思いますので、教えてもらえると嬉しいです！',
      ),
    ],
  ),
  QiitaComment(
    author: '@shinriyo',
    blocks: [
      CommentText(
        'ご返信ありがとうございます。\n'
        'こんな感じに、linear-gradientでかつ％が指定されてるようなものですね。\n'
        '試してみてください。👌',
      ),
      CommentCode(r'''<html>
<style type="text/css">
#gold {
  background: linear-gradient(162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%, #F1DDC3 83.52%);
  width: 300px;
  height: 300px;
}

#red {
  background: linear-gradient(27.61deg, #FF0000 23.93%, #FF6883 91.87%);
  border: 1px solid #FFFFFF;
  border-radius: 30px;
  width: 26px;
  height: 16px;
}
</style>
<div id="gold"></div>
<div id="red"></div>
<div></div>
</html>'''),
    ],
  ),
  QiitaComment(
    author: '@azukisiromochi(あずきしろもち)',
    isMe: true,
    blocks: [
      CommentText('ちょっとゴールドの方を書いてみました。'),
      CommentCode(
        r'''body: Center(
  child: Container(
    height: 300,
    width:300,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment(-0.5, -1),
        end: Alignment(0.5, 1),
        colors: [
          const Color(0xffFFE5C5),
          const Color(0xffFFE5C5),
          const Color(0xffD2B38B),
          const Color(0xffF1DDC3),
          const Color(0xffF1DDC3),
        ],
        stops: const [
          0,
          0.1761,
          0.5022,
          0.8352,
          1,
        ],
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          'You have pushed the button this many times:',
        ),
        Text(
          '$_counter',
          style: Theme.of(context).textTheme.display1,
        ),
      ],
    ),
  ),
),''',
        // 肝の LinearGradient（stops まで）が見えるところで切る。
        maxLines: 24,
        preview: _GradientSample(),
      ),
      CommentText(
        '基本的には記事にもある `LinearGradient` を使い、 `begin` と `end` で'
        'グラデーションの角度を指定、 `stops` でグラデーションに利用する色ごとの'
        '割合を指定する感じです。\n'
        '（角度は座標指定なのでいまいちうまくできませんでした……）\n\n'
        'いかがでしょう？',
      ),
    ],
  ),
  QiitaComment(
    author: '@shinriyo',
    blocks: [
      CommentText(
        // 冒頭の「遅レスですがありがとうございます。」は省いた。
        '最初に0%,100%を作って、0%は次の色と同じにして、'
        '100%は一つ手前の色にする感じなのですね。',
      ),
      CommentQuote('（角度は座標指定なのでいまいちうまくできませんでした……）'),
      CommentText('角度よくわかりませんね。'),
    ],
  ),
];

/// Qiita のコメント欄を、クリック（または →）ごとに 1 件ずつ吹き出しで出す。
///
/// 1 枚目の状態は記事のヘッダーだけ。コメントが増えると古いものは上へ押し
/// 出される（チャットのように新しいものが下）。
class QiitaThreadSlide extends FlutterDeckSlideWidget {
  QiitaThreadSlide({super.key, String route = '/qiita-comment'})
      : super(
          configuration: FlutterDeckSlideConfiguration(
            route: route,
            steps: qiitaComments.length + 1,
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) => FlutterDeckSlideStepsBuilder(
        builder: (context, stepNumber) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.flutterDeck.next(),
          child: QiitaThreadContent(visibleCount: stepNumber - 1),
        ),
      ),
    );
  }
}

class QiitaThreadContent extends StatelessWidget {
  const QiitaThreadContent({super.key, required this.visibleCount});

  /// 出ているコメントの数。
  final int visibleCount;

  static const qiitaGreen = Color(0xFF55C500);

  @override
  Widget build(BuildContext context) {
    final count = visibleCount.clamp(0, qiitaComments.length);
    return SlideFrame(
      padding: const EdgeInsets.fromLTRB(100, 56, 100, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ArticleHeader(),
          const SizedBox(height: SlideSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxBubbleHeight = constraints.maxHeight * 0.92;
                // 上端で古い吹き出しがふっと消えるように、上だけ透かす。
                // マスクも gradient_like_css の CSS 文字列で書く。
                return ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) =>
                      linearGradient('to bottom, transparent, #000 10%')
                          .createShader(rect),
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        alignment: Alignment.bottomCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < count; i++)
                              _AppearIn(
                                key: ValueKey(i),
                                child: _Bubble(
                                  comment: qiitaComments[i],
                                  maxHeight: maxBubbleHeight,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleHeader extends StatelessWidget {
  const _ArticleHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          decoration: BoxDecoration(
            color: QiitaThreadContent.qiitaGreen,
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
          '2020/01/15 投稿 ・ 💬 コメント',
          style: SlideTextStyles.caption.copyWith(fontSize: 26),
        ),
      ],
    );
  }
}

/// 出てくるときに、下からふわっと浮かび上がる。
class _AppearIn extends StatelessWidget {
  const _AppearIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 40),
          child: child,
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.comment, required this.maxHeight});

  final QiitaComment comment;
  final double maxHeight;

  static const _ink = Color(0xFF333333);

  @override
  Widget build(BuildContext context) {
    final isMe = comment.isMe;
    final avatar = _Avatar(isMe: isMe);
    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 24),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFEAF6DD) : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isMe ? 24 : 4),
          topRight: Radius.circular(isMe ? 4 : 24),
          bottomLeft: const Radius.circular(24),
          bottomRight: const Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            comment.author,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: QiitaThreadContent.qiitaGreen,
            ),
          ),
          const SizedBox(height: 10),
          for (final block in comment.blocks) ...[
            _block(block),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: SlideSpacing.md),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[avatar, const SizedBox(width: 20)],
          // 長いコードの吹き出しは、収まる大きさまで縮める。
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1400, maxHeight: maxHeight),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: isMe ? Alignment.topRight : Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: bubble,
                ),
              ),
            ),
          ),
          if (isMe) ...[const SizedBox(width: 20), avatar],
        ],
      ),
    );
  }

  Widget _block(CommentBlock block) {
    const textStyle = TextStyle(fontSize: 34, color: _ink, height: 1.5);
    return switch (block) {
      CommentText(:final text) => InlineCodeText(
          text,
          style: textStyle,
          codeColor: const Color(0xFFC7254E),
        ),
      CommentQuote(:final text) => Container(
          padding: const EdgeInsets.only(left: 20),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: Color(0xFFDDDDDD), width: 6),
            ),
          ),
          child: Text(
            text,
            style: textStyle.copyWith(color: const Color(0xFF777777)),
          ),
        ),
      CommentCode(:final code, :final preview, :final maxLines) => Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: _CodeBlock(code: code, maxLines: maxLines),
              ),
            ),
            if (preview != null) ...[
              const SizedBox(width: 24),
              preview,
            ],
          ],
        ),
    };
  }
}

/// Qiita ふうの黒いコードブロック。
class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code, this.maxLines});

  final String code;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final lines = code.split('\n');
    final cut = maxLines != null && lines.length > maxLines!;
    final shown = cut ? lines.take(maxLines!).join('\n') : code;
    Widget text = Text.rich(
      TextSpan(children: highlightCode(shown)),
      softWrap: false,
      style: SlideTextStyles.code.copyWith(
        fontSize: 26,
        height: 1.35,
        color: const Color(0xFFF8F8F2),
      ),
    );
    if (cut) {
      // 下の方をふっと消して「まだ続く」感じにする。これも CSS 文字列で。
      text = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) =>
            linearGradient('to bottom, #000 75%, transparent')
                .createShader(rect),
        child: text,
      );
    }
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF364549),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          if (cut)
            Text(
              '……（全 ${lines.length} 行）',
              style: SlideTextStyles.code.copyWith(
                fontSize: 22,
                color: const Color(0xFF9BA7AA),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.isMe});

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFFFE0E8) : const Color(0xFFE8F5D9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Text(
        isMe ? 'あ' : 's',
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: isMe ? AppColors.pink : QiitaThreadContent.qiitaGreen,
        ),
      ),
    );
  }
}

/// 元のコメントに付いていた gradient_sample.png の代わりに、同じコードを
/// その場で描いて見せる。
class _GradientSample extends StatelessWidget {
  const _GradientSample();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 300,
          height: 300,
          decoration: const BoxDecoration(gradient: _goldAnswerGradient),
        ),
        const SizedBox(height: 8),
        const Text(
          'gradient_sample.png（同じコードで再現）',
          style: TextStyle(fontSize: 20, color: Color(0xFF777777)),
        ),
      ],
    );
  }
}

// ══════════ かんたんなシンタックスハイライト ══════════

const _codeColors = {
  'comment': Color(0xFF75715E),
  'string': Color(0xFFE6DB74),
  'number': Color(0xFFAE81FF),
  'keyword': Color(0xFFF92672),
  'tag': Color(0xFFF92672),
  'type': Color(0xFF66D9EF),
  'property': Color(0xFFA6E22E),
};

final _token = RegExp(
  r'(?<comment>//[^\n]*)'
  r"|(?<string>'(?:[^'\\\n]|\\.)*'|"
  r'"(?:[^"\\\n]|\\.)*")'
  r'|(?<tag></?[A-Za-z][\w-]*|/?>)'
  r'|(?<number>#[0-9A-Fa-f]{6}\b|#[0-9A-Fa-f]{3}\b|0x[0-9A-Fa-f]+'
  r'|-?\b\d+(?:\.\d+)?(?:%|px|deg)?)'
  r'|(?<keyword>\b(?:const|final|var|return|new|true|false|null)\b)'
  r'|(?<type>\b[A-Z][A-Za-z0-9_]*\b)'
  r'|(?<property>[a-z][\w-]*(?=\s*:))',
);

/// コード片を色付きの [TextSpan] に分ける。CSS / HTML / Dart をざっくり塗る。
List<TextSpan> highlightCode(String code) {
  final spans = <TextSpan>[];
  var last = 0;
  for (final match in _token.allMatches(code)) {
    if (match.start > last) {
      spans.add(TextSpan(text: code.substring(last, match.start)));
    }
    final kind = _codeColors.keys.firstWhere(
      (name) => match.namedGroup(name) != null,
    );
    spans.add(
      TextSpan(
        text: match[0],
        style: TextStyle(color: _codeColors[kind]),
      ),
    );
    last = match.end;
  }
  if (last < code.length) spans.add(TextSpan(text: code.substring(last)));
  return spans;
}
