import 'package:flutter/material.dart' hide DatePickerDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:proclaim/models/bible_book.dart';
import 'package:proclaim/models/bible_reading.dart';
import 'package:proclaim/models/bible_version.dart';
import 'package:proclaim/services/bible_service.dart';
import 'package:proclaim/services/reading_plan.dart';
import 'package:proclaim/services/verse_copy.dart';
import 'package:proclaim/widgets/translation_dialog.dart';

const ko = BibleVersion.korean;
const esv = BibleVersion.esv;
const ja = BibleVersion.japanese;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bible = BibleService();
  setUpAll(() => bible.ensureLoaded(BibleVersion.values));

  group('번역 선택', () {
    test('예전에 저장한 설정을 그대로 읽는다', () {
      expect(TranslationSetting.decode('korean'), const TranslationSetting(ko));
      expect(TranslationSetting.decode('esv'), const TranslationSetting(esv));
      expect(TranslationSetting.decode('compare'),
          const TranslationSetting(ko, esv));
      expect(TranslationSetting.decode(null), const TranslationSetting(ko));
      expect(TranslationSetting.decode('모름'), const TranslationSetting(ko));
    });

    test('모든 조합을 저장했다가 다시 읽는다', () {
      for (final base in BibleVersion.values) {
        for (final compare in [null, ...BibleVersion.values]) {
          final setting = TranslationSetting(base, compare);
          expect(setting.compare, compare == base ? isNull : compare);
          expect(TranslationSetting.decode(setting.encode()), setting);
        }
      }
    });

    test('비교 역본을 기준으로 고르면 자리를 바꾼다', () {
      const setting = TranslationSetting(ko, ja);
      expect(setting.withBase(ja), const TranslationSetting(ja, ko));
      expect(setting.withBase(esv), const TranslationSetting(esv, ja));
      expect(const TranslationSetting(ko).withBase(ja),
          const TranslationSetting(ja));
    });
  });

  test('세 역본에 모든 책과 장이 있고 빈 절이 없다', () {
    for (final version in BibleVersion.values) {
      for (final book in BibleBook.getAllBooks()) {
        for (var ch = 1; ch <= book.totalChapters; ch++) {
          final verses =
              bible.getVerses(book.koreanShort, ch, ch, version: version);
          final name = '${version.code} ${book.koreanShort} $ch';
          expect(verses, isNotEmpty, reason: name);
          if (version == ja) {
            expect(verses.map((v) => v.verseNumber),
                [for (var i = 1; i <= verses.length; i++) i],
                reason: name);
          }
          expect(verses.every((v) => v.text.trim().isNotEmpty), isTrue,
              reason: name);
        }
      }
    }
  });

  test('일본어 책 이름이 66권 모두 다르게 있다', () {
    final names = BibleBook.getAllBooks()
        .map((b) => BibleVersion.japaneseName(b.koreanShort))
        .toSet();
    expect(names, hasLength(66));
    expect(names.any((n) => RegExp('[가-힣]').hasMatch(n)), isFalse);
  });

  group('본문 줄', () {
    test('기준 역본에 없는 절도 비교 역본에서 보여준다', () {
      final rows =
          bible.getVerseRows(const TranslationSetting(ko, ja), '계', 12);
      expect(rows.last.number, 18);
      expect(rows.last.baseText, isEmpty);
      expect(rows.last.compareText, 'そして、海の砂の上に立った。');
    });

    test('ESV의 각주 표시만 있는 절은 끼워 넣지 않는다', () {
      final rows =
          bible.getVerseRows(const TranslationSetting(ko, esv), '행', 24);
      expect(rows.map((r) => r.number), isNot(contains(7)));
    });

    test('묶인 절은 읽을 범위의 첫 절에 본문이 나온다', () {
      final all = bible.getVerses('민', 15, 15, version: ja);
      expect(all[4].text, '（4節に含まれる）');
      final part =
          bible.getVerses('민', 15, 15, verseRange: '5-6', version: ja);
      expect(part.first.text, startsWith('その供え物を'));
    });
  });

  test('제목과 본문 목록을 역본에 맞게 적는다', () {
    final p = ReadingPlan.parsePassage('열왕기상 1:1-10',
        date: '2027-01-01', lastVerse: (_, __) => 1)!;
    final BibleReading r = p.readings.single;
    expect(ko.heading(r, 1), '열왕기상 1장 1-10절');
    expect(esv.heading(r, 1), '1 Kings Chapter 1:1-10');
    expect(ja.heading(r, 1), '列王紀上 1章 1-10節');
    expect(BibleVersion.values.map(p.labelFor),
        ['열왕기상 1:1-10', '1 Kings 1:1-10', '列王紀上 1:1-10']);

    final psalm = ReadingPlan.parsePassage('시편 23편',
        date: '2027-01-01', lastVerse: (_, __) => 1)!;
    expect(psalm.labelJa, '詩篇 23篇');
    expect(ja.heading(psalm.readings.single, 23), '詩篇 23篇');
  });

  group('구절 복사', () {
    String copy(List<VerseRef> refs, List<BibleVersion> versions) =>
        VerseCopy.format(refs, versions, (v, r) => '${v.code}${r.verse}');

    test('이어진 절은 묶고 떨어진 절은 나눈다', () {
      const refs = [
        VerseRef('왕상', 1, 1),
        VerseRef('왕상', 1, 2),
        VerseRef('왕상', 1, 5),
      ];
      expect(copy(refs, [ko]),
          '[왕상 1:1-2]\n1. korean1\n2. korean2\n\n[왕상 1:5]\n5. korean5');
      expect(copy(refs.sublist(2), [esv]), '[1Ki 1:5]\n5. esv5');
      expect(copy(refs.sublist(2), [ja, ko]),
          '[列王紀上 1:5]\n5. japanese5\n5. korean5');
    });

    test('읽는 순서로 정렬하고 범위 밖은 뺀다', () {
      final readings = ReadingPlan.parsePassage('열왕기상 1:1-10',
              date: '2027-01-01', lastVerse: (_, __) => 1)!
          .readings;
      final refs = VerseCopy.inReadingOrder(
          readings, {'왕상-1-10', '왕상-1-2', '왕상-1-11', '창-1-2'});
      expect(refs.map((r) => r.verse), [2, 10]);
    });
  });

  testWidgets('기준 역본과 같은 역본은 비교 역본에서 고를 수 없다', (tester) async {
    TranslationSetting? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => TranslationDialog(
              currentTranslation: const TranslationSetting(ko),
              onTranslationChanged: (t) => result = t,
            ),
          ),
          child: const Text('열기'),
        ),
      ),
    ));

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    // 왼쪽(first)이 기준 역본, 오른쪽(last)이 비교 역본
    await tap(find.text('열기'));
    await tap(find.text('개역개정').last);
    await tap(find.text('확인'));
    expect(result, const TranslationSetting(ko));

    await tap(find.text('열기'));
    await tap(find.text('口語訳').last);
    await tap(find.text('확인'));
    expect(result, const TranslationSetting(ko, ja));

    await tap(find.text('열기'));
    await tap(find.text('口語訳').last);
    await tap(find.text('口語訳').first);
    await tap(find.text('확인'));
    expect(result, const TranslationSetting(ja, ko));
  });
}
