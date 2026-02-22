import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:conceps/src/apps/routes.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'dart:convert';

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final _log = Logger();

  // Define High Importance Channel for Android
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description: 'This channel is used for important notifications.',
    importance: Importance.max,
  );

  Future<void> initialize() async {
    try {
      // 1. Request Permission
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      _log.i('User notification status: ${settings.authorizationStatus}');

      // 2. Setup Local Notifications (Needed for foreground banners on Android)
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: DarwinInitializationSettings(),
          );

      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          // Handle notification click here
          _log.i("Notification clicked: ${details.payload}");
          _handleNotificationNavigate(details.payload);
        },
      );

      // Create the high importance channel
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);

      // 3. Handle background messages
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      // 4. Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;

        if (notification != null && android != null && !kIsWeb) {
          _localNotifications.show(
            id: notification.hashCode,
            title: notification.title,
            body: notification.body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                _channel.id,
                _channel.name,
                channelDescription: _channel.description,
                icon: android.smallIcon ?? '@mipmap/ic_launcher',
                importance: Importance.max,
                priority: Priority.high,
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }
      });

      // 5. Handle interaction when app is in background or terminated
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _log.i(
          'User clicked on notification while app was in background: ${message.data}',
        );
        _handleNotificationNavigate(jsonEncode(message.data));
      });

      // Check for initial message (if app was terminated)
      RemoteMessage? initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        _log.i(
          'User clicked on notification while app was terminated: ${initialMessage.data}',
        );
        _handleNotificationNavigate(jsonEncode(initialMessage.data));
      }

      // 6. Token management
      _fcm.getToken().then((token) {
        _log.i("FCM Token: $token");
      });

      _fcm.onTokenRefresh.listen((token) {
        _log.i("FCM Token Refreshed: $token");
      });

      // 7. Subscribe to default topics
      _registerDefaultTopics();
    } catch (e) {
      _log.e("Error initializing Notification Service: $e");
    }
  }

  Future<void> _registerDefaultTopics() async {
    try {
      await subscribeToTopic('all_users');
      await subscribeToTopic('news');
      await subscribeToTopic('game_updates');
      _log.i("Default topics registered successfully");
    } catch (e) {
      _log.e("Error registering default topics: $e");
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _fcm.subscribeToTopic(topic);
      _log.i("Subscribed to topic: $topic");
    } catch (e) {
      _log.e("Error subscribing to topic $topic: $e");
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);
      _log.i("Unsubscribed from topic: $topic");
    } catch (e) {
      _log.e("Error unsubscribing from topic $topic: $e");
    }
  }

  void _handleNotificationNavigate(String? payload) {
    if (payload == null) {
      return;
    }
    _log.i("Attempting to navigate with payload: $payload");
    try {
      final Map<String, dynamic> data = jsonDecode(payload);

      // Handle custom navigation based on data
      final String? screen = data['screen'];
      final String? type = data['type'];

      if (screen == 'profile') {
        Routes().router.pushNamed(RouteNames.profile);
      } else if (screen == 'notifications') {
        Routes().router.pushNamed(RouteNames.notifications);
      } else if (type == 'game' && data['gameId'] != null) {
        Routes().router.pushNamed(RouteNames.notifications);
      } else {
        // Default navigation
        Routes().router.pushNamed(RouteNames.notifications);
      }
    } catch (e) {
      _log.e("Error navigating from notification: $payload. Error: $e");
      // Fallback to notifications page if JSON is malformed or other error
      Routes().router.pushNamed(RouteNames.notifications);
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // 1. Initialize Firebase first for the background isolate
  try {
    // Import for DefaultFirebaseOptions is needed if not already present
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // This might fail if already initialized
  }

  final log = Logger();
  log.i("Handling a background message: ${message.messageId}");

  // If the message contains a notification object, the OS will handle it.
  // If it's a DATA ONLY message, we manually show a local notification so it appears while app is killed.
  if (message.notification == null && message.data.isNotEmpty) {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    final FlutterLocalNotificationsPlugin localNotifications =
        FlutterLocalNotificationsPlugin();

    await localNotifications.show(
      id: message.hashCode,
      title: message.data['title'] ?? 'New Update',
      body: message.data['body'] ?? 'Check out the latest news!',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }
}
