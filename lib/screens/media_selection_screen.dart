import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../models/media_model.dart';
import '../models/detection_model.dart';
import '../providers/monitoring_provider.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import 'payment_screen.dart';

class MediaSelectionScreen extends StatefulWidget {
  const MediaSelectionScreen({super.key});

  @override
  State<MediaSelectionScreen> createState() => _MediaSelectionScreenState();
}

class _MediaSelectionScreenState extends State<MediaSelectionScreen> {
  final _artistController = TextEditingController();
  final _titleController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();
  
  DateTimeRange? _selectedDateRange;
  List<DetectionModel> _searchResults = [];
  bool _isSearching = false;
  bool _searchPerformed = false;
  String _searchQuery = '';

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: const Color(0xFF006B3F),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDateRange = picked);
    }
  }

  Future<void> _performAudit(List<MediaModel> selectedMedias) async {
    final user = _authService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez vous connecter pour lancer un audit.')),
      );
      return;
    }

    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une œuvre à auditer.')),
      );
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResults = [];
      _searchPerformed = false;
    });

    try {
      final allDetections = await _firebaseService.searchDetections(
        userId: user.uid,
        artistName: _artistController.text.trim(),
        songTitle: _titleController.text.trim(),
      );

      setState(() {
        _searchResults = allDetections.where((d) {
          bool matchesDate = true;
          if (_selectedDateRange != null) {
            final dDate = DateTime.parse(d.dateTime);
            matchesDate = dDate.isAfter(_selectedDateRange!.start.subtract(const Duration(seconds: 1))) && 
                          dDate.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
          }
          
          bool matchesMedia = true;
          if (selectedMedias.isNotEmpty) {
            matchesMedia = selectedMedias.any((m) => m.name == d.mediaName);
          }
          
          return matchesDate && matchesMedia;
        }).toList();
        _searchPerformed = true;
      });

    } catch (e) {
      debugPrint("Erreur Audit: $e");
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _showMediaAuditDetails(String mediaName) {
    final mediaDetections = _searchResults.where((d) => d.mediaName == mediaName).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(mediaName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                        const Text('Preuves de diffusion certifiées', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.green.withValues(alpha: 0.1),
                    child: Text('${mediaDetections.length}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
              const Divider(height: 32),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: mediaDetections.length,
                  itemBuilder: (context, index) {
                    final det = mediaDetections[index];
                    return ListTile(
                      leading: const Icon(Icons.access_time, color: Colors.blue),
                      title: Text(DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(det.dateTime))),
                      subtitle: Text('Durée détectée: ${det.duration}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_circle_fill, color: Colors.red, size: 30),
                        onPressed: () async {
                          if (det.audioUrl.isNotEmpty) {
                            final Uri url = Uri.parse(det.audioUrl);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('FERMER'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MonitoringProvider>(context);
    final user = _authService.currentUser;

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).cardColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('VÉRIFICATION DE DIFFUSION (AUDIT)', 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 12)),
                const SizedBox(height: 16),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _firebaseService.getTracks(user?.uid),
                  builder: (context, snapshot) {
                    final tracks = snapshot.data ?? [];
                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Choisir une œuvre indexée',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.library_music),
                      ),
                      hint: const Text("Sélectionnez un morceau"),
                      items: tracks.map((t) => DropdownMenuItem<String>(
                        value: t['title'],
                        child: Text(t['title'] ?? ''),
                      )).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _titleController.text = val;
                            _artistController.text = user?.displayName ?? 'Artiste';
                          });
                        }
                      },
                    );
                  }
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _selectDateRange(context),
                        icon: const Icon(Icons.calendar_month),
                        label: Text(_selectedDateRange == null 
                          ? 'Période d\'audit' 
                          : '${DateFormat('dd/MM').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM').format(_selectedDateRange!.end)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _performAudit(provider.selectedMedias),
                      icon: const Icon(Icons.search),
                      label: const Text('AUDITER'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006B3F),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (_isSearching)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            )
          else if (_searchResults.isNotEmpty)
            _buildAuditResults(context, provider)
          else if (_searchPerformed)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Text("Aucune diffusion trouvée sur cette période."),
            ),
          _buildMediaSelectionSection(context, provider),
        ],
      ),
    );
  }

  Widget _buildAuditResults(BuildContext context, MonitoringProvider provider) {
    Map<String, int> freq = {};
    for (var res in _searchResults) { freq[res.mediaName] = (freq[res.mediaName] ?? 0) + 1; }

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.withValues(alpha: 0.05),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${_searchResults.length} PASSAGES TROUVÉS', 
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13)),
              ElevatedButton.icon(
                onPressed: () => provider.setTabIndex(3),
                icon: const Icon(Icons.description, size: 16),
                label: const Text('AJOUTER AU DOSSIER', style: TextStyle(fontSize: 11)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...freq.entries.map((e) => Card(
            child: ListTile(
              leading: const Icon(Icons.radio, color: Colors.blue),
              title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              trailing: const Icon(Icons.chevron_right),
              subtitle: Text('${e.value} détections certifiées - Cliquez pour voir'),
              onTap: () => _showMediaAuditDetails(e.key),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMediaSelectionSection(BuildContext context, MonitoringProvider provider) {
    final filteredMedias = provider.medias.where((media) => media.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Filtrer les médias...', 
              prefixIcon: const Icon(Icons.search), 
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
        ),
        ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            ...['Radio FM', 'Télévision'].map((type) => Column(
              children: [
                ListTile(title: Text(type, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
                ...filteredMedias.where((m) => m.type == type).map((m) => CheckboxListTile(
                  title: Text(m.name),
                  value: m.isSelected,
                  activeColor: const Color(0xFF006B3F),
                  onChanged: (v) {
                    if (!provider.isPro && !m.isSelected && provider.selectedMediaCount >= 2) {
                      _showUpgradePrompt(context);
                    } else {
                      provider.toggleMediaSelection(m);
                    }
                  },
                )),
              ],
            )),
          ],
        ),
      ],
    );
  }

  void _showUpgradePrompt(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pack PRO Requis'),
        content: const Text('Passez au Pack PRO pour auditer plus de 2 médias et accéder aux preuves audio.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ANNULER')),
          ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentScreen())), child: const Text('DEVENIR PRO')),
        ],
      ),
    );
  }
}
