/// verse_copy.dart
///
/// 선택한 구절을 복사용 글로 만드는 순수 함수

import '../models/bible_reading.dart';
import '../models/bible_version.dart';

/// 절 하나의 위치. 역본과 상관없이 책은 한글 약자로 적는다.
class VerseRef {
  final String book;
  final int chapter;
  final int verse;

  const VerseRef(this.book, this.chapter, this.verse);

  /// 화면에서 쓰는 선택 키 "왕상-1-3" 읽기
  static VerseRef? parse(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final chapter = int.tryParse(parts[1]);
    final verse = int.tryParse(parts[2]);
    if (chapter == null || verse == null) return null;
    return VerseRef(parts[0], chapter, verse);
  }
}

class VerseCopy {
  VerseCopy._();

  /// 선택한 구절을 오늘 읽는 순서대로 정렬한다
  static List<VerseRef> inReadingOrder(
      List<BibleReading> readings, Set<String> selected) {
    final refs =
        selected.map(VerseRef.parse).whereType<VerseRef>().toList();
    final result = <VerseRef>[];
    for (final reading in readings) {
      final ends = reading.verseRange?.split('-') ?? const [];
      final from = ends.length == 2 ? int.tryParse(ends[0].trim()) : null;
      final to = ends.length == 2 ? int.tryParse(ends[1].trim()) : null;
      result.addAll(refs
          .where((r) =>
              r.book == reading.book &&
              r.chapter >= reading.startChapter &&
              r.chapter <= reading.endChapter &&
              (from == null || to == null || (r.verse >= from && r.verse <= to)))
          .toList()
        ..sort((a, b) => a.chapter != b.chapter
            ? a.chapter.compareTo(b.chapter)
            : a.verse.compareTo(b.verse)));
    }
    return result;
  }

  /// "[왕상 1:1-2]" 머리글 아래에 절을 이어 적는다.
  /// 역본이 둘이면 절마다 차례로 적고, 머리글은 첫 역본을 따른다.
  static String format(
    List<VerseRef> refs,
    List<BibleVersion> versions,
    String Function(BibleVersion version, VerseRef ref) textOf,
  ) {
    final groups = <List<VerseRef>>[];
    for (final ref in refs) {
      if (versions.every((v) => textOf(v, ref).isEmpty)) continue;
      final last = groups.isEmpty ? null : groups.last.last;
      if (last != null &&
          last.book == ref.book &&
          last.chapter == ref.chapter &&
          last.verse + 1 == ref.verse) {
        groups.last.add(ref);
      } else {
        groups.add([ref]);
      }
    }

    return groups.map((group) {
      final first = group.first;
      final range = group.length == 1
          ? '${first.verse}'
          : '${first.verse}-${group.last.verse}';
      return [
        '[${versions.first.copyName(first.book)} ${first.chapter}:$range]',
        for (final ref in group)
          for (final version in versions)
            if (textOf(version, ref).isNotEmpty)
              '${ref.verse}. ${textOf(version, ref)}',
      ].join('\n');
    }).join('\n\n');
  }
}
