/**
 * bible_page.dart
 * 
 * 성경 본문을 표시하는 페이지
 * 
 * 주요 기능:
 * - 한글/영어/비교 모드 지원
 * - 절 선택 기능 (탭하여 선택/해제)
 * - 선택된 절 복사 (CopyDialog)
 * - 묵상 작성 (MeditationWritingDialog)
 * - 폰트 크기 조절 (설정에서)
 * - 구절 하이라이트 (묵상이 있는 경우)
 * 
 * UI 구성:
 * - AppBar: 제목, 역본 전환 버튼
 * - Body: 성경 본문 (ScrollView)
 * - BottomSheet: 선택된 절이 있을 때 표시
 */

import 'package:flutter/material.dart';
import '../services/bible_service.dart';
import '../services/reading_plan.dart';
import '../models/bible_reading.dart';
import 'translation_dialog.dart';
import '../config/meditation_colors.dart';

class BiblePage extends StatefulWidget {
  final String sheetType;
  final DateTime selectedDate;
  final Translation translation;
  final Set<String> selectedVerses;
  final Map<String, String> highlightedVerses;
  final Function(String) onVerseToggle;
  final Function(String, int, int)? onMeditationView;
  final double titleFontSize;
  final double bodyFontSize;
  final Function(double, String)? onScrollProgressChanged;
  final bool isLoggedIn;
  final bool isCompleted;
  final VoidCallback? onCompletePressed;
  final VoidCallback? onLoginPrompt;
  final double initialProgress;

  /// 본문 위에 역본에 맞는 언어로 보여줄 오늘의 본문 목록
  final List<QtPassage> summary;
  final String emptyMessage;

  const BiblePage({
    super.key,
    required this.sheetType,
    required this.selectedDate,
    required this.translation,
    required this.selectedVerses,
    required this.highlightedVerses,
    required this.onVerseToggle,
    this.onMeditationView,
    required this.titleFontSize,
    required this.bodyFontSize,
    this.onScrollProgressChanged,
    this.isLoggedIn = false,
    this.isCompleted = false,
    this.onCompletePressed,
    this.onLoginPrompt,
    this.initialProgress = 0.0,
    this.summary = const [],
    this.emptyMessage = '데이터를 불러올 수 없습니다',
  });

  @override
  State<BiblePage> createState() => _BiblePageState();
}

class _BiblePageState extends State<BiblePage> {
  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;
  bool _suppressScrollCallback = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollProgress);
    // 마지막 읽은 위치로 이동
    if (widget.initialProgress > 0.01) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted && _scrollController.hasClients) {
            final maxScroll = _scrollController.position.maxScrollExtent;
            if (maxScroll > 0) {
              _suppressScrollCallback = true;
              _scrollController.jumpTo(maxScroll * widget.initialProgress);
              // 한 프레임 후 억제 해제
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _suppressScrollCallback = false;
              });
            }
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateScrollProgress() {
    if (_suppressScrollCallback) return;
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      final progress = maxScroll > 0 ? (currentScroll / maxScroll).clamp(0.0, 1.0) : 0.0;
      setState(() {
        _scrollProgress = progress;
      });
      widget.onScrollProgressChanged?.call(progress, widget.sheetType);
    }
  }

  // 시편인지 확인하는 헬퍼 함수
  bool _isPsalm(String bookName) {
    return bookName == '시' || bookName == 'Ps';
  }

  // 장/편 표시 텍스트 생성
  String _getChapterText(String bookName, int chapter, {bool isEnglish = false}) {
    if (_isPsalm(bookName)) {
      return isEnglish ? 'Chapter $chapter' : '$chapter편';
    }
    return isEnglish ? 'Chapter $chapter' : '$chapter장';
  }

  // 장의 일부만 읽는 날의 절 범위 (예: " 1-10절")
  String _getVerseRangeText(BibleReading reading, {bool isEnglish = false}) {
    final range = reading.verseRange?.replaceAll(' ', '') ?? '';
    if (range.isEmpty) return '';
    final ends = range.split('-');
    final text = ends.length == 2 && ends[0] == ends[1] ? ends[0] : range;
    return isEnglish ? ':$text' : ' $text절';
  }

  Widget _buildSummary() {
    final summary = widget.summary;
    if (summary.isEmpty) return const SizedBox.shrink();
    const style = TextStyle(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: Color(0xFF9A4E16),
    );
    final korean = summary.map((p) => p.label).toList();
    final english = summary.map((p) => p.labelEng).toList();

    // 한 줄에 두 본문씩. 이름이 길면 줄을 바꾸지 않고 글자를 줄인다
    List<Widget> lines(List<String> labels, TextStyle style) => [
          for (int i = 0; i < labels.length; i += 2)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(labels.skip(i).take(2).join(' · '), style: style),
            ),
        ];

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFCE6E26).withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          if (widget.translation != Translation.esv) ...lines(korean, style),
          if (widget.translation == Translation.compare)
            const SizedBox(height: 6),
          if (widget.translation != Translation.korean)
            ...lines(
              english,
              widget.translation == Translation.esv
                  ? style
                  : style.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 같은 날짜의 모든 읽기 계획 가져오기
    final readings = BibleService().getAllReadingsForDate(widget.selectedDate, widget.sheetType);

    if (readings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.emptyMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        // 메인 콘텐츠
        if (widget.translation == Translation.korean)
          _buildKoreanView(readings)
        else if (widget.translation == Translation.esv)
          _buildEsvView(readings)
        else
          _buildCompareView(readings),

        // 스크롤 진행도 표시 (오른쪽)
        Positioned(
          right: 4,
          top: 20,
          bottom: 20,
          child: _buildScrollIndicator(),
        ),
      ],
    );
  }

  Widget _buildScrollIndicator() {
    return Container(
      width: 3,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(1.5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final indicatorHeight = constraints.maxHeight * 0.1;
          final maxOffset = constraints.maxHeight - indicatorHeight;
          final currentOffset = maxOffset * _scrollProgress;

          return Stack(
            children: [
              Positioned(
                top: currentOffset,
                child: Container(
                  width: 3,
                  height: indicatorHeight,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }


  Widget _buildCompletionButton() {
    // 한달 통독 페이지에서만 표시
    final isMonthly = widget.sheetType == 'monthly' || widget.sheetType == 'monthly_psalms';
    if (!isMonthly) return const SizedBox.shrink();

    final isPsalms = widget.sheetType == 'monthly_psalms';
    final label = isPsalms ? '시편 읽기 완료 →' : '구·신약 읽기 완료';

    if (!widget.isLoggedIn) {
      // 비로그인: 비활성화된 버튼, 탭하면 로그인 유인
      return GestureDetector(
        onTap: widget.onLoginPrompt,
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 30, 20, 40),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade400),
              const SizedBox(width: 8),
              Text(
                '$label (로그인 필요)',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.isCompleted) {
      // 완료 상태: 비활성화
      return Container(
        margin: const EdgeInsets.fromLTRB(20, 30, 20, 40),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 18, color: Colors.blue.shade300),
            const SizedBox(width: 8),
            Text(
              '읽기 완료!',
              style: TextStyle(
                fontSize: 15,
                color: Colors.blue.shade300,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // 로그인 + 미완료: 활성화 버튼
    return GestureDetector(
      onTap: widget.onCompletePressed,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 30, 20, 40),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.blue.shade700,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKoreanView(List<BibleReading> readings) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        _buildSummary(),

        // 각 읽기 계획에 대해 콘텐츠 생성
        for (var reading in readings) ...[
          // 각 장별로 분리하여 표시
          for (int chapter = reading.startChapter; chapter <= reading.endChapter; chapter++) ...[
            // 책 제목 + 장/편
            Padding(
              padding: EdgeInsets.only(
                bottom: 20,
                top: chapter == reading.startChapter ? 0 : 30,
              ),
              child: Text(
                '${reading.fullName} ${_getChapterText(reading.book, chapter)}${_getVerseRangeText(reading)}',
                style: TextStyle(
                  fontSize: widget.titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // 해당 장의 구절들
            ..._buildChapterVerses(reading, chapter),
          ],

          // 읽기 계획이 여러 개인 경우 구분선 추가
          if (readings.length > 1 && reading != readings.last)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Divider(
                color: Colors.grey.shade300,
                thickness: 2,
              ),
            ),
        ],

        // 완료 버튼
        _buildCompletionButton(),
      ],
    );
  }

  List<Widget> _buildChapterVerses(BibleReading reading, int chapter) {
    final verses = BibleService().getVerses(
      reading.book,
      chapter,
      chapter,
      verseRange: reading.verseRange,
    );

    return verses.map((verse) {
      final key = verse.key;
      final isSelected = widget.selectedVerses.contains(key);
      final highlightKey = '${verse.book}-${verse.chapter}-${verse.verseNumber}';
      final highlightColor = widget.highlightedVerses[highlightKey];

      return GestureDetector(
        onTap: () => widget.onVerseToggle(key),
        onLongPress: highlightColor != null
            ? () => widget.onMeditationView?.call(verse.book, verse.chapter, verse.verseNumber)
            : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.withOpacity(0.1)
                : (highlightColor != null
                ? (MeditationColors.getColor(highlightColor) ?? Colors.grey).withOpacity(0.2)
                : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? Colors.blue
                  : (highlightColor != null
                  ? (MeditationColors.getColor(highlightColor) ?? Colors.grey)
                  : Colors.transparent),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              // 구절 텍스트
              Padding(
                padding: highlightColor != null
                    ? const EdgeInsets.only(right: 30)
                    : EdgeInsets.zero,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${verse.verseNumber}. ',
                        style: TextStyle(
                          fontSize: widget.bodyFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade600,
                        ),
                      ),
                      TextSpan(
                        text: verse.text,
                        style: TextStyle(
                          fontSize: widget.bodyFontSize,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 묵상 아이콘 (하이라이트된 구절에만 표시)
              if (highlightColor != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => widget.onMeditationView?.call(verse.book, verse.chapter, verse.verseNumber),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Text(
                        '📄',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildEsvView(List<BibleReading> readings) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        _buildSummary(),

        // 각 읽기 계획에 대해 콘텐츠 생성
        for (var reading in readings) ...[
          // 각 장별로 분리하여 표시
          for (int chapter = reading.startChapter; chapter <= reading.endChapter; chapter++) ...[
            // 책 제목 + Chapter
            Padding(
              padding: EdgeInsets.only(
                bottom: 20,
                top: chapter == reading.startChapter ? 0 : 30,
              ),
              child: Text(
                '${reading.fullNameEng} ${_getChapterText(reading.bookEng, chapter, isEnglish: true)}${_getVerseRangeText(reading, isEnglish: true)}',
                style: TextStyle(
                  fontSize: widget.titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // 해당 장의 구절들
            ..._buildEsvChapterVerses(reading, chapter),
          ],

          // 읽기 계획이 여러 개인 경우 구분선 추가
          if (readings.length > 1 && reading != readings.last)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Divider(
                color: Colors.grey.shade300,
                thickness: 2,
              ),
            ),
        ],

        // 완료 버튼
        _buildCompletionButton(),
      ],
    );
  }

  List<Widget> _buildEsvChapterVerses(BibleReading reading, int chapter) {
    final verses = BibleService().getEsvVerses(
      reading.bookEng,
      chapter,
      chapter,
      verseRange: reading.verseRange,
    );

    final koreanVerses = BibleService().getVerses(
      reading.book,
      chapter,
      chapter,
      verseRange: reading.verseRange,
    );

    return verses.map((verse) {
      final koreanVerse = koreanVerses.firstWhere(
            (v) => v.chapter == verse.chapter && v.verseNumber == verse.verseNumber,
        orElse: () => Verse(book: '', chapter: 0, verseNumber: 0, text: ''),
      );

      final key = koreanVerse.key;
      final isSelected = widget.selectedVerses.contains(key);
      final highlightKey = '${reading.book}-${verse.chapter}-${verse.verseNumber}';
      final highlightColor = widget.highlightedVerses[highlightKey];

      return GestureDetector(
        onTap: () => widget.onVerseToggle(key),
        onLongPress: highlightColor != null
            ? () => widget.onMeditationView?.call(reading.book, verse.chapter, verse.verseNumber)
            : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.withOpacity(0.1)
                : (highlightColor != null
                ? (MeditationColors.getColor(highlightColor) ?? Colors.grey).withOpacity(0.2)
                : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? Colors.blue
                  : (highlightColor != null
                  ? (MeditationColors.getColor(highlightColor) ?? Colors.grey)
                  : Colors.transparent),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              // 구절 텍스트
              Padding(
                padding: highlightColor != null
                    ? const EdgeInsets.only(right: 30)
                    : EdgeInsets.zero,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${verse.verseNumber}. ',
                        style: TextStyle(
                          fontSize: widget.bodyFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade600,
                        ),
                      ),
                      TextSpan(
                        text: verse.text,
                        style: TextStyle(
                          fontSize: widget.bodyFontSize,
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 묵상 아이콘
              if (highlightColor != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => widget.onMeditationView?.call(reading.book, verse.chapter, verse.verseNumber),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Text(
                        '📄',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildCompareView(List<BibleReading> readings) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        _buildSummary(),

        // 각 읽기 계획에 대해 콘텐츠 생성
        for (var reading in readings) ...[
          // 각 장별로 분리하여 표시
          for (int chapter = reading.startChapter; chapter <= reading.endChapter; chapter++) ...[
            // 책 제목 (한글 + 영문)
            Padding(
              padding: EdgeInsets.only(
                bottom: 8,
                top: chapter == reading.startChapter ? 0 : 30,
              ),
              child: Text(
                '${reading.fullName} ${_getChapterText(reading.book, chapter)}${_getVerseRangeText(reading)}',
                style: TextStyle(
                  fontSize: widget.titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Text(
                '${reading.fullNameEng} ${_getChapterText(reading.bookEng, chapter, isEnglish: true)}${_getVerseRangeText(reading, isEnglish: true)}',
                style: TextStyle(
                  fontSize: widget.titleFontSize - 2,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // 해당 장의 구절들
            ..._buildCompareChapterVerses(reading, chapter),
          ],

          // 읽기 계획이 여러 개인 경우 구분선 추가
          if (readings.length > 1 && reading != readings.last)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Divider(
                color: Colors.grey.shade300,
                thickness: 2,
              ),
            ),
        ],

        // 완료 버튼
        _buildCompletionButton(),
      ],
    );
  }

  List<Widget> _buildCompareChapterVerses(BibleReading reading, int chapter) {
    final koreanVerses = BibleService().getVerses(
      reading.book,
      chapter,
      chapter,
      verseRange: reading.verseRange,
    );

    final esvVerses = BibleService().getEsvVerses(
      reading.bookEng,
      chapter,
      chapter,
      verseRange: reading.verseRange,
    );

    return koreanVerses.map((koreanVerse) {
      final esvVerse = esvVerses.firstWhere(
            (v) => v.chapter == koreanVerse.chapter && v.verseNumber == koreanVerse.verseNumber,
        orElse: () => Verse(book: '', chapter: 0, verseNumber: 0, text: ''),
      );

      final key = koreanVerse.key;
      final isSelected = widget.selectedVerses.contains(key);
      final highlightKey = '${koreanVerse.book}-${koreanVerse.chapter}-${koreanVerse.verseNumber}';
      final highlightColor = widget.highlightedVerses[highlightKey];

      return GestureDetector(
        onTap: () => widget.onVerseToggle(key),
        onLongPress: highlightColor != null
            ? () => widget.onMeditationView?.call(koreanVerse.book, koreanVerse.chapter, koreanVerse.verseNumber)
            : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.blue.withOpacity(0.1)
                : (highlightColor != null
                ? (MeditationColors.getColor(highlightColor) ?? Colors.grey).withOpacity(0.2)
                : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? Colors.blue
                  : (highlightColor != null
                  ? (MeditationColors.getColor(highlightColor) ?? Colors.grey)
                  : Colors.transparent),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              // 구절 내용
              Padding(
                padding: highlightColor != null
                    ? const EdgeInsets.only(right: 30)
                    : EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 한글 구절
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${koreanVerse.verseNumber}. ',
                            style: TextStyle(
                              fontSize: widget.bodyFontSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade600,
                            ),
                          ),
                          TextSpan(
                            text: koreanVerse.text,
                            style: TextStyle(
                              fontSize: widget.bodyFontSize,
                              height: 1.4,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (esvVerse.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      // const Divider(height: ),
                      const SizedBox(height: 2),
                      // 영문 구절
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${esvVerse.verseNumber}. ',
                              style: TextStyle(
                                fontSize: widget.bodyFontSize - 2,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            TextSpan(
                              text: esvVerse.text,
                              style: TextStyle(
                                fontSize: widget.bodyFontSize - 1,
                                height: 1.4,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // 묵상 아이콘
              if (highlightColor != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => widget.onMeditationView?.call(koreanVerse.book, koreanVerse.chapter, koreanVerse.verseNumber),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Text(
                        '📄',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }).toList();
  }
}