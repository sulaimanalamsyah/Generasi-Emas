import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../core/date_formatter.dart';
import '../core/form_slot_utils.dart';
import '../core/storage.dart';
import '../routes.dart';
import '../widgets/common.dart';
import '../widgets/in_app_viewer_page.dart';
import '../widgets/loading_overlay.dart';

class PretestPage extends StatefulWidget {
  const PretestPage({super.key});

  @override
  State<PretestPage> createState() => _PretestPageState();
}

class _PretestPageState extends State<PretestPage> {
  final _api = ApiClient();

  bool loading = true;
  bool isFather = false;
  List<FormSlotItem> _pretestSlots = [];
  Map<String, Map<String, dynamic>> _scoresByType = {};
  Map<String, dynamic>? _legacyCoItem;
  Map<String, dynamic>? _legacyPssItem;
  bool pretestAck = false;

  @override
  void initState() {
    super.initState();
    _loadLinksAndData();
  }

  static const _kScoresCacheKey = 'patient_form_scores_v1';

  // Load Form Links dynamically (always refresh online, fallback to cache offline)
  Future<void> _loadLinksAndData() async {
    final snapshot = await fetchFormConfigWithCache(_api);
    final slots = extractPretestSlots(snapshot.links, snapshot.labels);

    if (mounted) {
      setState(() {
        _pretestSlots = slots;
      });
    }
    await _bootstrap();
  }

  Future<void> _syncAndRefresh({String? prefix}) async {
    try {
      await _api.syncMyFormScore(
        prefix: prefix ?? (_pretestSlots.isNotEmpty ? _pretestSlots.first.prefix : 'GFORM_PRETEST'),
      );
    } catch (_) {}
    await _loadLinksAndData();
  }

  void _applyScoreItems(List items, {required bool isFatherRole, required bool ack}) {
    final byType = <String, Map<String, dynamic>>{};
    for (final it in items) {
      if (it is Map) {
        final m = Map<String, dynamic>.from(it);
        final typeStr = (m['type'] ?? '').toString().trim().toUpperCase();
        final kindStr = (m['kind'] ?? '').toString().trim().toUpperCase();
        if (typeStr.isNotEmpty) byType[typeStr] = m;
        if (kindStr.isNotEmpty && !byType.containsKey(kindStr)) byType[kindStr] = m;
      }
    }

    num? numScore(Map<String, dynamic>? m) =>
        m == null ? null : num.tryParse('${m['score'] ?? ''}');

    final pre = byType['PRETEST'];
    final co = byType['CO_PARTNER'] ?? byType['PRE_CO'];
    final pss = byType['PSS_NICU'] ?? byType['PRE_PSS'];

    // Avoid surfacing a false `0` PRETEST row when legacy CO_PARTNER / PSS_NICU holds a non-zero score
    final preScore = numScore(pre);
    if (pre == null || (preScore == 0 && ((numScore(co) ?? 0) > 0 || (numScore(pss) ?? 0) > 0))) {
      final resolved = ((numScore(co) ?? 0) > 0 ? co : null) ??
          ((numScore(pss) ?? 0) > 0 ? pss : null) ??
          pre ??
          co ??
          pss;
      if (resolved != null) byType['PRETEST'] = resolved;
    }

    if (mounted) {
      setState(() {
        isFather = isFatherRole;
        _scoresByType = byType;
        _legacyCoItem = co;
        _legacyPssItem = pss;
        pretestAck = ack;
        loading = false;
      });
    }
  }

  Future<void> _bootstrap() async {
    final role = await Prefs.getRole();
    final ack = await Prefs.getBool('pretest_ack') ?? false;
    final isFatherRole = (role == 'father');

    try {
      final dynamic response = await _api.getMyFormScores();
      final List items = (response is List)
          ? response
          : (response is Map ? (response['items'] as List? ?? []) : []);
      await Prefs.setCachedJson(_kScoresCacheKey, items);
      _applyScoreItems(items, isFatherRole: isFatherRole, ack: ack);
    } catch (e) {
      if (e is ApiError && e.status == 0) {
        final cached = await Prefs.getCachedJson(_kScoresCacheKey);
        if (cached is List) {
          _applyScoreItems(cached, isFatherRole: isFatherRole, ack: ack);
          return;
        }
      }
      if (mounted) {
        setState(() {
          isFather = isFatherRole;
          pretestAck = ack;
          loading = false;
        });
      }
    }
  }

  Map<String, dynamic>? _scoreForSlot(FormSlotItem slot) =>
      _scoresByType[slot.type.toUpperCase()];

  bool _isSlotDone(FormSlotItem slot) {
    final item = _scoreForSlot(slot);
    return (item?['score'] != null) ||
        (item?['submittedAt'] != null) ||
        (item?['doneAt'] != null);
  }

  int get _completedSlotsCount => _pretestSlots.where(_isSlotDone).length;

  bool get _isAllPretestsDone =>
      _pretestSlots.isNotEmpty && _completedSlotsCount >= _pretestSlots.length;

  Future<void> _markDoneAndGoHome() async {
    await Prefs.setBool('pretest_ack', true);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.homePatient, (_) => false);
  }

  void _handleOpenForm(String title, String url, {String? prefix}) {
    if (url.isEmpty) {
      showAppSnackBar(context, message: "Tautan formulir belum tersedia.", isError: true);
      return;
    }

    if (isFather) {
      showAppInfoDialog(
        context,
        title: 'Info untuk Ayah',
        message: 'Pengisian dilakukan oleh Ibu. Ayah hanya sebagai pemantau.',
        variant: InfoDialogVariant.info,
        buttonLabel: 'Oke',
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InAppViewerPage(title: title, url: url),
      ),
    ).then((_) async {
      await _syncAndRefresh(prefix: prefix);
    });
  }

  Widget _card({
    required FormSlotItem slot,
    required Map<String, dynamic>? item,
  }) {
    final title = slot.title;
    final url = slot.url;
    final score = item?['score'];
    final submittedAt = item?['submittedAt'] ?? item?['doneAt'];
    final isDone = (score != null) || (submittedAt != null);
    final isPrimary = slot.type == 'PRETEST';
    final hasLegacyCo = isPrimary && _legacyCoItem != null && _legacyCoItem != item && _legacyCoItem!['score'] != null;
    final hasLegacyPss = isPrimary && _legacyPssItem != null && _legacyPssItem != item && _legacyPssItem!['score'] != null;

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? const Color(0xFFD1FAE5) : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDone ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
            size: 14,
            color: isDone ? const Color(0xFF064E3B) : const Color(0xFF78350F),
          ),
          const SizedBox(width: 4),
          Text(
            isDone ? 'Selesai' : 'Belum',
            style: TextStyle(
              fontFamily: 'Inter',
              color: isDone ? const Color(0xFF064E3B) : const Color(0xFF78350F),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Kuesioner evaluasi awal sebelum intervensi',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      badge,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.score_rounded, size: 18, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      const Text(
                        'Skor Pre-Test:',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        AppDateFormatter.score(score),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasLegacyCo || hasLegacyPss) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (hasLegacyCo)
                    Text(
                      'CO Partner: ${AppDateFormatter.score(_legacyCoItem!['score'])}',
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: Color(0xFF475569)),
                    ),
                  if (hasLegacyPss)
                    Text(
                      'PSS:NICU: ${AppDateFormatter.score(_legacyPssItem!['score'])}',
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: Color(0xFF475569)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.calendar_today_rounded, size: 18, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      const Text(
                        'Tanggal dikerjakan:',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        AppDateFormatter.dateTime(submittedAt),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _handleOpenForm(title, url, prefix: slot.prefix),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text(
                    'Buka Formulir Pre-Test',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showButtonContinue = _isAllPretestsDone && !pretestAck;
    final showValidatedMsg = _isAllPretestsDone && pretestAck;
    final int totalSlots = _pretestSlots.isEmpty ? 1 : _pretestSlots.length;
    final int completedCount = _completedSlotsCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: evaluationAppBar(
        context: context,
        title: 'Pre-Test',
        onRefresh: _syncAndRefresh,
      ),
      body: SafeArea(
        top: false,
        child: loading
            ? const LoadingOverlay(message: "Memuat Status Pre-Test...")
            : RefreshIndicator(
              onRefresh: _syncAndRefresh,
              color: const Color(0xFF10B981),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (isFather)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded, color: Color(0xFF0284C7), size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ayah hanya sebagai pemantau, Pengisian dilakukan oleh Ibu.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF072846),
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Card Container Instruksi & Visual Progress Tracker
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded, color: Color(0xFF0284C7), size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Progress Evaluasi: $completedCount/$totalSlots Selesai',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF072846),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (completedCount / totalSlots).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: const Color(0xFFBAE6FD),
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Silakan kerjakan form kuesioner Pre-Test di bawah ini. Selesaikan form ini untuk membuka jadwal evaluasi Post-Test.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: Color(0xFF072846),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_pretestSlots.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.assignment_outlined, size: 42, color: Color(0xFF94A3B8)),
                          SizedBox(height: 10),
                          Text(
                            'Formulir Pre-Test Belum Dikonfigurasi',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Silakan hubungi Admin apabila formulir Pre-Test belum muncul.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final slot in _pretestSlots) ...[
                      _card(slot: slot, item: _scoreForSlot(slot)),
                      const SizedBox(height: 16),
                    ],

                  const SizedBox(height: 8),

                  if (showButtonContinue)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: ElevatedButton.icon(
                        onPressed: _markDoneAndGoHome,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_rounded, size: 20),
                        label: const Text(
                          'Kembali ke Beranda',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  if (showValidatedMsg)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_rounded, color: Color(0xFF064E3B), size: 22),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Pre test telah divalidasi. Anda dapat kembali ke beranda.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
      ),
    );
  }
}