/// reading_plan.dart
///
/// 읽기 계획 계산 로직 (화면·네트워크와 분리된 순수 함수)
///
/// - 큐티인: "열왕기상 1:1-10" 같은 본문 표기를 읽어 BibleReading으로 변환
/// - 맥체인: 하루 네 본문이 순서대로 적힌 표 읽기
/// - 카카오톡에 올릴 "오늘의 본문" 안내문 만들기

import '../models/bible_book.dart';
import '../models/bible_reading.dart';
import '../models/bible_version.dart';

/// 본문 한 건 (한 칸에 적힌 표기 하나)
class QtPassage {
  /// 화면과 안내문에 쓰는 표기 (예: "열왕기상 1:1-10")
  final String label;

  /// 영어 표기 (예: "1 Kings 1:1-10")
  final String labelEng;

  /// 일본어 표기 (예: "列王紀上 1:1-10")
  final String labelJa;
  final List<BibleReading> readings;

  const QtPassage({
    required this.label,
    required this.labelEng,
    required this.labelJa,
    required this.readings,
  });

  String labelFor(BibleVersion version) {
    switch (version) {
      case BibleVersion.korean:
        return label;
      case BibleVersion.esv:
        return labelEng;
      case BibleVersion.japanese:
        return labelJa;
    }
  }
}

class ReadingPlan {
  ReadingPlan._();

  static const String shareLink = 'https://rnbly.github.io/proclaim-app/';

  /// 시트마다 표기가 다른 책 이름
  static const Map<String, String> _aliases = {
    '요한일서': '요일',
    '요한이서': '요이',
    '요한삼서': '요삼',
  };

  static final Map<String, BibleBook> _booksByName = () {
    final books = BibleBook.getAllBooks();
    final map = <String, BibleBook>{
      for (final b in books) b.koreanName: b,
      for (final b in books) b.koreanShort: b,
    };
    _aliases.forEach((alias, short) => map[alias] = map[short]!);
    return map;
  }();

  /// 화면 표기는 시트에서 쓰는 이름을 따른다 (요한1서 → 요한일서)
  static String _displayName(BibleBook book) => _aliases.entries
      .firstWhere((e) => e.value == book.koreanShort,
          orElse: () => MapEntry(book.koreanName, ''))
      .key;

  /// 긴 이름부터 비교해야 "요한복음"이 "요"로 잘못 읽히지 않는다
  static final List<String> _bookNames = _booksByName.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ========== 큐티인 ==========

  /// 큐티인 시트(CSV)를 날짜 → 본문 표기로 변환.
  ///
  /// 구글 시트는 없는 탭을 요청하면 오류 대신 첫 번째 탭을 돌려준다.
  /// 그래서 머리글에 "날짜"와 "본문"이 없으면 빈 결과를 반환한다.
  static Map<String, String> parseQtCsv(String csv) {
    final lines = csv
        .replaceFirst('\uFEFF', '')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return {};

    final header = _splitCsvLine(lines.first);
    final dateCol = header.indexOf('날짜');
    final textCol = header.indexOf('본문');
    if (dateCol < 0 || textCol < 0) return {};

    final result = <String, String>{};
    for (final line in lines.skip(1)) {
      final row = _splitCsvLine(line);
      if (row.length <= dateCol || row.length <= textCol) continue;
      final match =
          RegExp(r'^(\d{4})\D+(\d{1,2})\D+(\d{1,2})').firstMatch(row[dateCol]);
      if (match == null || row[textCol].isEmpty) continue;
      final date = DateTime(int.parse(match[1]!), int.parse(match[2]!),
          int.parse(match[3]!));
      result[dateKey(date)] = row[textCol];
    }
    return result;
  }

  static List<String> _splitCsvLine(String line) {
    final fields = <String>[];
    final buffer = StringBuffer();
    var quoted = false;
    for (final char in line.split('')) {
      if (char == '"') {
        quoted = !quoted;
      } else if (char == ',' && !quoted) {
        fields.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    fields.add(buffer.toString().trim());
    return fields;
  }

  /// 본문 표기를 해석한다. 이해할 수 없는 표기면 null.
  ///
  /// 지원: "열왕기상 1:1-10", "왕상 1:41-2:12", "시편 72편", "시편 72-73편",
  ///       "열왕기상 1장 1-10절", "히브리서 13:1-6, 20-25"
  ///
  /// [lastVerse]는 장의 마지막 절 번호 (장을 넘어가는 본문에 필요).
  static QtPassage? parsePassage(
    String input, {
    required String date,
    required int Function(String book, int chapter) lastVerse,
  }) {
    final text = input
        .replaceAll(RegExp(r'[–—−~∼～]'), '-')
        .replaceAll('：', ':')
        .trim();

    final readings = <BibleReading>[];
    final labels = <String>[];
    final labelsEng = <String>[];
    final labelsJa = <String>[];
    BibleBook? book;
    int? verseChapter; // 바로 앞 조각이 절 단위였다면 그 장

    for (final part in text.split(RegExp(r'[,;]'))) {
      var rest = part.trim();
      if (rest.isEmpty) continue;

      var namesBook = false;
      for (final name in _bookNames) {
        if (rest.startsWith(name) &&
            RegExp(r'^\s*\d').hasMatch(rest.substring(name.length))) {
          book = _booksByName[name];
          rest = rest.substring(name.length);
          namesBook = true;
          verseChapter = null;
          break;
        }
      }
      if (book == null) return null;

      final range = rest
          .replaceAllMapped(RegExp(r'[장편]\s*(\d)'), (m) => ':${m[1]}')
          .replaceAll(RegExp(r'[장편절\s]'), '');
      final m = RegExp(r'^(\d+)(?::(\d+))?(?:-(\d+)(?::(\d+))?)?$')
          .firstMatch(range);
      if (m == null) return null;
      final a = int.parse(m[1]!);
      final b = m[2] == null ? null : int.parse(m[2]!);
      final c = m[3] == null ? null : int.parse(m[3]!);
      final d = m[4] == null ? null : int.parse(m[4]!);

      int startChapter, endChapter;
      int? startVerse, endVerse;
      if (b == null && d == null && verseChapter != null) {
        // "13:1-6, 20-25"의 뒷부분: 같은 장의 절
        startChapter = endChapter = verseChapter;
        startVerse = a;
        endVerse = c ?? a;
      } else if (b == null) {
        if (d != null) return null;
        startChapter = a;
        endChapter = c ?? a;
      } else {
        startChapter = a;
        startVerse = b;
        endChapter = d == null ? a : c!;
        endVerse = d ?? c ?? b;
      }

      if (startChapter < 1 ||
          endChapter < startChapter ||
          endChapter > book.totalChapters) {
        return null;
      }
      if (startVerse != null &&
          (startVerse < 1 ||
              (startChapter == endChapter && endVerse! < startVerse))) {
        return null;
      }

      BibleReading reading(int from, int to, String? verses) => BibleReading(
            date: date,
            book: book!.koreanShort,
            bookEng: book.englishShort,
            startChapter: from,
            endChapter: to,
            fullName: _displayName(book),
            fullNameEng: book.englishName,
            verseRange: verses,
          );

      if (startVerse == null) {
        readings.add(reading(startChapter, endChapter, null));
      } else {
        // 장마다 절 범위가 다르므로 장 단위로 나눈다
        for (var ch = startChapter; ch <= endChapter; ch++) {
          final from = ch == startChapter ? startVerse : 1;
          final to = ch == endChapter
              ? endVerse!
              : lastVerse(book.koreanShort, ch);
          readings.add(reading(ch, ch, '$from-$to'));
        }
      }
      verseChapter = startVerse == null ? null : endChapter;

      final unit = startVerse == null ? _chapterUnit(book.koreanShort) : '';
      labels.add('${namesBook ? '${_displayName(book)} ' : ''}$range$unit');
      // 시편 한 편은 단수로 쓴다 (Psalm 23, Psalms 23-24)
      final bookEng = book.koreanShort == '시' && startChapter == endChapter
          ? 'Psalm'
          : book.englishName;
      labelsEng.add('${namesBook ? '$bookEng ' : ''}$range');
      final bookJa = BibleVersion.japaneseName(book.koreanShort);
      final unitJa =
          startVerse != null ? '' : (book.koreanShort == '시' ? '篇' : '章');
      labelsJa.add('${namesBook ? '$bookJa ' : ''}$range$unitJa');
    }

    if (readings.isEmpty) return null;
    return QtPassage(
      label: labels.join(', '),
      labelEng: labelsEng.join(', '),
      labelJa: labelsJa.join(', '),
      readings: readings,
    );
  }

  // ========== 맥체인 ==========

  /// 맥체인 시트(CSV)를 "MM-dd" → 네 본문으로 변환. 칸 순서가 곧 읽는 순서다.
  ///
  /// 해마다 같은 표를 쓰므로 연도는 무시한다. 머리글이 다르면(탭이 없어 다른
  /// 시트가 돌아온 경우) 빈 결과, 네 칸이 다 차지 않은 날은 건너뛴다.
  static Map<String, List<String>> parseMcheyneCsv(String csv) {
    final lines = csv
        .replaceFirst('\uFEFF', '')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (lines.isEmpty) return {};

    final header = _splitCsvLine(lines.first);
    final dateCol = header.indexOf('날짜');
    final cols = [for (var i = 1; i <= 4; i++) header.indexOf('본문$i')];
    if (dateCol < 0 || cols.contains(-1)) return {};

    final result = <String, List<String>>{};
    for (final line in lines.skip(1)) {
      final row = _splitCsvLine(line);
      if (row.length < header.length) continue;
      final match = RegExp(r'^(?:\d{4}\D+)?(\d{1,2})\D+(\d{1,2})(?!\d)')
          .firstMatch(row[dateCol]);
      final texts = [for (final c in cols) row[c]];
      if (match == null || texts.any((t) => t.isEmpty)) continue;
      result['${match[1]!.padLeft(2, '0')}-${match[2]!.padLeft(2, '0')}'] =
          texts;
    }
    return result;
  }

  // ========== 표기 ==========

  /// "1월 1일 (금)"
  static String dateLabel(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 (${weekdays[date.weekday - 1]})';
  }

  static String _chapterUnit(String book) => book == '시' ? '편' : '장';

  /// 카카오톡에 올릴 안내문. 본문이 없는 항목은 통째로 뺀다.
  static String shareMessage({
    required DateTime date,
    required String? qtLabel,
    required List<String> mcheyne,
  }) {
    final sections = [
      '[${dateLabel(date)} 오늘의 말씀]',
      if (qtLabel != null) '🌿 말씀 묵상 | 큐티인\n$qtLabel',
      if (mcheyne.isNotEmpty)
        '📚 말씀 통독 | 맥체인\n${mcheyne.map((text) => '• $text').join('\n')}',
      '👇오늘의 말씀읽기👇\n$shareLink',
    ];
    return sections.join('\n\n');
  }
}
