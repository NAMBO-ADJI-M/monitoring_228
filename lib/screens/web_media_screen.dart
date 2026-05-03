import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import '../providers/monitoring_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import 'payment_screen.dart';

class WebMediaScreen extends StatefulWidget {
  const WebMediaScreen({super.key});

  @override
  State<WebMediaScreen> createState() => _WebMediaScreenState();
}

class _WebMediaScreenState extends State<WebMediaScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();

  final Map<String, bool> _defaultStates = {
    'Spotify': true,
    'Apple Music': false,
    'Deezer': true,
    'YouTube Content ID': true,
    'TikTok Music': false,
    'Instagram Reels': true,
    'Lomé Mix Radio': false,
    'Radio Maria Togo': false,
  };

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final provider = Provider.of<MonitoringProvider>(context);

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Veuillez vous connecter.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gérer les Médias Web'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: StreamBuilder<Map<String, bool>>(
        stream: _firebaseService.getWebMediaSettings(user.uid),
        builder: (context, snapshot) {
          final Map<String, bool> currentStates = {..._defaultStates};
          if (snapshot.hasData) {
            currentStates.addAll(snapshot.data!);
          }

          int activeCount = currentStates.values.where((v) => v).length;
          int totalCount = currentStates.length;
          int presenceScore = ((activeCount / totalCount) * 100).round();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              StatCard(
                label: 'Couverture du catalogue sur le Web', 
                value: '$presenceScore%', 
                icon: Icons.language, 
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              _buildPlatformSection(
                'Plateformes de Streaming',
                [
                  _WebPlatformData(name: 'Spotify', icon: Icons.library_music),
                  _WebPlatformData(name: 'Apple Music', icon: Icons.music_note),
                  _WebPlatformData(name: 'Deezer', icon: Icons.album),
                ],
                currentStates,
                user.uid,
                provider.isPro,
              ),
              const SizedBox(height: 24),
              _buildPlatformSection(
                'Médias Vidéo & Sociaux',
                [
                  _WebPlatformData(name: 'YouTube Content ID', icon: Icons.play_circle_fill),
                  _WebPlatformData(name: 'TikTok Music', icon: Icons.audiotrack),
                  _WebPlatformData(name: 'Instagram Reels', icon: Icons.camera_alt),
                ],
                currentStates,
                user.uid,
                provider.isPro,
              ),
              const SizedBox(height: 24),
              _buildPlatformSection(
                'Web-Radios Togolaises',
                [
                  _WebPlatformData(name: 'Lomé Mix Radio', icon: Icons.wifi_tethering),
                  _WebPlatformData(name: 'Radio Maria Togo', icon: Icons.radio),
                ],
                currentStates,
                user.uid,
                provider.isPro,
              ),
              const SizedBox(height: 32),
              _buildAuditShortcut(context),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlatformSection(
    String title, 
    List<_WebPlatformData> platforms, 
    Map<String, bool> states,
    String userId,
    bool isPro,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppSectionHeader(
              title: title,
              subtitle: isPro ? 'Gestion de la surveillance active' : 'Passez au Pack PRO pour activer ces canaux',
            ),
            if (isPro)
              TextButton(
                onPressed: () => _toggleAllInSection(platforms, userId, states),
                child: const Text('Tout basculer', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...platforms.map((platform) {
          final bool isConnected = states[platform.name] ?? false;
          
          return Card(
            child: ListTile(
              leading: Icon(
                platform.icon, 
                color: isConnected ? Colors.green : Colors.grey
              ),
              title: Text(platform.name),
              subtitle: Text(isConnected ? 'Monitoring Actif' : 'Désactivé'),
              trailing: Switch(
                value: isConnected,
                activeThumbColor: Theme.of(context).colorScheme.primary,
                onChanged: (bool value) async {
                  if (!isPro && value) {
                    _showUpgradePrompt(context);
                    return;
                  }
                  await _firebaseService.updateWebMediaSetting(userId, platform.name, value);
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _toggleAllInSection(List<_WebPlatformData> platforms, String userId, Map<String, bool> states) async {
    bool currentVal = states[platforms.first.name] ?? false;
    for (var p in platforms) {
      await _firebaseService.updateWebMediaSetting(userId, p.name, !currentVal);
    }
  }

  Widget _buildAuditShortcut(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.analytics_outlined, color: Colors.blue, size: 40),
          const SizedBox(height: 12),
          const Text("Prêt à certifier vos diffusions ?", style: TextStyle(fontWeight: FontWeight.bold)),
          const Text(
            "L'activation de ces médias permet d'enrichir vos rapports de preuves BUTODRA.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("RETOURNER À L'AUDIT"),
          ),
        ],
      ),
    );
  }

  void _showUpgradePrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pack PRO Requis'),
        content: const Text('La surveillance des plateformes Web est une fonctionnalité avancée réservée aux membres PRO.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ANNULER')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentScreen()));
            },
            child: const Text('DEVENIR PRO'),
          ),
        ],
      ),
    );
  }
}

class _WebPlatformData {
  final String name;
  final IconData icon;
  _WebPlatformData({required this.name, required this.icon});
}
