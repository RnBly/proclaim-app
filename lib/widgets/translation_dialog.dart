/// translation_dialog.dart
///
/// 번역 선택 다이얼로그
///
/// - 기준 역본: 본문으로 읽을 역본
/// - 비교 역본: 기준 역본 아래에 함께 보여줄 역본 (없음 가능)
/// - 기준 역본과 같은 역본은 비교 역본으로 고를 수 없다

import 'dart:async';

import 'package:flutter/material.dart';
import '../models/bible_version.dart';
import '../services/bible_service.dart';

class TranslationDialog extends StatefulWidget {
  final TranslationSetting currentTranslation;
  final Function(TranslationSetting) onTranslationChanged;

  const TranslationDialog({
    super.key,
    required this.currentTranslation,
    required this.onTranslationChanged,
  });

  @override
  State<TranslationDialog> createState() => _TranslationDialogState();
}

class _TranslationDialogState extends State<TranslationDialog> {
  // 좌우 칸을 구별하는 색
  static const MaterialColor _baseColor = Colors.blue;
  static const MaterialColor _compareColor = Colors.teal;

  late TranslationSetting _setting = widget.currentTranslation;

  void _select(TranslationSetting setting) {
    setState(() => _setting = setting);
    // 저장을 누르기 전에 미리 받아둔다. 실패하면 저장할 때 다시 시도한다.
    unawaited(BibleService().ensureLoaded(setting.versions).catchError((_) {}));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '번역 선택',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              // 한 사각형을 가운데 선으로 나눠 왼쪽은 기준, 오른쪽은 비교
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildColumn('기준 역본', _baseColor, [
                          for (final v in BibleVersion.values)
                            _buildOption(
                              v.label,
                              v.language,
                              color: _baseColor,
                              selected: _setting.base == v,
                              onTap: () => _select(_setting.withBase(v)),
                            ),
                        ]),
                      ),
                      Expanded(
                        child: _buildColumn('비교 역본', _compareColor, leftLine: true, [
                          for (final v in BibleVersion.values)
                            _buildOption(
                              v.label,
                              v.language,
                              color: _compareColor,
                              selected: _setting.compare == v,
                              onTap: _setting.base == v
                                  ? null
                                  : () => _select(_setting.withCompare(v)),
                            ),
                          _buildOption(
                            '없음',
                            '기준 역본만',
                            color: _compareColor,
                            selected: _setting.compare == null,
                            onTap: () => _select(_setting.withCompare(null)),
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onTranslationChanged(_setting);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    '확인',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// [leftLine]이면 왼쪽에 선을 긋는다 (제목 줄은 흰색, 그 아래는 회색)
  Widget _buildColumn(
    String title,
    MaterialColor color,
    List<Widget> options, {
    bool leftLine = false,
  }) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: color.shade600,
              border: leftLine
                  ? const Border(left: BorderSide(color: Colors.white))
                  : null,
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
              decoration: BoxDecoration(
                border: leftLine
                    ? Border(left: BorderSide(color: Colors.grey.shade300))
                    : null,
              ),
              child: Column(
                children: [
                  for (final option in options) ...[
                    option,
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// [onTap]이 없으면 고를 수 없는 항목으로 흐리게 표시한다
  Widget _buildOption(
    String label,
    String description, {
    required MaterialColor color,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    final textColor = !enabled
        ? Colors.grey.shade400
        : (selected ? color.shade700 : Colors.black87);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 56,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: !enabled
                ? Colors.grey.withOpacity(0.15)
                : (selected ? color.shade50 : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? color.shade600 : Colors.grey.shade300,
              width: selected ? 2 : 1,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11,
                    color: enabled ? Colors.black54 : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
