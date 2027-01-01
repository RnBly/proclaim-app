import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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

    test('영어 표기', () {
      String eng(String text) => parse(text)!.labelEng;
      expect(eng('열왕기상 1:1-10'), '1 Kings 1:1-10');
      expect(eng('시편 23편'), 'Psalm 23');
      expect(eng('시편 11-12편'), 'Psalms 11-12');
      expect(eng('출애굽기 11:1-12:21'), 'Exodus 11:1-12:21');
      expect(eng('예레미야 36장, 45장'), 'Jeremiah 36, 45');
      expect(eng('요한일서 1장'), '1 John 1');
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

  group('맥체인 표', () {
    final plan = ReadingPlan.parseMcheyneCsv(
        File('assets/mcheyne_plan.csv').readAsStringSync());

    test('365일 모두 네 본문이고 앱이 해석할 수 있다', () {
      expect(plan.length, 365);
      for (final texts in plan.values) {
        expect(texts.length, 4);
        for (final text in texts) {
          expect(parse(text)?.label, text);
        }
      }
    });

    test('공식 표의 순서를 따른다', () {
      expect(plan['01-01'], ['창세기 1장', '마태복음 1장', '에스라 1장', '사도행전 1장']);
      expect(plan['02-28'],
          ['출애굽기 11:1-12:21', '누가복음 14장', '욥기 29장', '고린도전서 15장']);
      // 7월 14일부터 둘째가 사도행전·서신서, 넷째가 복음서·시편
      expect(plan['07-14'],
          ['여호수아 20-21장', '사도행전 1장', '예레미야 10장', '마태복음 24장']);
      expect(plan['10-30'],
          ['열왕기하 11-12장', '디모데후서 2장', '호세아 3-4장', '시편 119:121-144']);
      expect(plan['12-31'],
          ['역대하 36장', '요한계시록 22장', '말라기 4장', '요한복음 21장']);
    });

    test('연도가 붙은 날짜도 읽고, 빈 칸이 있는 날과 다른 시트는 무시한다', () {
      expect(
        ReadingPlan.parseMcheyneCsv('"날짜","본문1","본문2","본문3","본문4"\n'
                '"2027. 1. 2","창 2","마 2","스 2","행 2"\n"01-03","창 3","","스 3","행 3"')
            .keys,
        ['01-02'],
      );
      expect(ReadingPlan.parseMcheyneCsv('"Date","Book"\n"2025-01-01","창"'),
          isEmpty);
    });
  });

  test('카카오톡 안내문', () {
    const mcheyne = ['창세기 1장', '마태복음 1장', '에스라 1장', '사도행전 1장'];
    final date = DateTime(2027, 1, 1);
    expect(
      ReadingPlan.shareMessage(
          date: date, qtLabel: '열왕기상 1:1-10', mcheyne: mcheyne),
      '''
[1월 1일 (금) 오늘의 말씀]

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
