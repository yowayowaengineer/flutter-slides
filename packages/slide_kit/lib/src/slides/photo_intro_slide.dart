import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../model/speaker_profile.dart';

/// 写真＋タップ演出の自己紹介スライド。
///
/// 背景いっぱいのイベント写真を表示し、写真内の顔の位置（[focusFraction]）を
/// タップするとスポットライト＋プロフィールカードがポップする。
///
/// スポットライト位置は「背景画像内の割合(0..1)」で指定する。実際に表示された
/// 画像の矩形（[BoxFit.cover] の拡大・切り取り）を計算して画面座標へ変換するため、
/// ウィンドウのアスペクト比が変わっても常に同じ被写体の位置に一致する。
///
/// 既定は FlutterKaigi2025 の写真＋[SpeakerProfile.yowayowa]。
class PhotoIntroSlide extends FlutterDeckSlideWidget {
  PhotoIntroSlide({
    super.key,
    this.profile = SpeakerProfile.yowayowa,
    this.background = const AssetImage(
      'assets/images/FlutterKaigi2025.webp',
      package: 'slide_kit',
    ),
    this.focusFraction = const Offset(0.539, 0.680),
    this.focusDiameterFraction = 0.03,
    this.showFocusRing = false,
    this.title = '👋 よわよわエンジニア is 誰',
    String route = '/who-am-i',
  }) : super(
          configuration: FlutterDeckSlideConfiguration(
            route: route,
            header: FlutterDeckHeaderConfiguration(title: title),
          ),
        );

  final SpeakerProfile profile;

  /// 背景に敷くイベント写真。
  final ImageProvider background;

  /// スポットライトの中心（背景画像内の割合 0..1）。
  final Offset focusFraction;

  /// スポットライトの直径（表示された画像の幅に対する割合）。
  final double focusDiameterFraction;

  /// 位置合わせ用。true にするとタップ前でも焦点にリングを表示する。
  final bool showFocusRing;

  final String title;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) => _PhotoIntroBody(
        background: background,
        focusFraction: focusFraction,
        focusDiameterFraction: focusDiameterFraction,
        showFocusRing: showFocusRing,
        profile: profile,
      ),
    );
  }
}

class _PhotoIntroBody extends StatefulWidget {
  const _PhotoIntroBody({
    required this.background,
    required this.focusFraction,
    required this.focusDiameterFraction,
    required this.showFocusRing,
    required this.profile,
  });

  final ImageProvider background;
  final Offset focusFraction;
  final double focusDiameterFraction;
  final bool showFocusRing;
  final SpeakerProfile profile;

  @override
  State<_PhotoIntroBody> createState() => _PhotoIntroBodyState();
}

class _PhotoIntroBodyState extends State<_PhotoIntroBody> {
  final GlobalKey _targetKey = GlobalKey();
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _imageSize;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 背景画像の実寸（アスペクト比）を得るために解決する。
    final stream =
        widget.background.resolve(createLocalImageConfiguration(context));
    if (stream.key != _stream?.key) {
      if (_listener != null) _stream?.removeListener(_listener!);
      _listener = ImageStreamListener((info, _) {
        if (!mounted) return;
        setState(() {
          _imageSize = Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          );
        });
      });
      _stream = stream..addListener(_listener!);
    }
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  void _showTutorial() {
    TutorialCoachMark(
      targets: [
        TargetFocus(
          identify: 'speaker',
          keyTarget: _targetKey,
          shape: ShapeLightFocus.Circle,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              builder: (context, controller) =>
                  _ProfilePopup(profile: widget.profile),
            ),
          ],
        ),
      ],
      colorShadow: Colors.black.withValues(alpha: 0.8),
      textSkip: '閉じる',
      paddingFocus: 10,
      opacityShadow: 0.8,
    ).show(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showTutorial,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final box = Size(constraints.maxWidth, constraints.maxHeight);
          final rect = _coverRect(_imageSize, box);

          // 画像実寸が未解決の間は、コンテンツ領域に対する割合で暫定配置。
          final center = rect == null
              ? Offset(
                  box.width * widget.focusFraction.dx,
                  box.height * widget.focusFraction.dy,
                )
              : Offset(
                  rect.left + widget.focusFraction.dx * rect.width,
                  rect.top + widget.focusFraction.dy * rect.height,
                );
          final diameter =
              (rect?.width ?? box.width) * widget.focusDiameterFraction;

          return Stack(
            children: [
              Positioned.fill(
                child: Image(image: widget.background, fit: BoxFit.cover),
              ),
              Positioned(
                left: center.dx - diameter / 2,
                top: center.dy - diameter / 2,
                width: diameter,
                height: diameter,
                child: DecoratedBox(
                  key: _targetKey,
                  decoration: widget.showFocusRing
                      ? BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFF2D6B),
                            width: 3,
                          ),
                        )
                      : const BoxDecoration(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// [BoxFit.cover] で [box] を覆ったときの、画像が実際に描画される矩形。
Rect? _coverRect(Size? image, Size box) {
  if (image == null || image.isEmpty || box.isEmpty) return null;
  final scale = math.max(box.width / image.width, box.height / image.height);
  final w = image.width * scale;
  final h = image.height * scale;
  return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
}

class _ProfilePopup extends StatelessWidget {
  const _ProfilePopup({required this.profile});

  final SpeakerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 460),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Image(
              image: profile.avatar,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  profile.name,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.tagline,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('🐦', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Text(
                      profile.snsHandle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue[600],
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 自己紹介2: 集合写真に写っていない人を、右上の丸い写真で表す。
///
/// 卒業アルバムや集合写真で、当日休んだ人を右上に丸く切り抜いて載せる
/// あの表現。背景いっぱいに集合写真を敷き、クリック（または →）で右上に
/// 白い縁取りの丸い顔写真がふわっと現れる。もう 1 回で、丸の左に
/// プロフィールが出る。その次で次のスライドへ進む。
///
/// 丸の中の写真は [face]。既定は slide_kit の `me_absent_round.jpg`。
/// 差し替えるときは、登壇側の `assets/images/` に置いて
/// `face: AssetImage('assets/images/xxx.jpg')` を渡す。正方形の写真を
/// そのまま丸く切り抜く。顔に寄せたいときだけ [faceZoom] と [faceFocus] を使う。
///
/// 丸の位置と大きさはスライドに対する割合で決めるので、16:9 でも 16:10 でも
/// 右上の同じ場所に出る。
///
/// 既定は FlutterKaigi 2026 の集合写真＋[SpeakerProfile.yowayowa]。
class AbsentPhotoIntroSlide extends FlutterDeckSlideWidget {
  AbsentPhotoIntroSlide({
    super.key,
    this.profile = SpeakerProfile.yowayowa,
    this.background = const AssetImage(
      'assets/images/FlutterKaigi2026_group.jpg',
      package: 'slide_kit',
    ),
    this.face = const AssetImage(
      'assets/images/me_absent_round.jpg',
      package: 'slide_kit',
    ),
    this.faceFocus = const Offset(0.5, 0.5),
    this.faceZoom = 1,
    this.faceDiameterFraction = 0.26,
    this.faceMarginFraction = const Offset(0.04, 0.06),
    this.title = '👋 よわよわエンジニア is 誰',
    String route = '/who-am-i',
  }) : super(
          configuration: FlutterDeckSlideConfiguration(
            route: route,
            header: FlutterDeckHeaderConfiguration(title: title),
            // 1: 集合写真だけ / 2: 丸い写真が出る / 3: プロフィールが出る
            steps: 3,
          ),
        );

  /// 丸い写真の [AnimatedOpacity] のキー（テスト用）。
  static const faceKey = ValueKey('absent-photo-intro-face');

  /// プロフィールの [AnimatedOpacity] のキー（テスト用）。
  static const profileKey = ValueKey('absent-photo-intro-profile');

  final SpeakerProfile profile;

  /// 背景に敷く集合写真。
  final ImageProvider background;

  /// 右上の丸に入れる顔写真（正方形を想定）。
  final ImageProvider face;

  /// [faceZoom] で寄せるときの中心（写真内の割合 0..1）。
  final Offset faceFocus;

  /// 写真をどれだけ寄せるか。既定の 1 は写真をそのまま丸く切り抜く。
  final double faceZoom;

  /// 丸の直径（スライドの高さに対する割合）。
  final double faceDiameterFraction;

  /// 丸の右上の余白（スライドの幅・高さに対する割合）。
  final Offset faceMarginFraction;

  final String title;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) => FlutterDeckSlideStepsBuilder(
        builder: (context, stepNumber) => _AbsentPhotoIntroBody(
          background: background,
          face: face,
          faceFocus: faceFocus,
          faceZoom: faceZoom,
          faceDiameterFraction: faceDiameterFraction,
          faceMarginFraction: faceMarginFraction,
          profile: profile,
          showFace: stepNumber >= 2,
          showProfile: stepNumber >= 3,
        ),
      ),
    );
  }
}

class _AbsentPhotoIntroBody extends StatelessWidget {
  const _AbsentPhotoIntroBody({
    required this.background,
    required this.face,
    required this.faceFocus,
    required this.faceZoom,
    required this.faceDiameterFraction,
    required this.faceMarginFraction,
    required this.profile,
    required this.showFace,
    required this.showProfile,
  });

  final ImageProvider background;
  final ImageProvider face;
  final Offset faceFocus;
  final double faceZoom;
  final double faceDiameterFraction;
  final Offset faceMarginFraction;
  final SpeakerProfile profile;
  final bool showFace;
  final bool showProfile;

  static const _duration = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // クリックでも → と同じく次へ（丸→プロフィール→次のスライド）。
      onTap: () => context.flutterDeck.next(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final diameter = constraints.maxHeight * faceDiameterFraction;
          final right = constraints.maxWidth * faceMarginFraction.dx;
          final top = constraints.maxHeight * faceMarginFraction.dy;
          return Stack(
            children: [
              Positioned.fill(
                child: Image(image: background, fit: BoxFit.cover),
              ),
              Positioned(
                right: right,
                top: top,
                width: diameter,
                height: diameter,
                child: AnimatedOpacity(
                  key: AbsentPhotoIntroSlide.faceKey,
                  opacity: showFace ? 1 : 0,
                  duration: _duration,
                  curve: Curves.easeOut,
                  child: AnimatedScale(
                    scale: showFace ? 1 : 0.6,
                    duration: _duration,
                    curve: Curves.easeOutBack,
                    child: _FaceCircle(
                      face: face,
                      focus: faceFocus,
                      zoom: faceZoom,
                      diameter: diameter,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: right + diameter + diameter * 0.12,
                top: top,
                height: diameter,
                child: AnimatedOpacity(
                  key: AbsentPhotoIntroSlide.profileKey,
                  opacity: showProfile ? 1 : 0,
                  duration: _duration,
                  curve: Curves.easeOut,
                  child: AnimatedSlide(
                    offset: showProfile ? Offset.zero : const Offset(0.08, 0),
                    duration: _duration,
                    curve: Curves.easeOut,
                    // 丸と同じ高さに収める（文字が多くても縮むだけ）。
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: _AbsentProfileCard(profile: profile),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FaceCircle extends StatelessWidget {
  const _FaceCircle({
    required this.face,
    required this.focus,
    required this.zoom,
    required this.diameter,
  });

  final ImageProvider face;
  final Offset focus;
  final double zoom;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(diameter * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: diameter * 0.08,
            offset: Offset(0, diameter * 0.02),
          ),
        ],
      ),
      child: ClipOval(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 写真を zoom 倍に広げ、顔の中心（focus）が丸の真ん中に来るよう
            // ずらす。丸の縁に写真の外側が見えないよう、ずらし幅は抑える。
            final inner = constraints.biggest.shortestSide;
            final size = inner * math.max(zoom, 1);
            final left = (inner / 2 - focus.dx * size).clamp(inner - size, 0.0);
            final top = (inner / 2 - focus.dy * size).clamp(inner - size, 0.0);
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: left,
                  top: top,
                  width: size,
                  height: size,
                  child: Image(
                    image: face,
                    fit: BoxFit.cover,
                    // 顔写真が未配置でも、丸の形は崩さない。
                    errorBuilder: (context, error, stack) => ColoredBox(
                      color: const Color(0xFFE0E0E0),
                      child: Icon(
                        Icons.person,
                        size: diameter * 0.6,
                        color: const Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 丸い写真の左に出すプロフィール。写真は丸に出ているので文字だけ。
class _AbsentProfileCard extends StatelessWidget {
  const _AbsentProfileCard({required this.profile});

  final SpeakerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 760),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            profile.name,
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.blue[700],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.tagline,
            style: TextStyle(fontSize: 32, color: Colors.grey[800]),
          ),
          const SizedBox(height: 12),
          Text(
            profile.snsHandle,
            style: TextStyle(fontSize: 28, color: Colors.blue[600]),
          ),
        ],
      ),
    );
  }
}
