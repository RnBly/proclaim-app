/**
 * settings_dialog.dart
 * 
 * 앱 설정 다이얼로그
 * 
 * 기능:
 * - 제목 폰트 크기 조절 (슬라이더)
 * - 본문 폰트 크기 조절 (슬라이더)
 * - 설정 초기화 버튼
 * - 변경사항 자동 저장 (PreferencesService)
 */

import 'package:flutter/material.dart';
import 'translation_dialog.dart';
import '../models/bible_version.dart';
import '../services/bible_service.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';

class SettingsDialog extends StatefulWidget {
  final TranslationSetting currentTranslation;
  final double currentTitleFontSize;
  final double currentBodyFontSize;
  final Function(TranslationSetting) onTranslationChanged;
  final Function(double titleSize, double bodySize) onFontSizeChanged;

  const SettingsDialog({
    super.key,
    required this.currentTranslation,
    required this.currentTitleFontSize,
    required this.currentBodyFontSize,
    required this.onTranslationChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late double _titleFontSize;
  late double _bodyFontSize;
  late TranslationSetting _selectedTranslation;
  final AuthService _authService = AuthService();
  bool _isSaving = false;
  String? _saveError;

  // 기본값
  static const double DEFAULT_TITLE_SIZE = 24.0;
  static const double DEFAULT_BODY_SIZE = 20.0;

  // 범위 수정!
  static const double MIN_TITLE_SIZE = 18.0;
  static const double MAX_TITLE_SIZE = 40.0;
  static const double MIN_BODY_SIZE = 14.0;
  static const double MAX_BODY_SIZE = 32.0;

  @override
  void initState() {
    super.initState();
    _titleFontSize = widget.currentTitleFontSize;
    _bodyFontSize = widget.currentBodyFontSize;
    _selectedTranslation = widget.currentTranslation;
  }

  void _resetToDefault() {
    setState(() {
      _titleFontSize = DEFAULT_TITLE_SIZE;
      _bodyFontSize = DEFAULT_BODY_SIZE;
      _selectedTranslation = TranslationSetting.defaults;
    });
  }

  void _showTranslationDialog() {
    showDialog(
      context: context,
      builder: (context) => TranslationDialog(
        currentTranslation: _selectedTranslation,
        onTranslationChanged: (translation) {
          setState(() {
            _selectedTranslation = translation;
          });
        },
      ),
    );
  }

  Future<void> _saveSettings() async {
    // 처음 쓰는 역본은 내려받은 뒤에 적용한다
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await BibleService().ensureLoaded(_selectedTranslation.versions);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveError = '역본을 불러오지 못했습니다. 인터넷 연결을 확인하고 다시 눌러주세요.';
      });
      return;
    }
    if (!mounted) return;
    widget.onTranslationChanged(_selectedTranslation);
    widget.onFontSizeChanged(_titleFontSize, _bodyFontSize);
    Navigator.pop(context);
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('정말 로그아웃 하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              '로그아웃',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pop(); // 설정 다이얼로그 닫기
        Navigator.of(context).pushReplacementNamed('/login'); // 로그인 화면으로
      }
    }
  }

  void _handleLogin() {
    Navigator.of(context).pop(); // 설정 다이얼로그 닫기

    // HomeScreen context에서 LoginScreen으로 교체
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  static const _buttonText =
      TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
  static const _buttonPadding =
      EdgeInsets.symmetric(horizontal: 8, vertical: 16);
  static final _buttonShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));

  /// 좁은 화면에서도 두 줄로 꺾이지 않는 버튼 글자
  Widget _buttonLabel(String text) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: _buttonText),
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 헤더 (고정)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '설정',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _resetToDefault,
                        tooltip: 'Default로 초기화',
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 스크롤 가능한 컨텐츠
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 역본 비교 버튼
                    InkWell(
                      onTap: _showTranslationDialog,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedTranslation.label,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[600]),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 글씨 크기 섹션
                    const Text(
                      '글씨 크기',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 책 이름 글씨 크기
                    const Text(
                      '책 이름 글씨 크기',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '요한복음 3장(개역개정)',
                          style: TextStyle(
                            fontSize: _titleFontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _titleFontSize,
                            min: MIN_TITLE_SIZE,
                            max: MAX_TITLE_SIZE,
                            divisions: ((MAX_TITLE_SIZE - MIN_TITLE_SIZE) / 2).round(),
                            onChanged: (value) {
                              setState(() {
                                _titleFontSize = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '${_titleFontSize.round()}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // 본문 글씨 크기
                    const Text(
                      '본문 글씨 크기',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '1. 하나님이 세상을 이처럼 사랑하사 독생자를 주셨으니',
                        style: TextStyle(
                          fontSize: _bodyFontSize,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _bodyFontSize,
                            min: MIN_BODY_SIZE,
                            max: MAX_BODY_SIZE,
                            divisions: ((MAX_BODY_SIZE - MIN_BODY_SIZE) / 2).round(),
                            onChanged: (value) {
                              setState(() {
                                _bodyFontSize = value;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '${_bodyFontSize.round()}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            if (_saveError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text(
                  _saveError!,
                  style: const TextStyle(fontSize: 13, color: Colors.red),
                ),
              ),

            // 저장·로그아웃 (고정): 스크롤하지 않아도 항상 보인다
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _authService.isLoggedIn
                        ? OutlinedButton(
                            onPressed: _handleLogout,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: _buttonPadding,
                              shape: _buttonShape,
                            ),
                            child: _buttonLabel('로그아웃'),
                          )
                        : ElevatedButton(
                            onPressed: _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF828282),
                              foregroundColor: Colors.white,
                              padding: _buttonPadding,
                              shape: _buttonShape,
                            ),
                            child: _buttonLabel('로그인'),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: _buttonPadding,
                        shape: _buttonShape,
                      ),
                      child: _buttonLabel(_isSaving ? '불러오는 중' : '저장'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}