import 'package:flutter/material.dart';

/// 카카오·구글이 정한 규정에 맞춘 로그인 버튼.
/// 색, 로고, 문구를 바꾸기 전에 아래 규정을 먼저 확인할 것.
///
/// - 카카오: https://developers.kakao.com/docs/latest/ko/kakaologin/design-guide
/// - 구글: https://developers.google.com/identity/branding-guidelines
class SocialLoginButton extends StatelessWidget {
  static const double _height = 48;

  final VoidCallback onPressed;
  final String label;
  final Widget symbol;
  final double gap;
  final Color background;
  final BorderSide border;
  final TextStyle textStyle;

  /// 공식 버튼(높이 90)의 비율: 말풍선 너비 36, 글자 30
  const SocialLoginButton.kakao({super.key, required this.onPressed})
      : label = '카카오 로그인',
        symbol = const CustomPaint(
          size: Size(19.2, 19.2 * 21 / 22),
          painter: _KakaoSymbolPainter(),
        ),
        gap = 8,
        background = const Color(0xFFFEE500),
        border = BorderSide.none,
        textStyle = const TextStyle(
          fontSize: 16,
          color: Color(0xD9000000), // 검정 85%
        );

  /// 공식 버튼(높이 40)의 비율: 로고 20, 로고와 글자 사이 10, 글자 14
  const SocialLoginButton.google({super.key, required this.onPressed})
      : label = 'Google 계정으로 로그인',
        symbol = const Image(
          image: AssetImage('assets/images/google_g.png'),
          width: 24,
          height: 24,
          filterQuality: FilterQuality.medium,
        ),
        gap = 12,
        background = Colors.white,
        border = const BorderSide(color: Color(0xFF747775)),
        textStyle = const TextStyle(
          fontFamily: 'GoogleSans',
          fontSize: 16.8,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1F1F1F),
        );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _height,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: border,
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 로고와 문구를 한 묶음으로 가운데 정렬한다.
              // 로고만 왼쪽에 두면 긴 문구가 한쪽으로 쏠려 보인다.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      ExcludeSemantics(child: symbol),
                      SizedBox(width: gap),
                      Text(label, maxLines: 1, style: textStyle),
                    ],
                  ),
                ),
              ),
              // 눌림 표시는 로고 위까지 덮는다.
              // (로고 이미지의 흰 배경이 네모나게 비치지 않도록)
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onPressed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 카카오 공식 말풍선 (공식 배포 SVG의 좌표 그대로, 22 x 21)
class _KakaoSymbolPainter extends CustomPainter {
  const _KakaoSymbolPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(24.0014, 14)
      ..cubicTo(17.9241, 14, 13, 18.0219, 13, 22.9825)
      ..cubicTo(13, 26.1711, 15.0368, 28.9728, 18.1057, 30.5656)
      ..lineTo(17.0681, 34.5677)
      ..cubicTo(17.0295, 34.6871, 17.0598, 34.8151, 17.1424, 34.9033)
      ..cubicTo(17.2029, 34.9659, 17.2855, 35, 17.3653, 35)
      ..cubicTo(17.4341, 35, 17.5029, 34.9772, 17.5607, 34.9289)
      ..lineTo(22.0196, 31.8171)
      ..cubicTo(22.661, 31.911, 23.3215, 31.9622, 23.9986, 31.9622)
      ..cubicTo(30.0732, 31.9622, 35, 27.9403, 35, 22.9797)
      ..cubicTo(35, 18.0191, 30.0759, 14, 24.0014, 14)
      ..close();
    canvas
      ..scale(size.width / 22)
      ..translate(-13, -14)
      ..drawPath(path, Paint()..color = const Color(0xFF000000));
  }

  @override
  bool shouldRepaint(_KakaoSymbolPainter oldDelegate) => false;
}
