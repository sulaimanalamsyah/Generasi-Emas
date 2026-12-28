import 'package:material_ui/material_ui.dart';
import '../core/storage.dart';
import '../routes.dart';
import '../widgets/common.dart';

/// Groups Pre-Test, Post-Test, and Referensi under one calm folder screen
/// so the Home screen prioritizes educational Video and Module learning.
class EvaluationReferencePage extends StatefulWidget {
  const EvaluationReferencePage({super.key});

  @override
  State<EvaluationReferencePage> createState() => _EvaluationReferencePageState();
}

class _EvaluationReferencePageState extends State<EvaluationReferencePage> {
  bool _isGuest = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final guest = await Prefs.isGuest();
    if (!mounted) return;
    setState(() => _isGuest = guest);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: enicareAppBar(
        context,
        title: 'Evaluasi & Referensi',
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Kumpulan formulir evaluasi dan sumber bacaan ilmiah untuk mendukung pembelajaran perawatan bayi.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0xFF475569),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            _FolderItemCard(
              assetPath: 'assets/icons/pre-test.png',
              title: 'Pre-Test',
              subtitle: 'Evaluasi awal sebelum mempelajari materi perawatan bayi.',
              locked: _isGuest,
              onTap: () => _isGuest
                  ? showGuestGateDialog(context)
                  : Navigator.pushNamed(context, Routes.pretest),
            ),
            const SizedBox(height: 12),
            _FolderItemCard(
              assetPath: 'assets/icons/post-test.png',
              title: 'Post-Test',
              subtitle: 'Evaluasi berkala untuk memantau perkembangan pemahaman.',
              locked: _isGuest,
              onTap: () => _isGuest
                  ? showGuestGateDialog(context)
                  : Navigator.pushNamed(context, Routes.posttest),
            ),
            const SizedBox(height: 12),
            _FolderItemCard(
              assetPath: 'assets/icons/referensi.png',
              title: 'Referensi',
              subtitle: 'Kumpulan jurnal ilmiah dan panduan klinis tepercaya.',
              locked: false,
              onTap: () => Navigator.pushNamed(context, Routes.references),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderItemCard extends StatelessWidget {
  final String assetPath;
  final String title;
  final String subtitle;
  final bool locked;
  final VoidCallback onTap;

  const _FolderItemCard({
    required this.assetPath,
    required this.title,
    required this.subtitle,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: locked ? const Color(0xFFF1F5F9) : const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: locked ? const Color(0xFFE2E8F0) : const Color(0xFFA7F3D0)),
                    ),
                    child: Image.asset(
                      assetPath,
                      cacheWidth: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.folder_outlined,
                        color: Color(0xFF10B981),
                        size: 26,
                      ),
                    ),
                  ),
                  if (locked)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Icon(Icons.lock_rounded, size: 12, color: Color(0xFF64748B)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Color(0xFF475569),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF64748B)),
            ],
          ),
        ),
      ),
    );
  }
}
