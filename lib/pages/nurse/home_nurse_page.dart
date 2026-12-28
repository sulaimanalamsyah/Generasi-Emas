import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/maternal_guide_data.dart';
import '../../core/storage.dart';
import '../../services/api_client.dart';
import '../../routes.dart';
import '../../widgets/common.dart';
import '../../widgets/whatsapp_group_card.dart';
import 'nurse_assign_patient_page.dart';

class HomeNursePage extends StatefulWidget {
  const HomeNursePage({super.key});

  @override
  State<HomeNursePage> createState() => _HomeNursePageState();
}

class _HomeNursePageState extends State<HomeNursePage> {
  final _api = ApiClient();
  bool _loading = true;
  int _patientCount = 0;
  String _rawName = 'Perawat';
  String? _salutation;
  String _displayName = 'Perawat';
  bool _roleOk = true;
  Map<String, String> _waGroup = const {};
  List<Map<String, dynamic>> _maternalGuideSlots = kDefaultMaternalGuideSlots;

  static const _kNursePatientsCacheKey = 'nurse_patients_list_v1';
  static const _kMaternalGuideCacheKey = 'maternal_guide_v1';

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _showDialogInfo(String title, String message, {bool isError = false, InfoDialogVariant? variant}) {
    return showAppInfoDialog(
      context,
      title: title,
      message: message,
      isError: isError,
      variant: variant,
    );
  }

  Future<void> _bootstrap() async {
    final role = await Prefs.getRole();
    if (role != 'nurse') {
      _roleOk = false;
      if (!mounted) return;

      await _showDialogInfo("Akses Ditolak", "Halaman ini khusus untuk akun Perawat.", isError: true);

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (_) => false);
      return;
    }

    final name = await Prefs.getDisplayName();
    final sal = await Prefs.getSalutation();
    _rawName = (name ?? 'Perawat').trim().isEmpty ? 'Perawat' : name!.trim();
    _salutation = sal;
    _displayName = formatNurseDisplayName(_rawName, _salutation);

    try {
      final results = await Future.wait([
        _api.nurseGetPatients(),
        fetchWhatsAppGroupWithFallback(),
        _api.getMaternalGuide().catchError((_) => <Map<String, dynamic>>[]),
      ]);
      final items = results[0] as List<dynamic>;
      final waGroup = results[1] as Map<String, String>;
      final guide = results[2] as List<Map<String, dynamic>>;
      await Prefs.setCachedJson(_kNursePatientsCacheKey, items);
      if (guide.isNotEmpty) {
        await Prefs.setCachedJson(_kMaternalGuideCacheKey, guide);
      }
      if (!mounted) return;
      setState(() {
        _patientCount = items.length;
        _waGroup = waGroup;
        if (guide.isNotEmpty) _maternalGuideSlots = guide;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && e.status == 0) {
        final cached = await Prefs.getCachedJson(_kNursePatientsCacheKey);
        final cachedGuide = await Prefs.getCachedJson(_kMaternalGuideCacheKey);
        if (!mounted) return;
        if (cached is List) {
          setState(() {
            _patientCount = cached.length;
            if (cachedGuide is List && cachedGuide.isNotEmpty) {
              _maternalGuideSlots = cachedGuide
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            }
            _loading = false;
          });
          showAppSnackBar(
            context,
            message: 'Menampilkan data terakhir tersimpan (mode luring).',
          );
          return;
        }
        setState(() => _loading = false);
        _showDialogInfo(
          "Luring",
          "Tidak ada koneksi internet. Data pasien mungkin belum termuat.",
          variant: InfoDialogVariant.warning,
        );
      } else {
        setState(() => _loading = false);
        _showDialogInfo("Gagal Memuat", "Gagal memuat data pasien: $e", isError: true);
      }
    }
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.nurseGetPatients(),
        fetchWhatsAppGroupWithFallback(),
        _api.getMaternalGuide().catchError((_) => <Map<String, dynamic>>[]),
      ]);
      final items = results[0] as List<dynamic>;
      final waGroup = results[1] as Map<String, String>;
      final guide = results[2] as List<Map<String, dynamic>>;
      await Prefs.setCachedJson(_kNursePatientsCacheKey, items);
      if (guide.isNotEmpty) {
        await Prefs.setCachedJson(_kMaternalGuideCacheKey, guide);
      }
      if (!mounted) return;
      setState(() {
        _patientCount = items.length;
        _waGroup = waGroup;
        if (guide.isNotEmpty) _maternalGuideSlots = guide;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);

      if (e is ApiError && e.status == 0) {
        _showDialogInfo(
          "Luring",
          "Tidak ada koneksi internet. Gagal memperbarui data.",
          variant: InfoDialogVariant.warning,
        );
      } else {
        _showDialogInfo("Gagal", "Gagal memuat data: $e", isError: true);
      }
    }
  }

  Future<void> _logout() async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Keluar?',
      message: 'Anda akan keluar dari sesi perawat. Lanjutkan?',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );

    if (!ok) return;

    await _api.logout();

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, Routes.start, (_) => false);
  }

  Future<void> _openAssignPage() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const NurseAssignPatientPage(),
      ),
    );

    if (changed == true) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_roleOk) return const SizedBox.shrink();
    final isLargeText = MediaQuery.textScalerOf(context).scale(14) > 18;
    final activeSlot = activeMaternalGuideSlot(_maternalGuideSlots);

    final cardAssign = _NurseMenuCard(
      icon: Icons.person_add_alt_1_outlined,
      title: 'Assign Pasien',
      subtitle: 'Pilih pasien yang belum memiliki perawat',
      onTap: _openAssignPage,
    );
    final cardPatients = _NurseMenuCard(
      icon: Icons.diversity_3_outlined,
      title: 'Pasien Binaan',
      subtitle: 'Lihat data bayi, logbook, & jurnal per pasien',
      onTap: () => Navigator.pushNamed(context, Routes.nurseAgg),
    );
    final cardBrainstorm = _NurseMenuCard(
      icon: Icons.forum_outlined,
      title: 'Brainstorming',
      subtitle: 'Diskusi & catatan kasus perawat',
      onTap: () => Navigator.pushNamed(context, Routes.nurseBrainstorm),
    );
    final cardQuiz = _NurseMenuCard(
      icon: Icons.quiz_outlined,
      title: 'Kuis Perawat',
      subtitle: 'Evaluasi & pemahaman perawat',
      onTap: () => Navigator.pushNamed(context, Routes.nurseQuiz),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: enicareAppBar(
        context,
        title: 'ENI Care',
        showLogo: true,
        showBackButton: false,
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: const Color(0xFF10B981),
          child: _loading
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: const [
                    SizedBox(height: 100),
                    Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    // --- HERO GREETING CARD (MATCHING PATIENT HOME DESIGN) ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Text(
                                'Halo, $_displayName!',
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: const Text(
                                  'Perawat',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Hari ini: ${DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.now())}',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.people_alt_outlined, size: 18, color: Colors.white),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Pasien Binaan: $_patientCount Pasien',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pushNamed(context, Routes.guide),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF047857),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              ),
                              icon: const Icon(Icons.auto_stories_rounded, size: 18),
                              label: const Text(
                                'Buka Panduan',
                                style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (activeSlot != null) ...[
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () => Navigator.pushNamed(context, Routes.guide),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.schedule_rounded, color: Colors.white, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Aktivitas NICU Saat Ini (${activeSlot['timeRange']} WIB)',
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF047857),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${activeSlot['title']}',
                                      style: const TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Color(0xFF059669)),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // --- SECTION TITLE ---
                    const Text(
                      'Menu Utama Perawat',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // --- FLEXIBLE SHORTCUT CARDS (Zero 4px Overflow) ---
                    if (isLargeText) ...[
                      cardAssign,
                      const SizedBox(height: 12),
                      cardPatients,
                      const SizedBox(height: 12),
                      cardBrainstorm,
                      const SizedBox(height: 12),
                      cardQuiz,
                    ] else ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: cardAssign),
                            const SizedBox(width: 14),
                            Expanded(child: cardPatients),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: cardBrainstorm),
                            const SizedBox(width: 14),
                            Expanded(child: cardQuiz),
                          ],
                        ),
                      ),
                    ],

                    if ((_waGroup['url'] ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 20),
                      WhatsAppGroupCard(
                        url: _waGroup['url'] ?? '',
                        title: _waGroup['title'] ?? '',
                        description: _waGroup['description'] ?? '',
                        ctaLabel: _waGroup['ctaLabel'] ?? '',
                      ),
                    ],

                    const SizedBox(height: 24),

                    const Text(
                      'Pengaturan Akun',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: () => showChangePasswordSheet(context),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 60),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.lock_reset_rounded, size: 22, color: Color(0xFF047857)),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ubah Kata Sandi',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    Text(
                                      'Perbarui kata sandi akun Anda',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12.5,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: _logout,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 60),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.logout_rounded, size: 22, color: Color(0xFFDC2626)),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Keluar',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFFDC2626),
                                      ),
                                    ),
                                    Text(
                                      'Keluar dari sesi perawat aktif',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 12.5,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const AppVersionFooter(),
                  ],
                ),
        ),
      ),
    );
  }
}

class _NurseMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NurseMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 132),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 26, color: const Color(0xFF10B981)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF475569),
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}