import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/in_app_viewer_page.dart';

String normalizeIdPhone(String raw) {
  var p = raw.replaceAll(RegExp(r'\D'), '');
  if (p.startsWith('0')) p = '62${p.substring(1)}';
  if (p.startsWith('8')) p = '62$p';
  return p;
}

/// Opens WhatsApp externally with [text], falling back to [InAppViewerPage] if unavailable.
/// Returns `false` when [phoneRaw] is empty after normalization.
Future<bool> launchWhatsAppWithFallback(
  BuildContext context,
  String? phoneRaw, {
  required String text,
  String? viewerTitle,
}) async {
  final p = normalizeIdPhone(phoneRaw ?? '');
  if (p.isEmpty) return false;

  final uri = Uri.parse('https://wa.me/$p?text=${Uri.encodeComponent(text)}');
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => InAppViewerPage(
            title: viewerTitle ?? 'WhatsApp: $p',
            url: uri.toString(),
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
            title: viewerTitle ?? 'WhatsApp: $p',
            url: uri.toString(),
          ),
        ),
      );
    }
  }
  return true;
}
