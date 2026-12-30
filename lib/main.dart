import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'services/fcm_service.dart';
import 'core/constants.dart';
import 'widgets/common.dart';
import 'app.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) debugPrint("🌙 Background Message: ${message.messageId}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(kLightSystemUiOverlayStyle);
  await initializeDateFormatting('id_ID', null);

  if (kDebugMode) {
    debugPrint("✅ Environment active: ${AppEnv.environment} (API: ${AppEnv.apiBaseUrl})");
  }

  // 1. Setup Error Boundary (hide raw exception strings in release builds)
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 50,
            ),
            const SizedBox(height: 20),
            const Text(
              'Terjadi Kesalahan Tampilan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Mohon maaf, terjadi kesalahan teknis saat memuat halaman ini. Silakan kembali atau muat ulang.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  details.exception.toString(),
                  style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  };

  // 2. Init Firebase hanya jika AppEnv.enableFcm aktif
  if (AppEnv.enableFcm) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // 3. Init local notifications (dan FCM jika AppEnv.enableFcm aktif)
  if (!kIsWeb) {
    if (AppEnv.enableFcm) {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    }
    await FcmService().init();
  }

  runApp(const GenerasiEmasApp());
}
