// ignore_for_file: depend_on_referenced_packages // timezone is transitive via flutter_local_notifications
import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:timezone/timezone.dart' as tz;
import 'api_client.dart';
import '../core/constants.dart';
import '../core/storage.dart';
import '../app.dart';
import '../routes.dart';

class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  FirebaseMessaging get _firebaseMessaging => FirebaseMessaging.instance;
  final _api = ApiClient();

  // Plugin Local Notifications untuk membuat channel & menampilkan notifikasi foreground
  final _localNotifications = FlutterLocalNotificationsPlugin();
  bool _listenersAttached = false;
  String? _lastSyncedAuth;
  String? _lastSyncedFid;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<String>? _onRegisteredSub;
  StreamSubscription<String>? _onUnregisteredSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;

  Future<void> init() async {
    try {
      // 1. Request Permission
      if (AppEnv.enableFcm) {
        await _firebaseMessaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // 2. Setup Notification Channel (Wajib untuk Android)
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'daily_channel_id', // ID harus SAMA dengan yang dikirim backend
        'Pengingat Harian', // Nama Channel yang muncul di setting HP
        description: 'Notifikasi rutin harian untuk Ibu & Ayah',
        importance: Importance.max, // MAX agar muncul pop-up (heads-up)
        playSound: true,
      );

      // Inisialisasi local notification settings
      const initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      const initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);

      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _handleNavigation(payload);
          }
        },
      );

      // Buat channel di Android
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);
      if (!AppEnv.enableFcm) {
        await androidPlugin?.requestNotificationsPermission();
        return;
      }

      // 2.5 Sinkronisasi penarikan ID FCM offline yang tertunda jika ada
      await syncPendingTokenRevocation();

      // 3. Pasang listener SEBELUM memanggil register() agar event onRegistered pertama tidak terlewat
      if (!_listenersAttached) {
        _listenersAttached = true;

        // Pasang listener konektivitas agar otomatis sinkron saat internet kembali aktif
        _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
          if (results.any((r) => r != ConnectivityResult.none)) {
            syncPendingTokenRevocation();
          }
        });

        _onRegisteredSub = _firebaseMessaging.onRegistered.listen((fid) async {
          final cleanFid = fid.trim();
          if (cleanFid.isEmpty) return;
          if (kDebugMode) {
            debugPrint("🔥 FCM FID Registered: $cleanFid");
          }
          await Prefs.setFcmDeviceId(cleanFid);
          final auth = await Prefs.getToken();
          if (auth != null && auth.isNotEmpty) {
            await _sendTokenToBackend(cleanFid, authToken: auth);
          }
        });

        _onUnregisteredSub = _firebaseMessaging.onUnregistered.listen((fid) async {
          if (kDebugMode) {
            debugPrint("🔕 FCM FID Unregistered: $fid");
          }
          _lastSyncedFid = null;
          _lastSyncedAuth = null;
          await Prefs.clearFcmDeviceId();
        });

        // 4. Handle Foreground Notification (Saat aplikasi dibuka)
        _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
          // Guard: Jika pengguna saat ini tidak memiliki sesi (sudah logout), abaikan notifikasi foreground
          final token = await Prefs.getToken();
          if (token == null) {
            if (kDebugMode) debugPrint('🔕 Abaikan notifikasi foreground karena pengguna sudah logout');
            return;
          }

          if (kDebugMode) debugPrint('🔔 Pesan Foreground: ${message.notification?.title}');

          RemoteNotification? notification = message.notification;
          AndroidNotification? android = message.notification?.android;
          final route = message.data['route'] as String?;

          if (notification != null && android != null) {
            await _localNotifications.show(
              id: notification.hashCode,
              title: notification.title,
              body: notification.body,
              payload: route ?? Routes.notifications,
              notificationDetails: NotificationDetails(
                android: AndroidNotificationDetails(
                  channel.id,
                  channel.name,
                  channelDescription: channel.description,
                  icon: '@mipmap/launcher_icon',
                  importance: Importance.max,
                  priority: Priority.high,
                ),
              ),
            );
          }
        });

        // 5. Handle Background Notification Click (App is running in background)
        _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          if (kDebugMode) debugPrint('🔔 Pesan Background di-klik: ${message.data}');
          final route = message.data['route'] as String?;
          _handleNavigation(route ?? Routes.notifications);
        });

        // 6. Handle Terminated Notification Click (App is opened from cold state)
        _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
          if (message != null) {
            if (kDebugMode) debugPrint('🔔 Pesan Terminated di-klik: ${message.data}');
            final route = message.data['route'] as String?;
            Future.delayed(const Duration(milliseconds: 500), () {
              _handleNavigation(route ?? Routes.notifications);
            });
          }
        });
      }

      // 7. Registrasikan perangkat untuk memperoleh/menyegarkan Firebase Installation ID (FID)
      final auth = await Prefs.getToken();
      if (auth != null && auth.isNotEmpty) {
        await sendCurrentToken();
      } else {
        await _firebaseMessaging.register();
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ FCM Init Error: $e");
    }
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    await _onRegisteredSub?.cancel();
    await _onUnregisteredSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedAppSub?.cancel();
    _connectivitySub = null;
    _onRegisteredSub = null;
    _onUnregisteredSub = null;
    _onMessageSub = null;
    _onMessageOpenedAppSub = null;
    _listenersAttached = false;
  }

  void _handleNavigation(String route) {
    try {
      if (kDebugMode) debugPrint("🚀 Navigating via Notification Deep Link to: $route");
      navigatorKey.currentState?.pushNamed(route);
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Error navigating from notification: $e");
    }
  }

  Future<void> sendCurrentToken() async {
    if (!AppEnv.enableFcm) return;
    try {
      final cachedFid = await Prefs.getFcmDeviceId();
      if (cachedFid != null && cachedFid.isNotEmpty) {
        await _sendTokenToBackend(cachedFid);
      }
      await _firebaseMessaging.register();
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Gagal registrasi FID FCM: $e");
    }
  }

  Future<void> _sendTokenToBackend(String token, {String? authToken}) async {
    if (!AppEnv.enableFcm) return;
    try {
      final resolvedAuth = authToken ?? await Prefs.getToken();
      if (resolvedAuth == null || resolvedAuth.isEmpty) return;
      if (_lastSyncedFid == token && _lastSyncedAuth == resolvedAuth) return;
      await _api.updateFcmToken(token);
      _lastSyncedFid = token;
      _lastSyncedAuth = resolvedAuth;
      if (kDebugMode) debugPrint("✅ FCM Token terkirim ke backend");
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Gagal kirim token ke backend (Mungkin belum login): $e");
    }
  }

  // Aktifkan Notifikasi (Ambil token & Kirim ke Backend)
  Future<void> enableNotifications() async {
    if (!AppEnv.enableFcm) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return;
    }
    try {
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      _lastSyncedFid = null;
      _lastSyncedAuth = null;
      final cachedFid = await Prefs.getFcmDeviceId();
      if (cachedFid != null && cachedFid.isNotEmpty) {
        await _api.updateFcmToken(cachedFid);
        _lastSyncedFid = cachedFid;
        _lastSyncedAuth = await Prefs.getToken();
        if (kDebugMode) debugPrint("✅ Notifikasi Diaktifkan (Cached FID Sent)");
      }
      await _firebaseMessaging.register();
    } catch (e) {
      if (kDebugMode) debugPrint("❌ Gagal enable notif: $e");
      rethrow;
    }
  }

  // Matikan Notifikasi (Kirim null ke Backend)
  Future<void> disableNotifications() async {
    if (!AppEnv.enableFcm) return;
    try {
      _lastSyncedFid = null;
      _lastSyncedAuth = null;
      await _api.updateFcmToken(null);
      if (kDebugMode) debugPrint("✅ Notifikasi Dinonaktifkan (Token Removed)");
    } catch (e) {
      if (kDebugMode) debugPrint("❌ Gagal disable notif: $e");
      rethrow;
    }
  }

  static const int _kDailyReminderBaseId = 9000;
  static const int _kMaxDailyReminderSlots = 10;

  /// Schedule or cancel daily local notifications matching backend NOTIF_SCHEDULES_JSON (WIB = UTC+7).
  Future<void> syncScheduledDailyReminders(
    List<Map<String, dynamic>> schedules, {
    required bool enabled,
  }) async {
    for (int offset = 0; offset < _kMaxDailyReminderSlots; offset++) {
      try {
        await _localNotifications.cancel(id: _kDailyReminderBaseId + offset);
      } catch (_) {}
    }

    if (!enabled) return;

    const androidDetails = AndroidNotificationDetails(
      'daily_channel_id',
      'Pengingat Harian',
      channelDescription: 'Notifikasi rutin harian untuk Ibu & Ayah',
      icon: '@mipmap/launcher_icon',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    final nowUtc = DateTime.now().toUtc();

    var idx = 0;
    for (final s in schedules) {
      if (idx >= _kMaxDailyReminderSlots) break;
      if (s['enabled'] == false) continue;

      final hourWib = int.tryParse('${s['hourWib'] ?? 7}') ?? 7;
      final minuteWib = int.tryParse('${s['minuteWib'] ?? 0}') ?? 0;
      final utcTotalMinutes = ((hourWib * 60 + minuteWib) - 7 * 60 + 1440) % 1440;
      final utcHour = utcTotalMinutes ~/ 60;
      final utcMinute = utcTotalMinutes % 60;

      var nextUtc = DateTime.utc(
        nowUtc.year,
        nowUtc.month,
        nowUtc.day,
        utcHour,
        utcMinute,
      );
      if (!nextUtc.isAfter(nowUtc)) {
        nextUtc = nextUtc.add(const Duration(days: 1));
      }

      try {
        await _localNotifications.zonedSchedule(
          id: _kDailyReminderBaseId + idx,
          title: (s['title'] ?? s['label'] ?? 'Pengingat Harian ENICare').toString(),
          body: (s['body'] ?? 'Jangan lupa isi catatan perawatan bayi hari ini.').toString(),
          scheduledDate: tz.TZDateTime.from(nextUtc, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: (s['route'] ?? Routes.notifications).toString(),
        );
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Gagal menjadwalkan pengingat lokal #$idx: $e');
      }
      idx++;
    }
  }

  /// Sinkronisasi pencabutan token FCM yang tertunda akibat logout dalam kondisi offline
  Future<void> syncPendingTokenRevocation() async {
    if (!AppEnv.enableFcm) return;
    try {
      final pendingToken = await Prefs.getPendingFcmRevocation();
      if (pendingToken != null && pendingToken.trim().isNotEmpty) {
        if (kDebugMode) debugPrint("🔄 Sinkronisasi penarikan token FCM offline yang tertunda...");
        await _api.revokeFcmTokenPublic(pendingToken.trim());
        await Prefs.clearPendingFcmRevocation();
        _lastSyncedFid = null;
        _lastSyncedAuth = null;
        try {
          await _firebaseMessaging.unregister();
        } catch (_) {}
        await Prefs.clearFcmDeviceId();
        if (kDebugMode) debugPrint("✅ Token FCM offline berhasil dicabut dari backend & perangkat");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("⚠️ Gagal sinkronisasi pending FCM revocation (akan dicoba lagi nanti): $e");
    }
  }
}