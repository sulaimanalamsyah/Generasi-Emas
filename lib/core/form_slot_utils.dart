import '../services/api_client.dart';
import 'storage.dart';

class FormSlotItem {
  final String key;
  final String prefix;
  final String type;
  final String title;
  final String url;

  const FormSlotItem({
    required this.key,
    required this.prefix,
    required this.type,
    required this.title,
    required this.url,
  });
}

class PosttestSlotsBundle {
  final Map<int, FormSlotItem> pairedCo;
  final Map<int, FormSlotItem> pairedPss;
  final List<FormSlotItem> standalone;

  const PosttestSlotsBundle({
    required this.pairedCo,
    required this.pairedPss,
    required this.standalone,
  });
}

class FormConfigSnapshot {
  final Map<String, String> links;
  final Map<String, String> labels;

  const FormConfigSnapshot({
    required this.links,
    required this.labels,
  });
}

/// Numeric-aware natural key comparator (ignores trailing `_LINK` so base slots
/// like `GFORM_PRETEST` always sort before `GFORM_PRETEST_2`, and `_2` before `_10`).
int compareNaturalKey(String a, String b) {
  final pa = a.endsWith('_LINK') ? a.substring(0, a.length - 5) : a;
  final pb = b.endsWith('_LINK') ? b.substring(0, b.length - 5) : b;
  final tokenRe = RegExp(r'\d+|\D+');
  final ta = tokenRe.allMatches(pa).map((m) => m.group(0)!).toList();
  final tb = tokenRe.allMatches(pb).map((m) => m.group(0)!).toList();
  final len = ta.length < tb.length ? ta.length : tb.length;
  for (int i = 0; i < len; i++) {
    final na = int.tryParse(ta[i]);
    final nb = int.tryParse(tb[i]);
    if (na != null && nb != null) {
      final cmp = na.compareTo(nb);
      if (cmp != 0) return cmp;
    } else {
      final cmp = ta[i].toLowerCase().compareTo(tb[i].toLowerCase());
      if (cmp != 0) return cmp;
    }
  }
  return ta.length.compareTo(tb.length);
}

String _prettySuffix(String raw) => raw.trim().replaceAll(RegExp(r'_+'), ' ');

String _resolveLabel(Map<String, String> labels, String key, String fallback) {
  final lbl = (labels[key] ?? '').trim();
  return lbl.isNotEmpty ? lbl : fallback;
}

/// Returns ONLY Admin-configured Nurse Quizzes (`GFORM_NURSE_QUIZ_*_LINK`) with non-empty URL.
List<FormSlotItem> extractNurseQuizSlots(
  Map<String, String> links,
  Map<String, String> labels,
) {
  final keys = links.keys
      .where((k) =>
          k.startsWith('GFORM_NURSE_QUIZ_') &&
          k.endsWith('_LINK') &&
          (links[k] ?? '').trim().isNotEmpty)
      .toList()
    ..sort(compareNaturalKey);

  return keys.map((k) {
    final prefix = k.substring(0, k.length - '_LINK'.length);
    final suffix = prefix.substring('GFORM_NURSE_QUIZ_'.length);
    final type = prefix.substring('GFORM_'.length);
    final fallbackTitle = 'Kuis Perawat ${_prettySuffix(suffix)}';
    return FormSlotItem(
      key: k,
      prefix: prefix,
      type: type,
      title: _resolveLabel(labels, k, fallbackTitle),
      url: links[k]!.trim(),
    );
  }).toList();
}

/// Returns all configured Pre-Test slots (`GFORM_PRETEST_LINK` and `GFORM_PRETEST_*_LINK`),
/// falling back to legacy `GFORM_CO_PARTNER_LINK` / `GFORM_PSS_NICU_LINK` only if none exist.
List<FormSlotItem> extractPretestSlots(
  Map<String, String> links,
  Map<String, String> labels,
) {
  final modernKeys = links.keys
      .where((k) =>
          (k == 'GFORM_PRETEST_LINK' || k.startsWith('GFORM_PRETEST_')) &&
          k.endsWith('_LINK') &&
          (links[k] ?? '').trim().isNotEmpty)
      .toList()
    ..sort(compareNaturalKey);

  if (modernKeys.isNotEmpty) {
    return modernKeys.map((k) {
      final prefix = k.substring(0, k.length - '_LINK'.length);
      final type = prefix.substring('GFORM_'.length);
      final suffix = prefix == 'GFORM_PRETEST'
          ? ''
          : prefix.substring('GFORM_PRETEST_'.length);
      final fallbackTitle =
          suffix.isEmpty ? 'Kuesioner Pre-Test' : 'Pre-Test ${_prettySuffix(suffix)}';
      return FormSlotItem(
        key: k,
        prefix: prefix,
        type: type,
        title: _resolveLabel(labels, k, fallbackTitle),
        url: links[k]!.trim(),
      );
    }).toList();
  }

  final legacy = <FormSlotItem>[];
  final coUrl = (links['GFORM_CO_PARTNER_LINK'] ?? '').trim();
  if (coUrl.isNotEmpty) {
    legacy.add(FormSlotItem(
      key: 'GFORM_CO_PARTNER_LINK',
      prefix: 'GFORM_CO_PARTNER',
      type: 'CO_PARTNER',
      title: _resolveLabel(labels, 'GFORM_CO_PARTNER_LINK', 'Pre-Test CO Partner'),
      url: coUrl,
    ));
  }
  final pssUrl = (links['GFORM_PSS_NICU_LINK'] ?? '').trim();
  if (pssUrl.isNotEmpty) {
    legacy.add(FormSlotItem(
      key: 'GFORM_PSS_NICU_LINK',
      prefix: 'GFORM_PSS_NICU',
      type: 'PSS_NICU',
      title: _resolveLabel(labels, 'GFORM_PSS_NICU_LINK', 'Pre-Test PSS:NICU'),
      url: pssUrl,
    ));
  }
  return legacy;
}

/// Returns all configured Patient Quizzes (`GFORM_QUIZ_LINK` & `GFORM_QUIZ_*_LINK`)
/// sorted naturally (e.g. Kuis 2 before Kuis 10).
List<FormSlotItem> extractPatientQuizSlots(
  Map<String, String> links,
  Map<String, String> labels,
) {
  final keys = links.keys
      .where((k) =>
          (k == 'GFORM_QUIZ_LINK' || k.startsWith('GFORM_QUIZ_')) &&
          k.endsWith('_LINK') &&
          (links[k] ?? '').trim().isNotEmpty)
      .toList()
    ..sort(compareNaturalKey);

  final items = <FormSlotItem>[];
  for (int i = 0; i < keys.length; i++) {
    final k = keys[i];
    final prefix = k.substring(0, k.length - '_LINK'.length);
    final type = prefix.substring('GFORM_'.length);
    final suffix = prefix == 'GFORM_QUIZ' ? '' : prefix.substring('GFORM_QUIZ_'.length);
    final fallbackTitle = suffix.isEmpty
        ? 'Kuis Edukasi ${i + 1}'
        : 'Kuis Edukasi ${_prettySuffix(suffix)}';
    items.add(FormSlotItem(
      key: k,
      prefix: prefix,
      type: type,
      title: _resolveLabel(labels, k, fallbackTitle),
      url: links[k]!.trim(),
    ));
  }
  return items;
}

/// Extracts unlimited paired Post-Test rounds (`CO_N` / `PSS_N`) plus standalone Post-Test forms.
PosttestSlotsBundle extractPosttestSlots(
  Map<String, String> links,
  Map<String, String> labels,
) {
  final pairedCo = <int, FormSlotItem>{};
  final pairedPss = <int, FormSlotItem>{};
  final standalone = <FormSlotItem>[];

  final postKeys = links.keys
      .where((k) =>
          (k == 'GFORM_POSTTEST_LINK' || k.startsWith('GFORM_POSTTEST_')) &&
          k.endsWith('_LINK') &&
          (links[k] ?? '').trim().isNotEmpty)
      .toList()
    ..sort(compareNaturalKey);

  final pairedRe = RegExp(r'^GFORM_POSTTEST_(CO|PSS)_(\d+)_LINK$');
  for (final k in postKeys) {
    final url = links[k]!.trim();
    final prefix = k.substring(0, k.length - '_LINK'.length);
    final m = pairedRe.firstMatch(k);
    if (m != null) {
      final kind = m.group(1)!;
      final n = int.parse(m.group(2)!);
      final type = kind == 'CO' ? 'POST_CO_$n' : 'POST_PSS_$n';
      final fallbackTitle = kind == 'CO' ? 'CO Partner' : 'PSS:NICU';
      final item = FormSlotItem(
        key: k,
        prefix: prefix,
        type: type,
        title: _resolveLabel(labels, k, fallbackTitle),
        url: url,
      );
      if (kind == 'CO') {
        pairedCo[n] = item;
      } else {
        pairedPss[n] = item;
      }
    } else {
      final type = prefix.substring('GFORM_'.length);
      final suffix = prefix == 'GFORM_POSTTEST'
          ? ''
          : prefix.substring('GFORM_POSTTEST_'.length);
      final fallbackTitle =
          suffix.isEmpty ? 'Post-Test Evaluasi' : 'Post-Test ${_prettySuffix(suffix)}';
      standalone.add(FormSlotItem(
        key: k,
        prefix: prefix,
        type: type,
        title: _resolveLabel(labels, k, fallbackTitle),
        url: url,
      ));
    }
  }

  return PosttestSlotsBundle(
    pairedCo: pairedCo,
    pairedPss: pairedPss,
    standalone: standalone,
  );
}

/// Fetches latest form links & labels from `/config/forms-meta`.
/// Overwrites local cache whenever the server responds with `links`, so removed slots vanish immediately,
/// while preserving local cache if offline.
Future<FormConfigSnapshot> fetchFormConfigWithCache(ApiClient api) async {
  var links = await Prefs.getFormLinks();
  var labels = await Prefs.getFormLabels();

  try {
    final meta = await api.getFormConfigMeta();
    if (meta.containsKey('links')) {
      final rawLinks = meta['links'];
      final typedLinks = (rawLinks is Map)
          ? rawLinks.map((k, v) => MapEntry(k.toString(), v.toString()))
          : <String, String>{};
      await Prefs.setFormLinks(typedLinks);
      links = typedLinks;

      final rawLabels = meta['labels'];
      final typedLabels = (rawLabels is Map)
          ? rawLabels.map((k, v) => MapEntry(k.toString(), v.toString()))
          : <String, String>{};
      await Prefs.setFormLabels(typedLabels);
      labels = typedLabels;
    }
  } catch (_) {}

  return FormConfigSnapshot(links: links, labels: labels);
}
