import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/monitoring_provider.dart';
import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/section_header.dart';
import 'web_media_screen.dart';
import 'payment_screen.dart'; 
import 'notification_settings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploadingPhoto = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);
    final firebaseService = FirebaseService();
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace Artiste'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: user == null 
        ? const Center(child: Text("Connectez-vous pour voir votre profil"))
        : StreamBuilder<Map<String, dynamic>>(
            stream: firebaseService.getUserSubscription(user.uid),
            builder: (context, subSnapshot) {
              final subscription = subSnapshot.data ?? {};
              
              return StreamBuilder<Map<String, dynamic>>(
                stream: firebaseService.getUserProfile(user.uid),
                builder: (context, profileSnapshot) {
                  final profile = profileSnapshot.data ?? {};
                  
                  return ListView(
                    padding: const EdgeInsets.all(16.0),
                    children: [
                      _buildArtistHeader(context, profile),
                      const SizedBox(height: 32),
                      const AppSectionHeader(title: 'Statistiques Globales'),
                      const SizedBox(height: 16),
                      _buildDynamicStats(context, provider, subscription),
                      const SizedBox(height: 32),
                      const AppSectionHeader(title: 'Évolution des Diffusions'),
                      const SizedBox(height: 16),
                      _buildTrendChartSection(context, provider),
                      const SizedBox(height: 32),
                      _buildSubscriptionCard(context, provider),
                      const SizedBox(height: 32),
                      const AppSectionHeader(title: 'Historique des Paiements'),
                      _buildPaymentHistory(user.uid, firebaseService),
                      const SizedBox(height: 32),
                      const AppSectionHeader(title: 'Configuration'),
                      _buildSettingsList(context, provider),
                    ],
                  );
                },
              );
            },
          ),
    );
  }

  Widget _buildDynamicStats(BuildContext context, MonitoringProvider provider, Map<String, dynamic> subscription) {
    final detections = provider.detections;
    
    final Set<String> uniqueCities = {};
    for (var d in detections) {
      final name = d.mediaName.toLowerCase();
      if (name.contains("lomé")) {
        uniqueCities.add("Lomé");
      } else if (name.contains("kara")) {
        uniqueCities.add("Kara");
      } else if (name.contains("sokodé")) {
        uniqueCities.add("Sokodé");
      } else if (name.contains("atakpamé")) {
        uniqueCities.add("Atakpamé");
      }
    }
    final String citiesCount = uniqueCities.isEmpty ? "0" : uniqueCities.length.toString();

    int months = 0;
    if (subscription['startDate'] != null) {
      try {
        final start = DateTime.parse(subscription['startDate']);
        final now = DateTime.now();
        months = ((now.year - start.year) * 12) + now.month - start.month;
        if (months < 1) {
          months = 1;
        }
      } catch (_) {
        months = 0;
      }
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: StatCard(label: 'Diffusions', value: provider.totalDetections.toString(), icon: Icons.radio, color: Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: StatCard(label: 'Villes', value: citiesCount, icon: Icons.location_city, color: Colors.green)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: StatCard(label: 'Droits Est.', value: provider.estimatedRights, icon: Icons.account_balance_wallet, color: Colors.orange)),
            const SizedBox(width: 12),
            Expanded(child: StatCard(label: 'Mois Actif', value: months.toString(), icon: Icons.calendar_today, color: Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildArtistHeader(BuildContext context, Map<String, dynamic> profile) {
    final cloudinary = CloudinaryService();
    final user = AuthService().currentUser;

    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                backgroundImage: profile['photoUrl'] != null ? NetworkImage(profile['photoUrl']) : null,
                child: (profile['photoUrl'] == null || _isUploadingPhoto) 
                  ? (_isUploadingPhoto ? const CircularProgressIndicator() : const Icon(Icons.person, size: 50, color: Colors.white))
                  : null,
              ),
              GestureDetector(
                onTap: () async {
                  if (_isUploadingPhoto) return;
                  final messenger = ScaffoldMessenger.of(context);
                  setState(() => _isUploadingPhoto = true);
                  try {
                    final url = await cloudinary.uploadImage();
                    if (url != null && user != null) {
                      await FirebaseService().updateUserProfile(user.uid, {'photoUrl': url});
                      messenger.showSnackBar(const SnackBar(content: Text('Photo de profil mise à jour')));
                    }
                  } finally {
                    if (mounted) setState(() => _isUploadingPhoto = false);
                  }
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            profile['artistName'] ?? 'Artiste',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            profile['butodraId'] ?? 'ID BUTODRA Non configuré',
            style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditProfileScreen(currentProfile: profile)),
              );
            },
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('MODIFIER LE PROFIL'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
              side: BorderSide(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentHistory(String uid, FirebaseService service) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.getUserPayments(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text("Aucun historique de paiement.", style: TextStyle(color: Colors.grey, fontSize: 12)),
          );
        }
        return Column(
          children: snapshot.data!.map((payment) => ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: Text('${payment['amount']} ${payment['currency']}'),
            subtitle: Text('Via ${payment['provider']} - ${payment['createdAt'].toString().split('T')[0]}'),
            trailing: const Text('SUCCÈS', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
          )).toList(),
        );
      },
    );
  }

  Widget _buildTrendChartSection(BuildContext context, MonitoringProvider provider) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: provider.chartSpots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard(BuildContext context, MonitoringProvider provider) {
    final isPro = provider.isPro;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withValues(alpha: 0.7)]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isPro ? 'Pack Pro Actif' : 'Mode Gratuit', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                Text(isPro ? 'Accès illimité aux rapports' : 'Passez en PRO pour certifier vos œuvres', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (isPro) {
                Navigator.pop(context);
                provider.setTabIndex(1);
              } else {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentScreen()));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Theme.of(context).colorScheme.primary),
            child: Text(isPro ? 'AUDITER' : 'UPGRADE'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context, MonitoringProvider provider) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.music_note),
          title: const Text('Mes Œuvres Indexées'),
          subtitle: const Text('Gérer votre catalogue'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.pop(context);
            provider.setTabIndex(0); // Retour à l'onglet Indexation
          },
        ),
        ListTile(
          leading: const Icon(Icons.web),
          title: const Text('Gérer les Médias Web'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const WebMediaScreen())),
        ),
        ListTile(
          leading: const Icon(Icons.notifications_active),
          title: const Text('Paramètres des Alertes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationSettingsScreen())),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          onTap: () async {
            await AuthService().signOut();
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}
