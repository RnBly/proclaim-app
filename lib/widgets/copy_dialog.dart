/// copy_dialog.dart
///
/// 선택한 구절을 어떤 역본으로 복사할지 고르는 다이얼로그

import 'package:flutter/material.dart';
import '../models/bible_version.dart';
import '../services/bible_service.dart';

class CopyDialog extends StatelessWidget {
  final TranslationSetting translation;

  /// 고른 역본. 역본대조면 두 개가 차례대로 온다.
  final Function(List<BibleVersion>) onFormatSelected;

  const CopyDialog({
    super.key,
    required this.translation,
    required this.onFormatSelected,
  });

  @override
  Widget build(BuildContext context) {
    final base = translation.base;
    // 비교 역본을 고르지 않았으면 개역개정과 ESV를 짝으로 쓴다
    final compare = translation.compare ??
        (base == BibleVersion.korean ? BibleVersion.esv : BibleVersion.korean);
    final versions = [
      ...translation.versions,
      for (final v in BibleVersion.values)
        // 아직 받지 않은 역본은 내려받는 동안 복사 권한이 끊겨 제외한다
        if (!translation.versions.contains(v) && BibleService().isLoaded(v)) v,
    ];

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '복사 형식 선택',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            for (final v in versions) ...[
              _buildFormatOption(v.label, [v]),
              const SizedBox(height: 12),
            ],
            _buildFormatOption(
              '역본대조',
              [base, compare],
              description: '${base.label} + ${compare.label}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatOption(
    String label,
    List<BibleVersion> versions, {
    String? description,
  }) {
    return GestureDetector(
      onTap: () => onFormatSelected(versions),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            if (description != null)
              Text(
                description,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
          ],
        ),
      ),
    );
  }
}
