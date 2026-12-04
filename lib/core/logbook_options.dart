import '../services/api_client.dart';
import 'storage.dart';

/// Default dynamic activity checklist options for Mother's Logbook (Logbook Ibu).
const List<String> kDefaultMotherLogbookOptions = [
  'Menyusui bayi',
  'Melakukan KMC',
  'Mengajak bayi berbicara/bercerita',
  'Mengganti popok',
  'Mengganti baju',
  'Menimbang bayi',
];

/// Default dynamic accompaniment checklist options for Nurse's entry on Mother's Logbook.
const List<String> kDefaultNurseLogbookOptions = [
  'Orientasi ruang',
  'Mendampingi ibu menyusui bayi',
  'Mendampingi ibu mengganti popok',
  'Mendampingi ibu melakukan KMC',
  'Memberikan edukasi perawatan bayi',
];

class LogbookOptionsConfig {
  final List<String> motherOptions;
  final List<String> nurseOptions;

  const LogbookOptionsConfig({
    required this.motherOptions,
    required this.nurseOptions,
  });
}

/// Safely converts a JSON list into a list of non-empty trimmed strings.
List<String> parseStringList(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .map((e) => e?.toString().trim() ?? '')
      .where((s) => s.isNotEmpty)
      .toList();
}

/// True when the Mother has filled her logbook portion on this entry.
/// Rows created solely by a Nurse (`motherFilled: false`) do not count as Mother-filled.
bool isLogbookMotherFilled(Map<String, dynamic>? entry) {
  if (entry == null) return false;
  return entry['motherFilled'] != false;
}

/// True when a Nurse has recorded accompaniment activities or a clinical note on this entry.
bool hasNurseAccompaniment(Map<String, dynamic>? entry) {
  if (entry == null) return false;
  final acts = parseStringList(entry['nurseActivities']);
  final note = (entry['nurseNote'] ?? '').toString().trim();
  return acts.isNotEmpty || note.isNotEmpty;
}

/// Merges dynamic configured options with any previously saved values so historical selections stay visible.
List<String> mergeOptionsWithSaved(List<String> configured, List<String> saved) {
  final merged = <String>[...configured];
  for (final s in saved) {
    if (!merged.contains(s)) merged.add(s);
  }
  return merged;
}

const _kLogbookOptionsCacheKey = 'logbook_options_v1';

/// Fetches Mother & Nurse logbook checklist options from API with cache + clinical fallback.
Future<LogbookOptionsConfig> fetchLogbookOptionsWithFallback() async {
  try {
    final remote = await ApiClient().getLogbookOptions();
    final mother = remote['motherOptions'] ?? const <String>[];
    final nurse = remote['nurseOptions'] ?? const <String>[];
    if (mother.isNotEmpty || nurse.isNotEmpty) {
      final m = mother.isNotEmpty ? mother : kDefaultMotherLogbookOptions;
      final n = nurse.isNotEmpty ? nurse : kDefaultNurseLogbookOptions;
      await Prefs.setCachedJson(_kLogbookOptionsCacheKey, {
        'motherOptions': m,
        'nurseOptions': n,
      });
      return LogbookOptionsConfig(motherOptions: m, nurseOptions: n);
    }
  } catch (_) {}

  final cached = await Prefs.getCachedJson(_kLogbookOptionsCacheKey);
  if (cached is Map) {
    final m = parseStringList(cached['motherOptions']);
    final n = parseStringList(cached['nurseOptions']);
    if (m.isNotEmpty || n.isNotEmpty) {
      return LogbookOptionsConfig(
        motherOptions: m.isNotEmpty ? m : kDefaultMotherLogbookOptions,
        nurseOptions: n.isNotEmpty ? n : kDefaultNurseLogbookOptions,
      );
    }
  }

  return const LogbookOptionsConfig(
    motherOptions: kDefaultMotherLogbookOptions,
    nurseOptions: kDefaultNurseLogbookOptions,
  );
}
