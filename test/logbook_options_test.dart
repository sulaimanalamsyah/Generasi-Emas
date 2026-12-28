import 'package:flutter_test/flutter_test.dart';
import 'package:generasi_emas/core/logbook_options.dart';
import 'package:generasi_emas/core/pdf_helper.dart';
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

  group('PdfHelper offline download classification', () {
    test('detects flipbookpdf.net and blocks direct downloads on non-downloadable sources', () {
      expect(PdfHelper.isInteractiveFlipbookUrl('https://flipbookpdf.net/web/site/abc123.html'), isTrue);
      expect(PdfHelper.getDirectDownloadUrl('https://flipbookpdf.net/web/site/abc123.html'), isNull);
      expect(PdfHelper.getDirectDownloadUrl('https://youtu.be/dQw4w9WgXcQ'), isNull);
      expect(PdfHelper.getDirectDownloadUrl('https://doi.org/10.1016/j.jpeds.2024.01.001'), isNull);
      expect(PdfHelper.getDirectDownloadUrl('10.1016/j.jpeds.2024.01.001'), isNull);
      expect(PdfHelper.onlineOnlySourceLabel('https://flipbookpdf.net/web/site/abc.html'), 'Flipbook');
      expect(PdfHelper.onlineOnlySourceLabel('https://youtu.be/dQw4w9WgXcQ'), 'YouTube');
      expect(PdfHelper.onlineOnlySourceLabel('https://doi.org/10.1016/foo'), 'DOI');
    });

    test('resolves Google Drive, direct PDF/MP4, and optional backup downloadUrl cleanly', () {
      expect(
        PdfHelper.getDirectDownloadUrl('https://drive.google.com/file/d/1AbCdEfGhIjKlMn/view'),
        'https://drive.google.com/uc?export=download&confirm=t&id=1AbCdEfGhIjKlMn',
      );
      expect(
        PdfHelper.getDirectDownloadUrl('https://example.org/files/guide.pdf?v=2'),
        'https://example.org/files/guide.pdf?v=2',
      );
      expect(
        PdfHelper.resolveEffectiveDownloadUrl(
          primaryUrl: 'https://youtu.be/dQw4w9WgXcQ',
          downloadUrl: 'https://drive.google.com/file/d/9XyZ123/view',
        ),
        'https://drive.google.com/uc?export=download&confirm=t&id=9XyZ123',
      );
      expect(
        PdfHelper.resolveEffectiveDownloadUrl(
          primaryUrl: 'https://flipbookpdf.net/web/site/abc123.html',
          downloadUrl: null,
        ),
        isNull,
      );
    });
  });
}
