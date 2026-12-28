import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/storage.dart';
import '../services/api_client.dart';
import 'common.dart';
import 'in_app_viewer_page.dart';

const _kWaGroupCacheKey = 'whatsapp_group_config_v1';

/// Fetches Admin-configured WhatsApp group invite link & metadata with offline cache fallback.
Future<Map<String, String>> fetchWhatsAppGroupWithFallback() async {
  try {
    final remote = await ApiClient().getWhatsAppGroup();
    if (remote.isNotEmpty) {
      await Prefs.setCachedJson(_kWaGroupCacheKey, remote);
      return remote;
    }
  } catch (_) {}

  final cached = await Prefs.getCachedJson(_kWaGroupCacheKey);
  if (cached is Map) {
    return cached.map((k, v) => MapEntry(k.toString(), (v ?? '').toString()));
  }
  return const {};
}

/// Crisp vector WhatsApp logo (speech bubble + handset) rendered with CustomPaint.
class WhatsAppLogoIcon extends StatelessWidget {
  final double size;
  final Color bubbleColor;
  final Color glyphColor;

  const WhatsAppLogoIcon({
    super.key,
    this.size = 24,
    this.bubbleColor = const Color(0xFF25D366),
    this.glyphColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _WhatsAppLogoPainter(
          bubbleColor: bubbleColor,
          glyphColor: glyphColor,
        ),
      ),
    );
  }
}

class _WhatsAppLogoPainter extends CustomPainter {
  final Color bubbleColor;
  final Color glyphColor;

  const _WhatsAppLogoPainter({
    required this.bubbleColor,
    required this.glyphColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height * 0.48);
    final radius = s * 0.44;

    final fillPaint = Paint()
      ..color = bubbleColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Speech bubble circle + bottom-left tail
    final bubblePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..moveTo(center.dx - radius * 0.72, center.dy + radius * 0.42)
      ..lineTo(center.dx - radius * 1.02, center.dy + radius * 1.06)
      ..lineTo(center.dx - radius * 0.25, center.dy + radius * 0.85)
      ..close();
    canvas.drawPath(bubblePath, fillPaint);

    // Inner handset silhouette
    final phonePaint = Paint()
      ..color = glyphColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final phonePath = Path()
      ..moveTo(center.dx - radius * 0.34, center.dy - radius * 0.32)
      ..quadraticBezierTo(
        center.dx - radius * 0.42,
        center.dy + radius * 0.08,
        center.dx + radius * 0.02,
        center.dy + radius * 0.34,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.26,
        center.dy + radius * 0.44,
        center.dx + radius * 0.38,
        center.dy + radius * 0.26,
      );
    canvas.drawPath(phonePath, phonePaint);
  }

  @override
  bool shouldRepaint(covariant _WhatsAppLogoPainter oldDelegate) {
    return oldDelegate.bubbleColor != bubbleColor || oldDelegate.glyphColor != glyphColor;
  }
}

/// Dedicated WhatsApp Group CTA card visible to registered Ibu, Ayah, and Perawat users.
/// Automatically hides when no valid URL is configured in Admin.
class WhatsAppGroupCard extends StatelessWidget {
  final String url;
  final String title;
  final String description;
  final String ctaLabel;

  const WhatsAppGroupCard({
    super.key,
    required this.url,
    this.title = '',
    this.description = '',
    this.ctaLabel = '',
  });

  Future<void> _openGroup(BuildContext context) async {
    final trimmed = url.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
      showAppSnackBar(
        context,
        message: 'Tautan grup WhatsApp belum valid.',
        isError: true,
      );
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InAppViewerPage(
              title: title.isNotEmpty ? title : 'Grup WhatsApp',
              url: trimmed,
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InAppViewerPage(
              title: title.isNotEmpty ? title : 'Grup WhatsApp',
              url: trimmed,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return const SizedBox.shrink();

    final displayTitle = title.trim().isNotEmpty ? title.trim() : 'Grup WhatsApp ENICare';
    final displayDesc = description.trim().isNotEmpty
        ? description.trim()
        : 'Bergabung bersama orang tua dan tim pendamping untuk diskusi & informasi.';
    final displayCta = ctaLabel.trim().isNotEmpty ? ctaLabel.trim() : 'Gabung Grup WhatsApp';
    final isLargeText = MediaQuery.textScalerOf(context).scale(14) > 18;

    final ctaButton = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: FilledButton.icon(
        onPressed: () => _openGroup(context),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF128C7E),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const WhatsAppLogoIcon(
          size: 18,
          bubbleColor: Colors.white,
          glyphColor: Color(0xFF128C7E),
        ),
        label: Text(
          displayCta,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF86EFAC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openGroup(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      alignment: Alignment.center,
                      child: const WhatsAppLogoIcon(
                        size: 30,
                        bubbleColor: Color(0xFF25D366),
                        glyphColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayTitle,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displayDesc,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12.5,
                              height: 1.4,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isLargeText)
                  ctaButton
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: ctaButton,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
