import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../core/pdf_helper.dart';
import '../services/offline_media_service.dart';
import 'common.dart';

/// Compact, high-contrast download control bar for Videos, Modules, and References.
class OfflineDownloadBar extends StatefulWidget {
  final String? itemId;
  final String title;
  final String primaryUrl;
  final String? downloadUrl;
  final String mediaType; // 'pdf' | 'video'
  final void Function(File localFile)? onPlayOfflineVideo;

  const OfflineDownloadBar({
    super.key,
    this.itemId,
    required this.title,
    required this.primaryUrl,
    this.downloadUrl,
    required this.mediaType,
    this.onPlayOfflineVideo,
  });

  @override
  State<OfflineDownloadBar> createState() => _OfflineDownloadBarState();
}

class _OfflineDownloadBarState extends State<OfflineDownloadBar> {
  OfflineMediaEntry? _entry;
  bool _checking = true;
  bool _downloading = false;
  double? _progress;

  String get _storageKey => OfflineMediaService.buildKey(
        mediaType: widget.mediaType,
        itemId: widget.itemId,
        primaryUrl: widget.primaryUrl,
      );

  String? get _effectiveDownloadUrl => PdfHelper.resolveEffectiveDownloadUrl(
        downloadUrl: widget.downloadUrl,
        primaryUrl: widget.primaryUrl,
      );

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  @override
  void didUpdateWidget(covariant OfflineDownloadBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemId != widget.itemId ||
        oldWidget.primaryUrl != widget.primaryUrl ||
        oldWidget.downloadUrl != widget.downloadUrl) {
      _checkStatus();
    }
  }

  Future<void> _checkStatus() async {
    setState(() => _checking = true);
    final found = await OfflineMediaService.getEntry(_storageKey);
    if (!mounted) return;
    setState(() {
      _entry = found;
      _checking = false;
    });
  }

  Future<void> _startDownload() async {
    final url = _effectiveDownloadUrl;
    if (url == null || _downloading) return;

    setState(() {
      _downloading = true;
      _progress = null;
    });
    try {
      final saved = await OfflineMediaService.downloadMedia(
        key: _storageKey,
        title: widget.title,
        downloadUrl: url,
        mediaType: widget.mediaType,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _entry = saved;
        _downloading = false;
        _progress = null;
      });
      showAppSnackBar(context, message: 'Materi tersimpan untuk akses offline.');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _progress = null;
      });
      showAppSnackBar(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  Future<void> _openOffline() async {
    final entry = _entry;
    if (entry == null) return;
    final file = File(entry.path);
    if (!await file.exists()) {
      await _checkStatus();
      return;
    }

    if (widget.mediaType == 'video' && widget.onPlayOfflineVideo != null) {
      widget.onPlayOfflineVideo!(file);
      return;
    }

    final result = await OfflineMediaService.openOfflinePdf(file);
    if (!mounted) return;
    if (result.type.name != 'done') {
      showAppSnackBar(
        context,
        message: 'Tidak dapat membuka file PDF offline. Pastikan HP memiliki aplikasi pembaca PDF.',
        isError: true,
      );
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Hapus Unduhan Offline?',
      message: 'Salinan offline "${widget.title}" akan dihapus dari perangkat ini. Anda tetap bisa mengunduhnya lagi nanti.',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );
    if (!ok) return;
    await OfflineMediaService.deleteDownload(_storageKey);
    if (!mounted) return;
    setState(() => _entry = null);
    showAppSnackBar(context, message: 'Salinan offline dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const SizedBox.shrink();

    final effectiveUrl = _effectiveDownloadUrl;
    if (_entry == null && effectiveUrl == null) {
      final label = PdfHelper.onlineOnlySourceLabel(widget.primaryUrl);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_outlined, size: 18, color: Color(0xFF475569)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Materi online ($label) — memerlukan koneksi internet untuk dibuka.',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_downloading) {
      final pct = _progress != null ? '${(_progress! * 100).round()}%' : '...';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.downloading_rounded, size: 18, color: Color(0xFF047857)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mengunduh untuk akses offline ($pct)',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 6,
                backgroundColor: const Color(0xFFD1FAE5),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
              ),
            ),
          ],
        ),
      );
    }

    if (_entry != null) {
      final sizeText = OfflineMediaService.formatBytes(_entry!.bytes);
      final isVideo = widget.mediaType == 'video';
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF86EFAC)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.offline_pin_rounded, size: 18, color: Color(0xFF047857)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tersimpan Offline ($sizeText)',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: FilledButton.icon(
                    onPressed: _openOffline,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: Icon(isVideo ? Icons.play_arrow_rounded : Icons.picture_as_pdf_rounded, size: 18),
                    label: Text(
                      isVideo ? 'Putar Offline' : 'Buka Offline',
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: OutlinedButton.icon(
                    onPressed: _confirmDelete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB91C1C),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text(
                      'Hapus',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: OutlinedButton.icon(
          onPressed: _startDownload,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF047857),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFF10B981), width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: const Icon(Icons.download_rounded, size: 20),
          label: Text(
            widget.mediaType == 'video' ? 'Unduh Video (Offline)' : 'Unduh PDF (Offline)',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
