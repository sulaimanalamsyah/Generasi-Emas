import 'package:flutter_test/flutter_test.dart';
import 'package:generasi_emas/core/logbook_options.dart';
import 'package:generasi_emas/core/youtube_helper.dart';

void main() {
  group('Logbook options & entry state helpers', () {
    test('default Mother and Nurse options are non-empty and match core actions', () {
      expect(kDefaultMotherLogbookOptions, containsAll([
        'Menyusui bayi',
        'Melakukan KMC',
        'Mengajak bayi berbicara/bercerita',
        'Mengganti popok',
        'Mengganti baju',
        'Menimbang bayi',
      ]));
      expect(kDefaultNurseLogbookOptions, containsAll([
        'Orientasi ruang',
        'Mendampingi ibu menyusui bayi',
        'Mendampingi ibu mengganti popok',
      ]));
    });

    test('isLogbookMotherFilled treats null as false and explicit false as unfilled', () {
      expect(isLogbookMotherFilled(null), isFalse);
      expect(isLogbookMotherFilled({'motherFilled': false}), isFalse);
      expect(isLogbookMotherFilled({'motherFilled': true}), isTrue);
      // Legacy entries without motherFilled key remain treated as Mother-filled
      expect(isLogbookMotherFilled({'durationMinutes': 30}), isTrue);
    });

    test('hasNurseAccompaniment checks nurseActivities or nurseNote', () {
      expect(hasNurseAccompaniment(null), isFalse);
      expect(hasNurseAccompaniment({'nurseActivities': [], 'nurseNote': ''}), isFalse);
      expect(hasNurseAccompaniment({'nurseActivities': ['Orientasi ruang']}), isTrue);
      expect(hasNurseAccompaniment({'nurseActivities': [], 'nurseNote': 'Ibu kooperatif'}), isTrue);
    });

    test('parseStringList trims whitespace and drops empty values', () {
      expect(
        parseStringList(['  Menyusui bayi ', '', '  ', 'Melakukan KMC']),
        ['Menyusui bayi', 'Melakukan KMC'],
      );
      expect(parseStringList(null), isEmpty);
    });

    test('mergeOptionsWithSaved preserves historical selections removed from dynamic list', () {
      final merged = mergeOptionsWithSaved(
        ['Menyusui bayi', 'Melakukan KMC'],
        ['Melakukan KMC', 'Tindakan Lama'],
      );
      expect(merged, ['Menyusui bayi', 'Melakukan KMC', 'Tindakan Lama']);
    });
  });

  group('YouTubeHelper.getPlayableUrl', () {
    test('normalizes YouTube, Google Drive, and external links cleanly', () {
      expect(
        YouTubeHelper.getPlayableUrl('https://youtu.be/dQw4w9WgXcQ'),
        contains('youtube-nocookie.com/embed/dQw4w9WgXcQ'),
      );
      expect(
        YouTubeHelper.getPlayableUrl('https://drive.google.com/file/d/1AbCdEfGhIjKlMn/view?usp=sharing'),
        'https://drive.google.com/file/d/1AbCdEfGhIjKlMn/preview',
      );
      expect(
        YouTubeHelper.getPlayableUrl('https://drive.google.com/open?id=1AbCdEfGhIjKlMn'),
        'https://drive.google.com/file/d/1AbCdEfGhIjKlMn/preview',
      );
      expect(
        YouTubeHelper.getPlayableUrl('https://drive.google.com/file/d/1AbCdEfGhIjKlMn/'),
        'https://drive.google.com/file/d/1AbCdEfGhIjKlMn/preview',
      );
      expect(
        YouTubeHelper.getPlayableUrl('https://vimeo.com/123456789'),
        'https://vimeo.com/123456789',
      );
    });
  });
}
