import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/storage.dart';
import '../routes.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  bool _isVersionOlder(String current, String latest) {
    if (current.isEmpty || latest.isEmpty) return false;

    final cParts = current.split('+')[0].split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final lParts = latest.split('+')[0].split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final len = cParts.length > lParts.length ? cParts.length : lParts.length;

    for (int i = cParts.length; i < len; i++) {
      cParts.add(0);
    }
    for (int i = lParts.length; i < len; i++) {
      lParts.add(0);
    }

    for (int i = 0; i < len; i++) {
      if (cParts[i] < lParts[i]) return true;
      if (cParts[i] > lParts[i]) return false;
    }
    return false;
  }

  Future<void> _initApp() async {
    final api = ApiClient();

    // ------------------------------------------------------------
    // 1. APP VERSION CHECK
    // ------------------------------------------------------------
    try {
      final pkgInfo = await PackageInfo.fromPlatform();
      final currentVersion = pkgInfo.version;
      final versionConfig = await api.getAppVersionConfig();

      if (versionConfig.isNotEmpty) {
        final latestVersion = (versionConfig['latestVersion'] as String?) ?? currentVersion;
        final forceUpdate = (versionConfig['forceUpdate'] as bool?) ?? false;
        final storeUrl = (versionConfig['storeUrl'] as String?) ?? '';
        final releaseNotes = (versionConfig['releaseNotes'] as String?) ?? '';

        if (_isVersionOlder(currentVersion, latestVersion)) {
          if (!mounted) return;

          if (kDebugMode) debugPrint("🚀 Update Available: $currentVersion -> $latestVersion (Force: $forceUpdate)");

          // Tampilkan Dialog
          await showAppActionDialog(
            context,
            title: 'Update Tersedia',
            message: forceUpdate
                ? 'Versi aplikasi Anda ($currentVersion) sudah usang. Mohon update ke versi terbaru ($latestVersion) agar aplikasi berjalan optimal.'
                : 'Versi baru ($latestVersion) tersedia. Apakah Anda ingin update sekarang?',
            variant: forceUpdate ? InfoDialogVariant.warning : InfoDialogVariant.info,
            icon: Icons.system_update_rounded,
            primaryLabel: 'Update Sekarang',
            secondaryLabel: forceUpdate ? null : 'Nanti Saja',
            barrierDismissible: !forceUpdate,
            canPop: !forceUpdate,
            extraContent: releaseNotes.trim().isNotEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Catatan Pembaruan:',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          releaseNotes.trim(),
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12.5,
                            color: Color(0xFF475569),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            onPrimaryPressed: (ctx) async {
              if (storeUrl.isNotEmpty) {
                final uri = Uri.parse(storeUrl);
                try {
                  final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
                  if (!success) throw 'Could not launch $uri';
                } catch (e) {
                  if (kDebugMode) debugPrint('🔴 Gagal membuka link: $e');
                  if (!ctx.mounted) return;
                  showAppSnackBar(ctx, message: 'Gagal membuka link: $e', isError: true);
                }
              } else if (ctx.mounted) {
                showAppSnackBar(ctx, message: 'Link update belum tersedia.', isError: true);
              }
              if (!forceUpdate && ctx.mounted) {
                Navigator.pop(ctx);
              }
            },
          );

          if (forceUpdate) return;
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Gagal cek versi: $e");
    }

    // ------------------------------------------------------------
    // 2. Fetch Config Link Form
    // ------------------------------------------------------------
    try {
      final meta = await api.getFormConfigMeta();
      final linksRaw = meta['links'];
      final labelsRaw = meta['labels'];
      if (linksRaw is Map && linksRaw.isNotEmpty) {
        if (kDebugMode) debugPrint("🔍 DEBUG LINK CONFIG DITERIMA: ${linksRaw.length} items");
        await Prefs.setFormLinks(linksRaw.cast<String, dynamic>());
      }
      if (labelsRaw is Map && labelsRaw.isNotEmpty) {
        await Prefs.setFormLabels(labelsRaw.cast<String, dynamic>());
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Offline/Gagal load config: $e");
    }

    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    // 3. Cek Status Login
    final token = await Prefs.getToken();
    final role = await Prefs.getRole();

    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      if (role == 'nurse') {
        Navigator.pushReplacementNamed(context, Routes.nurseHome);
      } else {
        Navigator.pushReplacementNamed(context, Routes.homePatient);
      }
    } else {
      final last = await Prefs.getLastStartSeenMs();
      final now = DateTime.now().millisecondsSinceEpoch;
      const gateMs = 96 * 60 * 60 * 1000; // 96 jam

      final showStart = (last == null) || (now - last > gateMs);

      if (showStart) {
        await Prefs.setLastStartSeenNow();
      }

      if (!mounted) return;

      Navigator.pushReplacementNamed(
          context,
          showStart ? Routes.start : Routes.login
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppLogo(size: 120),
          SizedBox(height: 16),
          CircularProgressIndicator(),
          SizedBox(height: 8),
          Text("Menyiapkan aplikasi...", style: TextStyle(fontSize: 12, color: Colors.grey))
        ],
      )),
    );
  }
}