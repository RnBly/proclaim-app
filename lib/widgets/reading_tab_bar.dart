/// reading_tab_bar.dart
///
/// 홈 화면 상단의 페이지 표시 (말씀 묵상 · 큐티인 / 말씀 통독 · 맥체인)

import 'package:flutter/material.dart';

class ReadingTabBar extends StatelessWidget {
  final int currentPage;
  final ValueChanged<int> onTap;

  const ReadingTabBar({
    super.key,
    required this.currentPage,
    required this.onTap,
  });

  static const _tabs = [
    ('말씀 묵상', '큐티인'),
    ('말씀 통독', '맥체인'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < _tabs.length; i++) Expanded(child: _buildTab(i)),
        ],
      ),
    );
  }

  Widget _buildTab(int index) {
    const accent = Color(0xFFCE6E26);
    final selected = index == currentPage;
    final (title, source) = _tabs[index];

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onTap(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? accent : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                TextSpan(
                  text: '  $source',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? accent : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }
}
