
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shop_sphere_dashboard/features/users/data/model/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;


  static Future<String?> getToken() async {
    await _messaging.requestPermission();
    final registeredToken = _messaging.onRegistered.first;
    await _messaging.register();
    return registeredToken;
  }


 static Future<void> sendNotification({
  required NotificationModel notification,
  required String token,
}) async {
  final response = await Supabase.instance.client.functions.invoke(
    'send-notification',
    body: {
      'token': token,
      'title': notification.title,
      'body': notification.description,
      'imageUrl': notification.imageUrl,
      'productId': notification.productId,
    },
  );

  if (response.status != 200) {
    throw StateError('FCM send failed (${response.status}): ${response.data}');
  }
}
}
