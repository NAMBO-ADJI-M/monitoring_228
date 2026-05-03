import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushEnabled = true;
  bool _emailEnabled = false;
  bool _soundEnabled = true;
  bool _proAlertsOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres des Alertes'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'CANAUX DE NOTIFICATION',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          SwitchListTile(
            title: const Text('Notifications Push'),
            subtitle: const Text('Recevoir une alerte lors d\'une diffusion en direct'),
            value: _pushEnabled,
            onChanged: (val) => setState(() => _pushEnabled = val),
            secondary: const Icon(Icons.notifications_active),
          ),
          SwitchListTile(
            title: const Text('Rapports par Email'),
            subtitle: const Text('Recevoir un résumé hebdomadaire'),
            value: _emailEnabled,
            onChanged: (val) => setState(() => _emailEnabled = val),
            secondary: const Icon(Icons.email),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'PRÉFÉRENCES',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          SwitchListTile(
            title: const Text('Alertes Sonores'),
            value: _soundEnabled,
            onChanged: (val) => setState(() => _soundEnabled = val),
            secondary: const Icon(Icons.volume_up),
          ),
          SwitchListTile(
            title: const Text('Alertes PRO uniquement'),
            subtitle: const Text('Filtrer les notifications mineures'),
            value: _proAlertsOnly,
            onChanged: (val) => setState(() => _proAlertsOnly = val),
            secondary: const Icon(Icons.verified_user),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Paramètres enregistrés avec succès !')),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('ENREGISTRER'),
            ),
          ),
        ],
      ),
    );
  }
}
