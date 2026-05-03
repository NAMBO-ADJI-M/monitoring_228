import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import '../providers/monitoring_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _cloudinaryService = CloudinaryService();
  final _firebaseService = FirebaseService();
  final _authService = AuthService();
  
  bool _isUploading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    final user = _authService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez vous connecter pour uploader un morceau.')),
      );
      return;
    }

    String? title = await _showTitleDialog();
    if (title == null || title.isEmpty) return;

    setState(() => _isUploading = true);

    try {
      final url = await _cloudinaryService.uploadAudio();
      if (url != null) {
        await _firebaseService.addTrack(user.uid, title, url);
        if (mounted) {
          _showSuccessDialog(title);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'upload.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showSuccessDialog(String title) {
    final provider = Provider.of<MonitoringProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Morceau Indexé !'),
        content: Text('Votre titre "$title" a été envoyé avec succès.\nVoulez-vous vérifier ses diffusions radio maintenant ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('PLUS TARD'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.setTabIndex(1); // Téléporte l'utilisateur vers l'onglet Audit
            },
            child: const Text('AUDITER MAINTENANT'),
          ),
        ],
      ),
    );
  }

  Future<String?> _showTitleDialog() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Titre de l\'œuvre'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Entrez le titre du morceau"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ANNULER')),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('VALIDER')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rechercher votre œuvre',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Entrez le titre pour filtrer votre catalogue indexé.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {}); // Rafraîchit l'affichage pour appliquer le filtre
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un titre...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty 
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Center(child: Text("OU")),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: _isUploading 
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _handleUpload,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.cloud_upload),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Générer l\'empreinte (Upload MP3)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const Text(
            'Mon catalogue indexé',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _firebaseService.getTracks(user?.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      "Aucune œuvre indexée pour le moment.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                );
              }

              // LOGIQUE DE FILTRAGE EN TEMPS RÉEL
              final query = _searchController.text.toLowerCase();
              final tracks = snapshot.data!.where((track) {
                final title = (track['title'] ?? '').toString().toLowerCase();
                return title.contains(query);
              }).toList();

              if (tracks.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      "Aucun morceau ne correspond à votre recherche.",
                      style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                    ),
                  ),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tracks.length,
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.music_note),
                      ),
                      title: Text(
                        track['title'] ?? 'Sans titre',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        track['status'] == 'pending_fingerprint' 
                            ? 'En cours d\'analyse...' 
                            : 'Indexé avec succès',
                        style: TextStyle(
                          color: track['status'] == 'pending_fingerprint' 
                              ? Colors.orange 
                              : Colors.green,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Icon(
                        track['status'] == 'pending_fingerprint' 
                            ? Icons.hourglass_empty 
                            : Icons.check_circle,
                        color: track['status'] == 'pending_fingerprint' 
                            ? Colors.orange 
                            : Colors.green,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
