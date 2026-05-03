import 'dart:developer' as developer;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initialize(BuildContext context) async {
    // Demander la permission pour iOS et Android 13+
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      developer.log('Utilisateur a accordé la permission');
    }

    // Obtenir le token FCM (à envoyer au backend pour cibler cet appareil)
    String? token = await _fcm.getToken();
    developer.log("FCM Token: $token");

    // Gérer les messages quand l'app est au premier plan
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      developer.log('Message reçu au premier plan: ${message.notification?.title}');
      
      // Vérifier si le contexte est toujours valide avant d'afficher l'UI
      if (!context.mounted) return;

      if (message.notification != null) {
        _showLocalNotification(context, message);
      }
    });

    // Gérer quand l'utilisateur clique sur la notification (app en arrière-plan)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      developer.log('Notification cliquée !');
    });
  }

  void _showLocalNotification(BuildContext context, RemoteMessage message) {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.all(12),
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${message.notification?.title}: ${message.notification?.body}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent,
        actions: [
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('VOIR', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
