import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/localization/app_strings.dart';
import '../../data/datasources/cafe_remote_datasource.dart';
import 'language_provider.dart';

final cafeNotificationsProvider =
    AsyncNotifierProvider<CafeNotifications, bool>(CafeNotifications.new);

enum CafeNotificationResult {
  scheduled,
  sent,
  noCafe,
  locationUnavailable,
  permissionDenied,
}

class CafeNotifications extends AsyncNotifier<bool> {
  static const bool allowFcmTokenCopy =
      kDebugMode || bool.fromEnvironment('CAFIND_SHOW_FCM_TOKEN');

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static const _notificationId = 801;
  static const _demoNotificationId = 802;
  static const _dashboardNotificationId = 803;
  static const _dashboardChannel = AndroidNotificationChannel(
    'cafe_dashboard_push',
    'Notifikasi dari admin Cafind',
    importance: Importance.high,
  );
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static const _enabledKey = 'cafe_notifications_enabled';
  static const _previousCafeKey = 'cafe_notifications_previous_cafe';
  static const _deliveryKey = 'cafe_notifications_delivery';
  final _plugin = FlutterLocalNotificationsPlugin();
  late final _preferences = SharedPreferencesAsync();
  Future<void>? _initialization;
  Future<CafeNotificationResult>? _refresh;
  bool _changing = false;
  void Function(String cafeId)? _openCafe;
  Future<void>? _messagingConnection;

  @override
  Future<bool> build() async =>
      isSupported && (await _preferences.getBool(_enabledKey) ?? false);

  Future<void> connect(void Function(String cafeId) openCafe) async {
    if (!isSupported) return;
    _openCafe = openCafe;
    await _initialize();
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) {
      _onNotification(launch?.notificationResponse);
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await (_messagingConnection ??= _connectMessaging());
      } catch (error) {
        _messagingConnection = null;
        debugPrint('Cafind FCM initialization failed (${error.runtimeType})');
      }
    }
  }

  Future<void> _connectMessaging() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(_dashboardChannel);
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    final opened = FirebaseMessaging.onMessageOpenedApp.listen(_openMessage);
    final foreground = FirebaseMessaging.onMessage.listen((message) async {
      final notification = message.notification;
      final cafeId = _messageCafeId(message);
      if (notification == null || cafeId == null) return;
      try {
        await _plugin.show(
          id: _dashboardNotificationId,
          title: notification.title,
          body: notification.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _dashboardChannel.id,
              _dashboardChannel.name,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          payload: cafeId,
        );
      } catch (error) {
        debugPrint(
          'Cafind foreground FCM notification failed (${error.runtimeType})',
        );
      }
    });
    ref.onDispose(() {
      unawaited(opened.cancel());
      unawaited(foreground.cancel());
    });
    if (initialMessage != null) _openMessage(initialMessage);
  }

  String? _messageCafeId(RemoteMessage message) {
    final cafeId = message.data['cafe_id'];
    if (message.data['type'] == 'cafe_detail' &&
        cafeId is String &&
        _uuid.hasMatch(cafeId)) {
      return cafeId;
    }
    return null;
  }

  void _openMessage(RemoteMessage message) {
    final cafeId = _messageCafeId(message);
    if (cafeId != null) _openCafe?.call(cafeId);
  }

  Future<String?> getDemoFcmToken() async {
    if (!allowFcmTokenCopy || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    await _initialize();
    if (!await _hasNotificationPermission(request: true)) return null;
    return FirebaseMessaging.instance.getToken();
  }

  Future<void> _initialize() async {
    try {
      await (_initialization ??= _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_cafe_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _onNotification,
      ));
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  void _onNotification(NotificationResponse? response) {
    final cafeId = response?.payload;
    if ((response?.id == _notificationId ||
            response?.id == _dashboardNotificationId ||
            (kDebugMode && response?.id == _demoNotificationId)) &&
        cafeId != null &&
        cafeId.isNotEmpty) {
      _openCafe?.call(cafeId);
    }
  }

  Future<CafeNotificationResult?> setEnabled(bool enabled) async {
    if (!isSupported || _changing) return null;
    _changing = true;
    final previous = state.value ?? false;
    state = const AsyncLoading();
    try {
      await _initialize();
      if (enabled) {
        if (!await _hasLocationPermission(request: true)) {
          return CafeNotificationResult.locationUnavailable;
        }
        if (!await _hasNotificationPermission(request: true)) {
          return CafeNotificationResult.permissionDenied;
        }
      } else {
        // Let a foreground refresh finish before removing its scheduled alert.
        await _refresh?.then<void>(
          (_) {},
          onError: (Object _, StackTrace _) {},
        );
        await _plugin.cancel(id: _notificationId);
        if (kDebugMode) await _plugin.cancel(id: _demoNotificationId);
        await _preferences.remove(_deliveryKey);
      }
      await _preferences.setBool(_enabledKey, enabled);
      state = AsyncData(enabled);
    } finally {
      if (state.isLoading) state = AsyncData(previous);
      _changing = false;
    }
    return enabled ? await refresh() : null;
  }

  Future<CafeNotificationResult?> refresh() async {
    if (!isSupported || _changing || !await future || _changing) return null;
    final inProgress = _refresh;
    if (inProgress != null) return inProgress;
    final refresh = _schedule();
    _refresh = refresh;
    try {
      return await refresh;
    } finally {
      _refresh = null;
    }
  }

  Future<CafeNotificationResult?> showDemoNotification() async {
    if (!kDebugMode || !isSupported || _changing || state.value != true) {
      return null;
    }
    return _schedule(immediate: true);
  }

  Future<CafeNotificationResult> _schedule({bool immediate = false}) async {
    await _initialize();
    if (!await _hasLocationPermission()) {
      await _plugin.cancel(id: _notificationId);
      await _preferences.remove(_deliveryKey);
      return CafeNotificationResult.locationUnavailable;
    }
    if (!await _hasNotificationPermission()) {
      await _plugin.cancel(id: _notificationId);
      await _preferences.remove(_deliveryKey);
      return CafeNotificationResult.permissionDenied;
    }
    final now = DateTime.now();
    var deliverAt = now;
    if (!immediate) {
      deliverAt = DateTime(now.year, now.month, now.day, 12);
      if (!deliverAt.isAfter(now)) {
        deliverAt = DateTime(now.year, now.month, now.day + 1, 12);
      }
      final pending = await _plugin.pendingNotificationRequests();
      if (pending.any((request) => request.id == _notificationId) ||
          await _preferences.getInt(_deliveryKey) ==
              deliverAt.millisecondsSinceEpoch) {
        return CafeNotificationResult.scheduled;
      }
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 8),
      ),
    );
    final suggestion = await ref
        .read(cafeRemoteDatasourceProvider)
        .getNotificationSuggestion(
          latitude: position.latitude,
          longitude: position.longitude,
          deliverAt: deliverAt,
          previousCafeId: immediate
              ? null
              : await _preferences.getString(_previousCafeKey),
        );
    if (suggestion == null) return CafeNotificationResult.noCafe;
    if (_changing || state.value != true) {
      return CafeNotificationResult.scheduled;
    }
    if (!immediate && !deliverAt.isAfter(DateTime.now())) {
      return CafeNotificationResult.noCafe;
    }

    final english = ref.read(languageProvider) == AppLanguage.en;
    final (title, body) = switch (suggestion.kind) {
      'promo' when suggestion.promoSummary != null => (
        english ? 'Offer at ${suggestion.name}' : 'Promo di ${suggestion.name}',
        suggestion.promoSummary!,
      ),
      'popular' => (
        english ? 'Popular café nearby' : 'Kafe populer di sekitarmu',
        english
            ? 'See what people say about ${suggestion.name}.'
            : 'Lihat ulasan ${suggestion.name}.',
      ),
      'new_listing' => (
        english ? 'New in Cafind' : 'Baru di Cafind',
        english
            ? 'Discover ${suggestion.name} nearby.'
            : 'Kenali ${suggestion.name} di sekitarmu.',
      ),
      _ => (
        english ? 'Café nearby' : 'Kafe di sekitarmu',
        english
            ? 'Take a look at ${suggestion.name}.'
            : 'Lihat detail ${suggestion.name}.',
      ),
    };
    if (immediate) {
      await _plugin.show(
        id: _demoNotificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'cafe_recommendations_demo',
            english ? 'Recommendation demo' : 'Demo rekomendasi kafe',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: suggestion.id,
      );
      return CafeNotificationResult.sent;
    }

    await _plugin.zonedSchedule(
      id: _notificationId,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(deliverAt, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'cafe_recommendations',
          english ? 'Café recommendations' : 'Rekomendasi kafe',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: suggestion.id,
    );
    if (_changing || state.value != true) {
      await _plugin.cancel(id: _notificationId);
      return CafeNotificationResult.scheduled;
    }
    await _preferences.setInt(_deliveryKey, deliverAt.millisecondsSinceEpoch);
    await _preferences.setString(_previousCafeKey, suggestion.id);
    return CafeNotificationResult.scheduled;
  }

  Future<bool> _hasLocationPermission({bool request = false}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (request && permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  Future<bool> _hasNotificationPermission({bool request = false}) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (await android?.areNotificationsEnabled() == true) return true;
      return request && await android?.requestNotificationsPermission() == true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if ((await ios?.checkPermissions())?.isEnabled == true) return true;
    return request &&
        await ios?.requestPermissions(alert: true, sound: true) == true;
  }
}
