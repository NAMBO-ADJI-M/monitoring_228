import 'package:flutter/material.dart';
import '../services/fedapay_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final FedaPayService _fedaPayService = FedaPayService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _fedaPayService.init(); // Initialisation au démarrage de l'écran
  }

  Future<void> _startFedaPay() async {
    setState(() => _isProcessing = true);
    
    // Lance l'interface de paiement FedaPay
    await _fedaPayService.processPayment(context);
    
    if (mounted) {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passer au Pack PRO')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // CARTE DE PRIX SÉDUISANTE
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF006B3F), Color(0xFF004D26)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: const Column(
                children: [
                  Text('MONITORING PRO', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 16),
                  Text('2,000 F CFA', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                  Text('par mois', style: TextStyle(color: Colors.white70)),
                  SizedBox(height: 24),
                  Divider(color: Colors.white24),
                  SizedBox(height: 16),
                  _BenefitItem(text: 'Rapports PDF Certifiés illimités'),
                  _BenefitItem(text: 'Surveillance de toutes les radios'),
                  _BenefitItem(text: 'Preuves Audio téléchargeables'),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            const Text(
              'Paiement sécurisé via FedaPay',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Accepte T-Money, Flooz et Cartes Bancaires',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            
            const SizedBox(height: 32),

            if (_isProcessing)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _startFedaPay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006B3F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: const Text(
                  'PAYER MAINTENANT',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                ),
              ),
            
            const SizedBox(height: 24),
            
            Center(
              child: Image.network(
                'https://cdn.fedapay.com/img/fedapay-logo.png', // Logo officiel FedaPay
                height: 30,
                errorBuilder: (context, error, stackTrace) => const Text('FEDAPAY'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitItem extends StatelessWidget {
  final String text;
  const _BenefitItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 18),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      ),
    );
  }
}
