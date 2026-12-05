import 'package:flutter_test/flutter_test.dart';
import 'package:generasi_emas/core/form_slot_utils.dart';

void main() {
  group('form_slot_utils', () {
    test('extractNurseQuizSlots returns ONLY Admin-configured quizzes in natural order', () {
      final emptyResult = extractNurseQuizSlots({}, {});
      expect(emptyResult, isEmpty);

      final links = {
        'GFORM_NURSE_QUIZ_10_LINK': 'https://forms.gle/10',
        'GFORM_NURSE_QUIZ_2_LINK': 'https://forms.gle/2',
        'GFORM_NURSE_QUIZ_1_LINK': 'https://forms.gle/1',
        'GFORM_NURSE_QUIZ_EMPTY_LINK': '   ',
        'GFORM_QUIZ_1_LINK': 'https://forms.gle/patient1',
      };
      final labels = {
        'GFORM_NURSE_QUIZ_1_LINK': 'Kuis Kemitraan Adaptif',
        'GFORM_NURSE_QUIZ_2_LINK': 'Kuis Dukungan Psikososial',
        'GFORM_NURSE_QUIZ_10_LINK': 'Kuis Tambahan 10',
      };

      final slots = extractNurseQuizSlots(links, labels);
      expect(slots.map((s) => s.prefix).toList(), [
        'GFORM_NURSE_QUIZ_1',
        'GFORM_NURSE_QUIZ_2',
        'GFORM_NURSE_QUIZ_10',
      ]);
      expect(slots.map((s) => s.title).toList(), [
        'Kuis Kemitraan Adaptif',
        'Kuis Dukungan Psikososial',
        'Kuis Tambahan 10',
      ]);
    });

    test('extractPretestSlots supports multiple dynamic Pre-Tests with legacy fallback', () {
      final modern = extractPretestSlots(
        {
          'GFORM_PRETEST_2_LINK': 'https://forms.gle/p2',
          'GFORM_PRETEST_LINK': 'https://forms.gle/p1',
          'GFORM_CO_PARTNER_LINK': 'https://forms.gle/legacy',
        },
        {
          'GFORM_PRETEST_LINK': 'Pre-Test Utama',
          'GFORM_PRETEST_2_LINK': 'Pre-Test Lanjutan',
        },
      );
      expect(modern.map((e) => e.prefix).toList(), ['GFORM_PRETEST', 'GFORM_PRETEST_2']);
      expect(modern.map((e) => e.title).toList(), ['Pre-Test Utama', 'Pre-Test Lanjutan']);

      final legacy = extractPretestSlots(
        {'GFORM_CO_PARTNER_LINK': 'https://forms.gle/legacy'},
        {},
      );
      expect(legacy.single.prefix, 'GFORM_CO_PARTNER');
    });

    test('extractPatientQuizSlots sorts 1, 2, ..., 10, 12 naturally', () {
      final slots = extractPatientQuizSlots(
        {
          'GFORM_QUIZ_12_LINK': 'https://forms.gle/q12',
          'GFORM_QUIZ_2_LINK': 'https://forms.gle/q2',
          'GFORM_QUIZ_1_LINK': 'https://forms.gle/q1',
          'GFORM_NURSE_QUIZ_1_LINK': 'https://forms.gle/n1',
        },
        {},
      );
      expect(slots.map((e) => e.prefix).toList(), [
        'GFORM_QUIZ_1',
        'GFORM_QUIZ_2',
        'GFORM_QUIZ_12',
      ]);
    });

    test('extractPosttestSlots separates unlimited paired rounds and standalone forms', () {
      final bundle = extractPosttestSlots(
        {
          'GFORM_POSTTEST_CO_6_LINK': 'https://forms.gle/co6',
          'GFORM_POSTTEST_PSS_6_LINK': 'https://forms.gle/pss6',
          'GFORM_POSTTEST_LINK': 'https://forms.gle/single0',
          'GFORM_POSTTEST_MANDIRI_1_LINK': 'https://forms.gle/single1',
        },
        {
          'GFORM_POSTTEST_MANDIRI_1_LINK': 'Post-Test Kepuasan Ibu',
        },
      );
      expect(bundle.pairedCo.keys, [6]);
      expect(bundle.pairedPss.keys, [6]);
      expect(bundle.standalone.map((e) => e.prefix).toList(), [
        'GFORM_POSTTEST',
        'GFORM_POSTTEST_MANDIRI_1',
      ]);
      expect(bundle.standalone.last.title, 'Post-Test Kepuasan Ibu');
    });
  });
}
