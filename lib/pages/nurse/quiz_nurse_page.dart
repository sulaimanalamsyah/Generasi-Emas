import 'package:material_ui/material_ui.dart';
import '../../core/form_slot_utils.dart';
import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/in_app_viewer_page.dart';

class QuizNursePage extends StatefulWidget {
  const QuizNursePage({super.key});

  @override
  State<QuizNursePage> createState() => _QuizNursePageState();
}

class _QuizNursePageState extends State<QuizNursePage> {
  final _api = ApiClient();
  bool _loading = true;

  List<_QuizItem> _items = [];

  static const _iconPalette = [
    (icon: Icons.menu_book_rounded, color: Color(0xFF10B981), bgColor: Color(0xFFD1FAE5)),
    (icon: Icons.forum_outlined, color: Color(0xFF0284C7), bgColor: Color(0xFFE0F2FE)),
    (icon: Icons.handshake_outlined, color: Color(0xFF6366F1), bgColor: Color(0xFFEEF2FF)),
    (icon: Icons.quiz_outlined, color: Color(0xFF0EA5E9), bgColor: Color(0xFFE0F2FE)),
  ];

  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    setState(() => _loading = true);
    final snapshot = await fetchFormConfigWithCache(_api);
    final slots = extractNurseQuizSlots(snapshot.links, snapshot.labels);

    if (mounted) {
      setState(() {
        _items = [
          for (int i = 0; i < slots.length; i++)
            _QuizItem(
              title: slots[i].title,
              desc: 'Formulir evaluasi klinis perawat NICU (Model I-FINC).',
              url: slots[i].url,
              icon: _iconPalette[i % _iconPalette.length].icon,
              color: _iconPalette[i % _iconPalette.length].color,
              bgColor: _iconPalette[i % _iconPalette.length].bgColor,
            ),
        ];
        _loading = false;
      });
    }
  }

  void _openForm(String title, String url) {
    if (url.isEmpty) {
      showAppSnackBar(
        context,
        message: "Tautan formulir evaluasi belum dikonfigurasi.",
        isError: true,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InAppViewerPage(
          title: title,
          url: url,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: enicareAppBar(
        context,
        title: 'Kuis Perawat',
        showBackButton: Navigator.of(context).canPop(),
        actions: [
          IconButton(
            tooltip: 'Perbarui Formulir',
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF0F172A)),
            onPressed: _loadLinks,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
          : RefreshIndicator(
              onRefresh: _loadLinks,
              color: const Color(0xFF10B981),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  // Info Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFBAE6FD)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.psychology_rounded, color: Color(0xFF0284C7), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Evaluasi Mandiri Klinis',
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF072846),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Formulir kuis ditujukan untuk mengukur pemahaman asuhan neonatal integratif keluarga (Model I-FINC).',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: Color(0xFF0369A1),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Section Title
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'DAFTAR TOPIK EVALUASI',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  // Quiz Items List
                  if (_items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.quiz_outlined, size: 42, color: Color(0xFF94A3B8)),
                          SizedBox(height: 10),
                          Text(
                            'Belum Ada Kuis Perawat Terkonfigurasi',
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
                            'Kuis yang ditambahkan melalui Portal Admin akan otomatis tampil di sini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._items.map((item) => _buildQuizCard(item)),

                  const SizedBox(height: 32),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildQuizCard(_QuizItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(16)),
        border: Border.fromBorderSide(BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                    color: item.bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: item.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.desc,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: Color(0xFF475569),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  onPressed: () => _openForm(item.title, item.url),
                  icon: const Icon(Icons.assignment_outlined, size: 18),
                  label: const Text(
                    'Buka Kuis',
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
}

class _QuizItem {
  final String title;
  final String desc;
  final String url;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _QuizItem({
    required this.title,
    required this.desc,
    required this.url,
    required this.icon,
    required this.color,
    required this.bgColor,
  });
}