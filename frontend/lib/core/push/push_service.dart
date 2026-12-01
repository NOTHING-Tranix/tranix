import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/interceptors.dart';
import '../providers.dart';

/// A-303: FCM token registration (`POST /me/devices`), foreground notifications and tap routing.
/// Firebase needs `android/app/google-services.json` (founder action F-4); without it this service stays off
/// and the app still works with the in-app inbox.
class PushService {
  PushService(this._ref);

  final Ref _ref;
  final _local = FlutterLocalNotificationsPlugin();
  bool _started = false;

  /// Called with the payload route when the user taps a notification.
  void Function(String route)? onOpenRoute;

  /// Called when a push arrives while the app is open (refresh what is on screen).
  void Function()? onMessage;

  Future<void> start() async {
    if (_started || _ref.read(appConfigProvider).useMock || kIsWeb) return;
    _started = true; // set before any await: two quick calls must not initialise twice
    try {
      await Firebase.initializeApp();
    } catch (_) {
      debugPrint('Push disabled: Firebase is not configured');
      _started = false;
      return;
    }
    await _local.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
    const channel = AndroidNotificationChannel('tranix', 'Tranix', importance: Importance.high);
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    // ignore: deprecated_member_use
    final token = await messaging.getToken();
    if (token != null) await _register(token);
    // ignore: deprecated_member_use
    messaging.onTokenRefresh.listen(_register);
    FirebaseMessaging.onMessage.listen((m) {
      onMessage?.call();
      final n = m.notification;
      final title = n?.title ?? m.data['title'] as String?;
      final body = n?.body ?? m.data['body'] as String?;
      if (title == null && body == null) return;
      _local.show(
        id: m.messageId?.hashCode ?? m.hashCode,
        title: title,
        body: body,
        payload: m.data['route'] as String?,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: body == null ? null : BigTextStyleInformation(body),
          ),
        ),
      );
    });
    // Tapped while the app was in the background.
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data['route'] as String?));
    // Tapped while the app was closed: the app starts, then opens the route once signed in.
    final initial = await messaging.getInitialMessage();
    if (initial != null) _open(initial.data['route'] as String?);
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) _open(launch!.notificationResponse?.payload);
  }

  void _open(String? route) {
    if (route == null || route.isEmpty) return;
    // Let the shell finish its first frame before navigating, so the page lands on top of the home tab.
    WidgetsBinding.instance.addPostFrameCallback((_) => onOpenRoute?.call(route));
  }

  Future<void> _register(String token) async {
    try {
      await guardApi(() => _ref.read(dioProvider).post<void>('/me/devices', data: {'fcmToken': token, 'platform': 'ANDROID'}));
    } catch (_) {
      // Retried on next start / token refresh.
    }
  }
}

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref));
