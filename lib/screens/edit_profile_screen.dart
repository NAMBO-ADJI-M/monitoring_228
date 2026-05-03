import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> currentProfile;
  const EditProfileScreen({super.key, required this.currentProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firebaseService = FirebaseService();
  final _authService = AuthService();

  late TextEditingController _artistNameController;
  late TextEditingController _realNameController;
  late TextEditingController _butodraIdController;
  late TextEditingController _bioController;
  String? _selectedCategory;

  final List<String> _categories = [
    'Auteur',
    'Compositeur',
    'Interprète',
    'Arrangeur',
    'Producteur',
    'Auteur-Compositeur'
  ];

  @override
  void initState() {
    super.initState();
    _artistNameController = TextEditingController(text: widget.currentProfile['artistName'] ?? '');
    _realNameController = TextEditingController(text: widget.currentProfile['realName'] ?? '');
    _butodraIdController = TextEditingController(text: widget.currentProfile['butodraId'] ?? '');
    _bioController = TextEditingController(text: widget.currentProfile['bio'] ?? '');
    _selectedCategory = widget.currentProfile['category'];
  }

  @override
  void dispose() {
    _artistNameController.dispose();
    _realNameController.dispose();
    _butodraIdController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = _authService.currentUser;
      if (user == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        await _firebaseService.updateUserProfile(user.uid, {
          'artistName': _artistNameController.text.trim(),
          'realName': _realNameController.text.trim(),
          'butodraId': _butodraIdController.text.trim(),
          'category': _selectedCategory,
          'bio': _bioController.text.trim(),
        });

        if (mounted) {
          Navigator.pop(context); // Fermer le loader
          Navigator.pop(context); // Retourner au profil
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profil mis à jour avec succès !'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier mon Profil'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _artistNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de Scène',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => v!.isEmpty ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _realNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom Civil Complet',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _butodraIdController,
                decoration: const InputDecoration(
                  labelText: 'Numéro de Carte BUTODRA',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_ind),
                  hintText: 'BT-XXXX-XXXX',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory, // Correction : 'value' remplacé par 'initialValue'
                decoration: const InputDecoration(
                  labelText: 'Catégorie d\'ayant-droit',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mini Bio',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006B3F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('ENREGISTRER LES MODIFICATIONS', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
