import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:proclaim/models/bible_reading.dart';
import 'package:proclaim/services/reading_plan.dart';

void main() {
  QtPassage? parse(String text) => ReadingPlan.parsePassage(
        text,
        date: '2027-01-01',
        lastVerse: (book, chapter) => 53,
      );

  List<String> parts(String text) => parse(text)!
      .readings
      .map((r) =>
          '${r.book} ${r.startChapter}-${r.endChapter} ${r.verseRange ?? ''}'
              .trim())
      .toList();

  BibleReading reading(String book, String name, int chapter, [String? verse]) =>
      BibleReading(
        date: '',
        book: book,
        bookEng: '',
        startChapter: chapter,
        endChapter: chapter,
        fullName: name,
        fullNameEng: '',
        verseRange: verse,
      );

  group('큐티인 본문 표기', () {
    test('기본형과 줄임말', () {
      expect(parts('열왕기상 1:1-10'), ['왕상 1-1 1-10']);
      expect(parse('왕상1:1~10')!.label, '열왕기상 1:1-10');
      expect(parse('열왕기상 1장 1-10절')!.label, '열왕기상 1:1-10');
      expect(parts('요한삼서 1:1-15'), ['요삼 1-1 1-15']);
      expect(parts('요한복음 3:16'), ['요 3-3 16-16']);
    });

    test('장을 넘어가는 본문은 장별로 나뉜다', () {
      expect(parts('열왕기상 1:41-3:2'),
          ['왕상 1-1 41-53', '왕상 2-2 1-53', '왕상 3-3 1-2']);
    });

    test('장 전체와 여러 조각', () {
      expect(parse('시편 72편')!.label, '시편 72편');
      expect(parts('시편 72-73편'), ['시 72-73']);
      expect(parts('히브리서 13:1-6, 20-25'), ['히 13-13 1-6', '히 13-13 20-25']);
      expect(parse('아가 8:1-14; 디도서 1:1-4')!.label, '아가 8:1-14, 디도서 1:1-4');
    });

    test('이해할 수 없는 표기는 null', () {
      for (final bad in ['', '성탄절 특별본문', '열왕기상', '열왕기상 30:1-2', '열왕기상 1:10-1', '1:1-10']) {
        expect(parse(bad), isNull, reason: bad);
      }
    });
  });

  group('큐티인 시트', () {
    test('날짜와 본문을 읽는다', () {
      expect(
        ReadingPlan.parseQtCsv(
            '"날짜","본문"\r\n"2027-01-02","왕상 1:11-27"\r\n"2027. 1. 3","왕상 1:28-40"\n"2027-01-04",""'),
        {'2027-01-02': '왕상 1:11-27', '2027-01-03': '왕상 1:28-40'},
      );
    });

    test('탭이 없어 다른 시트가 돌아오면 무시한다', () {
      expect(
        ReadingPlan.parseQtCsv('"Date","Book"\n"2025-01-01","창"'),
        isEmpty,
      );
    });

    test('앱에 포함된 일정은 모두 해석된다', () {
      final plan = ReadingPlan.parseQtCsv(
          File('assets/qtin_plan.csv').readAsStringSync());
      expect(plan['2027-01-01'], '열왕기상 1:1-10');
      for (final text in plan.values) {
        expect(parse(text), isNotNull, reason: text);
      }
    });
  });

  test('맥체인 순서: 한 본문이 두 장에 걸쳐도 나뉘지 않는다', () {
    final result = ReadingPlan.mcheyneOrder(
      old: [
        reading('출', '출애굽기', 11),
        reading('출', '출애굽기', 12, '1-21'),
        reading('욥', '욥기', 29),
      ],
      second: [reading('눅', '누가복음', 14)],
      fourth: [reading('고전', '고린도전서', 15)],
    );
    expect(result.map(ReadingPlan.label), [
      '출애굽기 11장',
      '출애굽기 12:1-21',
      '누가복음 14장',
      '욥기 29장',
      '고린도전서 15장',
    ]);
  });

  test('카카오톡 안내문', () {
    final mcheyne = [
      reading('창', '창세기', 1),
      reading('마', '마태복음', 1),
      reading('스', '에스라', 1),
      reading('행', '사도행전', 1),
    ];
    final date = DateTime(2027, 1, 1);
    expect(
      ReadingPlan.shareMessage(
          date: date, qtLabel: '열왕기상 1:1-10', mcheyne: mcheyne),
      '''
📖 1월 1일 (금) 오늘의 말씀

🌿 말씀 묵상 | 큐티인
열왕기상 1:1-10

📚 말씀 통독 | 맥체인
• 창세기 1장
• 마태복음 1장
• 에스라 1장
• 사도행전 1장

👇오늘의 말씀읽기👇
https://rnbly.github.io/proclaim-app/''',
    );
    expect(
      ReadingPlan.shareMessage(date: date, qtLabel: null, mcheyne: mcheyne),
      isNot(contains('큐티인')),
    );
  });
}
