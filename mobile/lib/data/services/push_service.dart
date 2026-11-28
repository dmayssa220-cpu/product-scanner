import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class PushService {
  PushService(this._api);
  final ApiClient _api;

  Future<void> init() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      final token = await messaging.getToken();
      if (token != null) {
        await _api.post('/notifications/register', {'token': token}, auth: true);
        debugPrint('FCM token enregistré');
      }

      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        await _api.post('/notifications/register', {'token': newToken}, auth: true);
      });
    } catch (e) {
      debugPrint('PushService init error: $e');
    }
  }
}