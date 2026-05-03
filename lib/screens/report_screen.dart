import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/detection_model.dart';
import '../providers/monitoring_provider.dart';
import '../services/pdf_report_service.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import 'payment_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final PdfReportService _pdfService = PdfReportService();
  final AuthService _authService = AuthService();
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> _refreshDetections() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Future.delayed(const Duration(seconds: 2)); 
      if (!mounted) return;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Données actualisées avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: const Text('Erreur : Impossible de contacter le serveur'),
          backgroundColor: Theme.of(context).colorScheme.error,
          action: SnackBarAction(
            label: 'RÉESSAYER',
            textColor: Colors.white,
            onPressed: () => _refreshDetections(),
          ),
        ),
      );
    }
  }

  void _showProRestrictionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fonctionnalité PRO'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'La génération de rapports BUTODRA certifiés est réservée aux comptes PRO.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ANNULER'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PaymentScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006B3F), 
              foregroundColor: Colors.white
            ),
            child: const Text('DEVENIR PRO'),
          ),
        ],
      ),
    );
  }

  void _generateRealPdf(List<DetectionModel> detections) async {
    final user = _authService.currentUser;
    if (user == null) return;

    final navigator = Navigator.of(context);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      // Récupération ponctuelle du profil pour le PDF
      final profile = await _firebaseService.getUserProfile(user.uid).first;
      
      // Appel du service avec la Map correcte
      await _pdfService.generateAndPrintReport(profile as String, detections);
    } finally {
      if (mounted) {
        navigator.pop(); // Ferme le loader
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);
    final detections = provider.detections;
    final isPro = provider.isPro;

    return RefreshIndicator(
      onRefresh: _refreshDetections,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Dernières Détections',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  icon: const Icon(Icons.add_chart, color: Colors.orange, size: 22),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final message = await provider.addSampleDetection();
                    messenger.showSnackBar(
                      SnackBar(content: Text(message)),
                    );
                  },
                  tooltip: "Simuler une détection",
                ),
                TextButton.icon(
                  onPressed: () => isPro ? _generateRealPdf(detections) : _showProRestrictionDialog(),
                  icon: Icon(isPro ? Icons.picture_as_pdf : Icons.lock_outline, size: 18),
                  label: Text(
                    isPro ? 'Rapport' : 'PRO',
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: detections.isEmpty 
              ? const Center(child: Text("Aucune détection enregistrée."))
              : ListView.builder(
                  itemCount: detections.length,
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final detection = detections[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.music_note, color: Colors.blue),
                        title: Text(
                          detection.mediaName, 
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('${detection.dateTime.replaceAll('T', ' à ')}\nDurée: ${detection.duration}'),
                        trailing: const Icon(Icons.play_circle_outline, color: Colors.red),
                      ),
                    );
                  },
                ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
            child: ElevatedButton.icon(
              onPressed: () => isPro ? _generateRealPdf(detections) : _showProRestrictionDialog(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Colors.white,
              ),
              icon: Icon(isPro ? Icons.gavel : Icons.lock),
              label: Text(
                isPro ? 'GÉNÉRER LE DOSSIER DE PREUVES' : 'DÉBLOQUER LE PACK PRO',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
