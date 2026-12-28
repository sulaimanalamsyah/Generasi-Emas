import 'package:material_ui/material_ui.dart';
import '../core/storage.dart';
import '../core/youtube_helper.dart';
import '../routes.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';
import 'module_detail_page.dart';
import 'video_detail_page.dart';

/// Displays Admin-configured Registration & Application Usage Guides (Video & PDF)
/// accessible directly from StartPage without requiring login.
class AppGuidePage extends StatefulWidget {
  const AppGuidePage({super.key});

  @override
  State<AppGuidePage> createState() => _AppGuidePageState();
}

class _AppGuidePageState extends State<AppGuidePage> {
  final _api = ApiClient();
  static const _kAppGuideCacheKey = 'public_app_guide_v1';

  bool _loading = true;
  bool _isOffline = false;
  String? _error;
  List<Map<String, dynamic>> _items = const [];
  String _selectedFormat = 'ALL'; // 'ALL', 'VIDEO', 'PDF'

  @override
  void initState() {
    super.initState();
    _loadGuide();
  }

  Future<void> _loadGuide() async {
    setState(() {
      _loading = true;
      _error = null;
      _isOffline = false;
    });

    try {
      final remote = await _api.getAppGuide();
      await Prefs.setCachedJson(_kAppGuideCacheKey, remote);
      if (!mounted) return;
      setState(() {
        _items = remote;
        _loading = false;
      });
    } catch (e) {
      if (e is ApiError && e.status == 0) {
        final cached = await Prefs.getCachedJson(_kAppGuideCacheKey);
        if (mounted && cached is List) {
          setState(() {
            _items = cached.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
            _isOffline = false;
            _loading = false;
          });
          showAppSnackBar(
            context,
            message: 'Menampilkan panduan tersimpan (mode luring).',
          );
          return;
        }
      }
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (e is ApiError && e.status == 0) {
          _isOffline = true;
        } else {
          _error = '$e';
        }
      });
    }
  }

  String _formatOf(Map<String, dynamic> item) {
    final kind = (item['kind'] ?? '').toString().toUpperCase();
    if (kind == 'VIDEO') return 'VIDEO';
    if (kind == 'PDF') return 'PDF';
    final url = (item['url'] ?? '').toString().toLowerCase();
    if (YouTubeHelper.extractVideoId(url) != null || url.contains('youtu')) {
      return 'VIDEO';
    }
    return 'PDF';
  }

  void _openItem(Map<String, dynamic> item) {
    final format = _formatOf(item);
    final normalizedAll = _items.map((e) {
      return {
        'id': e['id']?.toString(),
        'title': (e['title'] ?? 'Panduan Aplikasi').toString(),
        'url': (e['url'] ?? '').toString(),
        'downloadUrl': e['downloadUrl']?.toString(),
        'description': e['description']?.toString(),
        'kind': _formatOf(e),
      };
    }).toList();

    if (format == 'VIDEO') {
      Navigator.pushNamed(
        context,
        Routes.videoDetail,
        arguments: VideoDetailArguments(
          itemId: item['id']?.toString(),
          title: (item['title'] ?? 'Video Panduan').toString(),
          url: (item['url'] ?? '').toString(),
          downloadUrl: item['downloadUrl']?.toString(),
          description: item['description']?.toString(),
          moduleTitle: 'Panduan Registrasi & Aplikasi',
          relatedVideos: normalizedAll,
        ),
      );
    } else {
      Navigator.pushNamed(
        context,
        Routes.moduleDetail,
        arguments: ModuleDetailArguments(
          itemId: item['id']?.toString(),
          title: (item['title'] ?? 'Dokumen Panduan').toString(),
          url: (item['url'] ?? '').toString(),
          downloadUrl: item['downloadUrl']?.toString(),
          description: item['description']?.toString(),
          moduleTitle: 'Panduan Registrasi & Aplikasi',
          kind: 'PDF',
          relatedItems: normalizedAll,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = _items.any((e) => _formatOf(e) == 'VIDEO');
    final hasPdf = _items.any((e) => _formatOf(e) == 'PDF');
    final showFilter = hasVideo && hasPdf;

    final filtered = _items.where((e) {
      if (_selectedFormat == 'ALL') return true;
      return _formatOf(e) == _selectedFormat;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: enicareAppBar(
        context,
        title: 'Panduan Aplikasi',
        actions: [
          IconButton(
            onPressed: _loadGuide,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF0F172A)),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF10B981)),
                    SizedBox(height: 14),
                    Text(
                      'Memuat panduan...',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              )
            : _isOffline || _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                            child: Icon(
                              _isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                              size: 44,
                              color: _isOffline ? const Color(0xFF64748B) : const Color(0xFFEF4444),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isOffline
                                ? 'Tidak ada koneksi internet.'
                                : 'Gagal memuat panduan: $_error',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: FilledButton.icon(
                              onPressed: _loadGuide,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Coba Lagi'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadGuide,
                    color: const Color(0xFF10B981),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Hero Header Card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0EA5E9).withValues(alpha: 0.22),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.menu_book_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Panduan Registrasi & Aplikasi',
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Pelajari langkah pendaftaran akun, aktivasi OTP WhatsApp, serta cara menggunakan fitur ENICare melalui video dan dokumen PDF.',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 13,
                                        height: 1.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (showFilter) ...[
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _filterChip('Semua (${_items.length})', 'ALL'),
                                const SizedBox(width: 8),
                                _filterChip('Video', 'VIDEO'),
                                const SizedBox(width: 8),
                                _filterChip('Dokumen PDF', 'PDF'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.video_library_outlined, size: 46, color: Color(0xFF94A3B8)),
                                SizedBox(height: 12),
                                Text(
                                  'Belum Ada Panduan Tersedia',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Panduan video dan PDF yang ditambahkan oleh Admin akan muncul di halaman ini.',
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
                          ...filtered.map((item) => _GuideItemCard(
                                item: item,
                                format: _formatOf(item),
                                onTap: () => _openItem(item),
                              )),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _selectedFormat == value;
    return InkWell(
      onTap: () => setState(() => _selectedFormat = value),
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE0F2FE) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFF0EA5E9) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? const Color(0xFF0369A1) : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String format;
  final VoidCallback onTap;

  const _GuideItemCard({
    required this.item,
    required this.format,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = (item['title'] ?? 'Panduan').toString();
    final desc = (item['description'] ?? '').toString().trim();
    final url = (item['url'] ?? '').toString();
    final isVideo = format == 'VIDEO';
    final thumbUrl = isVideo ? YouTubeHelper.getThumbnailUrl(url) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isVideo && thumbUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            thumbUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFF0F172A),
                              child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 48),
                            ),
                          ),
                          Container(color: Colors.black.withValues(alpha: 0.22)),
                          const Center(
                            child: CircleAvatar(
                              radius: 26,
                              backgroundColor: Color(0xE6FFFFFF),
                              child: Icon(Icons.play_arrow_rounded, color: Color(0xFF0F172A), size: 32),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isVideo ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isVideo ? Icons.play_circle_outline_rounded : Icons.picture_as_pdf_rounded,
                        color: isVideo ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isVideo ? const Color(0xFFFEE2E2) : const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isVideo ? 'VIDEO PANDUAN' : 'DOKUMEN PDF',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isVideo ? const Color(0xFF991B1B) : const Color(0xFF075985),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (desc.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              desc,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: Color(0xFF475569),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
