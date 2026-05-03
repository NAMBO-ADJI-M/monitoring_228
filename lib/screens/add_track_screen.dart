import 'package:flutter/material.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';

class AddTrackScreen extends StatefulWidget {
  const AddTrackScreen({super.key});

  @override
  State<AddTrackScreen> createState() => _AddTrackScreenState();
}

class _AddTrackScreenState extends State<AddTrackScreen> {
  final _titleController = TextEditingController();
  final _cloudinaryService = CloudinaryService();
  final _firebaseService = FirebaseService();
  final _authService = AuthService();
  
  String? _audioUrl;
  bool _isUploading = false;
  bool _isSaving = false;

  Future<void> _pickAndUploadAudio() async {
    setState(() => _isUploading = true);
    final url = await _cloudinaryService.uploadAudio();
    setState(() {
      _audioUrl = url;
      _isUploading = false;
    });

    if (url != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fichier audio téléchargé avec succès !'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _saveTrack() async {
    if (_titleController.text.isEmpty || _audioUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un titre et uploader un fichier.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final user = _authService.currentUser;
    if (user != null) {
      await _firebaseService.addTrack(user.uid, _titleController.text.trim(), _audioUrl!);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Morceau envoyé pour indexation !'), backgroundColor: Colors.blue),
        );
      }
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Indexation de Morceau')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Ajouter une œuvre à la bibliothèque',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Le morceau sera analysé pour générer son empreinte acoustique certifiée.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Titre du morceau',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.music_note),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_isUploading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: _pickAndUploadAudio,
                        icon: Icon(_audioUrl == null ? Icons.upload_file : Icons.check_circle),
                        label: Text(_audioUrl == null ? 'CHOISIR LE FICHIER AUDIO' : 'AUDIO TÉLÉCHARGÉ'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _audioUrl == null ? Colors.blue : Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    const SizedBox(height: 32), // Remplacement du Spacer
                    if (_isSaving)
                      const Center(child: CircularProgressIndicator())
                    else
                      ElevatedButton(
                        onPressed: _saveTrack,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006B3F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(20),
                        ),
                        child: const Text('VALIDER L\'INDEXATION', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }
}
