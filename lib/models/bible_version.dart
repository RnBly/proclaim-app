/// bible_version.dart
///
/// 성경 역본과 번역 선택(기준 역본 + 비교 역본)
///
/// 역본을 추가할 때는 BibleVersion에 항목을 넣고, 표기 함수의 switch와
/// BibleService의 본문 파일 목록을 채우면 된다.

import 'dart:ui' show Locale;

import 'bible_book.dart';
import 'bible_reading.dart';

enum BibleVersion {
  korean('korean', '개역개정', '한국어'),
  esv('esv', 'ESV', '영어'),
  japanese('japanese', '口語訳', '일본어');

  const BibleVersion(this.code, this.label, this.language);

  /// 설정에 저장하는 이름 (바꾸면 저장된 설정을 못 읽는다)
  final String code;
  final String label;
  final String language;

  static BibleVersion? fromCode(String code) {
    for (final v in values) {
      if (v.code == code) return v;
    }
    return null;
  }

  /// 한자를 일본 글꼴 모양으로 그리기 위한 언어 표시
  Locale? get locale => this == japanese ? const Locale('ja') : null;

  /// 본문 파일에서 쓰는 책 키 (개역개정은 한글 약자, 나머지는 영어 약자)
  String bookKey(String bookShort) =>
      this == korean ? bookShort : _englishShort[bookShort] ?? bookShort;

  /// 본문 제목 (예: "열왕기상 1장 1-10절", "1 Kings Chapter 1:1-10")
  String heading(BibleReading reading, int chapter) {
    final verses = _verseText(reading.verseRange);
    final psalm = reading.book == '시';
    switch (this) {
      case korean:
        return '${reading.fullName} $chapter${psalm ? '편' : '장'}'
            '${verses.isEmpty ? '' : ' $verses절'}';
      case esv:
        return '${reading.fullNameEng} Chapter $chapter'
            '${verses.isEmpty ? '' : ':$verses'}';
      case japanese:
        return '${japaneseName(reading.book)} $chapter${psalm ? '篇' : '章'}'
            '${verses.isEmpty ? '' : ' $verses節'}';
    }
  }

  /// 구절을 복사할 때 머리글에 쓰는 책 이름
  String copyName(String bookShort) =>
      this == japanese ? japaneseName(bookShort) : bookKey(bookShort);

  /// 두 절이 한 절로 묶인 본문에서 뒤쪽 절에 넣는 안내
  String includedIn(int verse) {
    switch (this) {
      case korean:
        return '($verse절에 포함)';
      case esv:
        return '(Included in verse $verse)';
      case japanese:
        return '（$verse節に含まれる）';
    }
  }

  static String _verseText(String? verseRange) {
    final range = verseRange?.replaceAll(' ', '') ?? '';
    final ends = range.split('-');
    return ends.length == 2 && ends[0] == ends[1] ? ends[0] : range;
  }

  static final Map<String, String> _englishShort = {
    for (final b in BibleBook.getAllBooks()) b.koreanShort: b.englishShort,
  };

  /// 口語訳의 책 이름
  static String japaneseName(String bookShort) =>
      _japaneseNames[bookShort] ?? bookShort;

  static const Map<String, String> _japaneseNames = {
    '창': '創世記', '출': '出エジプト記', '레': 'レビ記', '민': '民数記',
    '신': '申命記', '수': 'ヨシュア記', '삿': '士師記', '룻': 'ルツ記',
    '삼상': 'サムエル記上', '삼하': 'サムエル記下', '왕상': '列王紀上',
    '왕하': '列王紀下', '대상': '歴代志上', '대하': '歴代志下',
    '스': 'エズラ記', '느': 'ネヘミヤ記', '에': 'エステル記', '욥': 'ヨブ記',
    '시': '詩篇', '잠': '箴言', '전': '伝道の書', '아': '雅歌',
    '사': 'イザヤ書', '렘': 'エレミヤ書', '애': '哀歌', '겔': 'エゼキエル書',
    '단': 'ダニエル書', '호': 'ホセア書', '욜': 'ヨエル書', '암': 'アモス書',
    '옵': 'オバデヤ書', '욘': 'ヨナ書', '미': 'ミカ書', '나': 'ナホム書',
    '합': 'ハバクク書', '습': 'ゼパニヤ書', '학': 'ハガイ書',
    '슥': 'ゼカリヤ書', '말': 'マラキ書',
    '마': 'マタイによる福音書', '막': 'マルコによる福音書',
    '눅': 'ルカによる福音書', '요': 'ヨハネによる福音書', '행': '使徒行伝',
    '롬': 'ローマ人への手紙', '고전': 'コリント人への第一の手紙',
    '고후': 'コリント人への第二の手紙', '갈': 'ガラテヤ人への手紙',
    '엡': 'エペソ人への手紙', '빌': 'ピリピ人への手紙',
    '골': 'コロサイ人への手紙', '살전': 'テサロニケ人への第一の手紙',
    '살후': 'テサロニケ人への第二の手紙', '딤전': 'テモテへの第一の手紙',
    '딤후': 'テモテへの第二の手紙', '딛': 'テトスへの手紙',
    '몬': 'ピレモンへの手紙', '히': 'ヘブル人への手紙', '약': 'ヤコブの手紙',
    '벧전': 'ペテロの第一の手紙', '벧후': 'ペテロの第二の手紙',
    '요일': 'ヨハネの第一の手紙', '요이': 'ヨハネの第二の手紙',
    '요삼': 'ヨハネの第三の手紙', '유': 'ユダの手紙', '계': 'ヨハネの黙示録',
  };
}

/// 번역 선택: 기준 역본과, 함께 볼 비교 역본(없을 수 있음).
/// 두 역본은 항상 서로 다르다.
class TranslationSetting {
  final BibleVersion base;
  final BibleVersion? compare;

  const TranslationSetting(this.base, [BibleVersion? compare])
      : compare = compare == base ? null : compare;

  static const TranslationSetting defaults =
      TranslationSetting(BibleVersion.korean);

  List<BibleVersion> get versions => [base, if (compare != null) compare!];

  String get label => versions.map((v) => v.label).join(' + ');

  /// 기준 역본을 바꾼다. 비교 역본을 기준으로 고르면 둘의 자리를 바꾼다.
  TranslationSetting withBase(BibleVersion version) =>
      TranslationSetting(version, version == compare ? base : compare);

  TranslationSetting withCompare(BibleVersion? version) =>
      TranslationSetting(base, version);

  String encode() => versions.map((v) => v.code).join('+');

  /// 저장된 설정 읽기. 예전 설정의 'compare'는 개역개정 + ESV였다.
  static TranslationSetting decode(String? text) {
    if (text == 'compare') {
      return const TranslationSetting(BibleVersion.korean, BibleVersion.esv);
    }
    final versions = (text ?? '')
        .split('+')
        .map(BibleVersion.fromCode)
        .whereType<BibleVersion>()
        .toList();
    if (versions.isEmpty) return defaults;
    return TranslationSetting(
        versions.first, versions.length > 1 ? versions[1] : null);
  }

  @override
  bool operator ==(Object other) =>
      other is TranslationSetting &&
      other.base == base &&
      other.compare == compare;

  @override
  int get hashCode => Object.hash(base, compare);
}
