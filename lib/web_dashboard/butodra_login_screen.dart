import 'package:flutter/material.dart';
import 'butodra_dashboard.dart';

class ButodraLoginScreen extends StatefulWidget {
  const ButodraLoginScreen({super.key});

  @override
  State<ButodraLoginScreen> createState() => _ButodraLoginScreenState();
}

class _ButodraLoginScreenState extends State<ButodraLoginScreen> {
  final _passwordController = TextEditingController();
  
  // TODO: Déplacer ce mot de passe dans un fichier de configuration sécurisé ou variable d'environnement
  final String _adminPassword = "BUTODRA_ADMIN_228"; 
  
  bool _isError = false;

  void _verifyPassword() {
    if (_passwordController.text == _adminPassword) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ButodraDashboard()),
      );
    } else {
      setState(() {
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_balance, size: 64, color: Color(0xFF006B3F)),
              const SizedBox(height: 16),
              const Text(
                'ACCÈS DIRECTION BUTODRA',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              const Text(
                'Veuillez entrer le code d\'accès administratif',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Code d\'accès',
                  errorText: _isError ? 'Code incorrect. Accès refusé.' : null,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                ),
                onSubmitted: (_) => _verifyPassword(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _verifyPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006B3F),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('ENTRER DANS LE DASHBOARD'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                child: const Text('Retour à l\'espace Artiste', style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
