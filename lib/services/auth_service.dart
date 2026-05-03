import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream pour écouter l'état de l'utilisateur (connecté ou non)
  Stream<User?> get user => _auth.authStateChanges();

  // Inscription avec Nom d'Artiste
  Future<UserCredential?> signUp(String email, String password, String artistName) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      // Mettre à jour le profil avec le nom de l'artiste
      await credential.user?.updateDisplayName(artistName);
      await credential.user?.reload();
      
      return credential;
    } catch (e) {
      developer.log('Erreur Inscription', error: e);
      return null;
    }
  }

  // Connexion
  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      developer.log('Erreur Connexion', error: e);
      return null;
    }
  }

  // Déconnexion
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Récupérer l'utilisateur actuel
  User? get currentUser => _auth.currentUser;
}
