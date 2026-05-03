import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'auth_service.dart';

class FedaPayService {
  final AuthService _authService = AuthService();

  // ATTENTION : Utilisez votre SECRET KEY (sk_sandbox_...) et non la webhook key (wh_...)
  final String _secretKey = 'sk_sandbox_U22mXjlGgniYBsaWCDdAPCXP';

  void init() {
    // Initialisation
  }

  Future<void> processPayment(BuildContext context) async {
    final user = _authService.currentUser;
    if (user == null) return;

    try {
      final response = await http.post(
        Uri.parse('https://sandbox-api.fedapay.com/v1/transactions'),
        headers: {
          'Authorization': 'Bearer $_secretKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'description': 'Abonnement PRO Monitoring 228',
          'amount': 2000,
          'currency': {'iso': 'XOF'},
          'callback_url': 'https://monitoring228-paygate.onrender.com/fedapay-webhook',
          'customer': {
            'firstname': user.displayName ?? 'Artiste',
            'lastname': 'M228',
            'email': user.email ?? 'artiste@monitoring228.tg',
          },
          'metadata': {
            'user_id': user.uid,
          }
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Le chemin correct dans la réponse FedaPay est souvent 'v1/transaction' ou directement 'transaction'
        final transaction = data['v1/transaction'] ?? data['transaction'];
        final String transactionId = transaction['id'].toString();

        final tokenResponse = await http.post(
          Uri.parse('https://sandbox-api.fedapay.com/v1/transactions/$transactionId/token'),
          headers: {
            'Authorization': 'Bearer $_secretKey',
            'Content-Type': 'application/json',
          },
        );

        if (tokenResponse.statusCode == 200) {
          final tokenData = jsonDecode(tokenResponse.body);
          final String? paymentUrl = tokenData['url'] ?? tokenData['v1/url'];

          if (paymentUrl != null) {
            final Uri url = Uri.parse(paymentUrl);
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        }
      } else {
        throw 'Erreur API: ${response.statusCode}';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur technique : $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
