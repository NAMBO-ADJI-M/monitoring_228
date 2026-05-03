import 'package:firebase_database/firebase_database.dart';
import '../models/detection_model.dart';

class FirebaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final String _detectionsPath = 'detections';
  final String _tracksPath = 'tracks';
  final String _usersPath = 'users';
  final String _paymentsPath = 'payments';
  final String _mediaSelectionsPath = 'user_media_selections';
  final String _webMediaSettingsPath = 'web_media_settings';

  // --- 1. GESTION DU PROFIL ET IDENTITÉ ---

  Stream<Map<String, dynamic>> getUserProfile(String uid) {
    return _db.ref('$_usersPath/$uid/profile').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      return data != null ? Map<String, dynamic>.from(data) : {};
    });
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.ref('$_usersPath/$uid/profile').update(data);
  }

  // --- 2. RÉGLAGES ET SÉCURITÉ ---

  Stream<String> getUserRole(String uid) {
    return _db.ref('$_usersPath/$uid/settings/role').onValue.map((event) {
      return event.snapshot.value as String? ?? 'artist';
    });
  }

  Stream<bool> isUserPro(String uid) {
    return _db.ref('$_usersPath/$uid/settings/isPro').onValue.map((event) {
      return event.snapshot.value == true;
    });
  }

  Future<void> updateNotificationSettings(String uid, Map<String, bool> settings) async {
    await _db.ref('$_usersPath/$uid/settings/notifications').update(settings);
  }

  // --- 3. ABONNEMENT ET PAIEMENTS ---

  Stream<Map<String, dynamic>> getUserSubscription(String uid) {
    return _db.ref('$_usersPath/$uid/subscription').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      return data != null ? Map<String, dynamic>.from(data) : {};
    });
  }

  Stream<List<Map<String, dynamic>>> getUserPayments(String uid) {
    return _db.ref(_paymentsPath).orderByChild('userId').equalTo(uid).onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      return data.entries.map((e) {
        final val = Map<String, dynamic>.from(e.value as Map);
        val['id'] = e.key;
        return val;
      }).toList()..sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
    });
  }

  // --- 4. RÉSUMÉ DES STATISTIQUES ---

  Stream<Map<String, dynamic>> getUserStatsSummary(String uid) {
    return _db.ref('$_usersPath/$uid/stats_summary').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      return data != null ? Map<String, dynamic>.from(data) : {};
    });
  }

  // --- 5. GESTION DES DÉTECTIONS ET TRACKS ---

  Stream<List<DetectionModel>> getDetections(String? userId) {
    Query query = _db.ref(_detectionsPath);
    if (userId != null) {
      query = query.orderByChild('artistId').equalTo(userId);
    }
    return query.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      final list = data.entries.map((entry) {
        final value = Map<String, dynamic>.from(entry.value as Map);
        return DetectionModel(
          artistId: value['artistId'],
          mediaName: value['mediaName'] ?? 'Inconnu',
          artistName: value['artistName'] ?? 'Inconnu',
          songTitle: value['songTitle'] ?? 'Inconnu',
          dateTime: value['dateTime'] ?? DateTime.now().toIso8601String(),
          duration: value['duration'] ?? '0:00',
          audioUrl: value['audioUrl'] ?? '',
        );
      }).toList();
      list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return list;
    });
  }

  Future<void> addDetection(DetectionModel detection) async {
    await _db.ref(_detectionsPath).push().set({
      'artistId': detection.artistId,
      'mediaName': detection.mediaName,
      'artistName': detection.artistName,
      'songTitle': detection.songTitle,
      'dateTime': detection.dateTime,
      'duration': detection.duration,
      'audioUrl': detection.audioUrl,
      'timestamp': ServerValue.timestamp,
    });
  }

  Future<List<DetectionModel>> searchDetections({
    required String userId,
    required String artistName,
    required String songTitle,
  }) async {
    final snapshot = await _db.ref(_detectionsPath).orderByChild('artistId').equalTo(userId).once();
    final data = snapshot.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries.map((entry) {
      final value = Map<String, dynamic>.from(entry.value as Map);
      return DetectionModel(
        artistId: value['artistId'],
        mediaName: value['mediaName'] ?? 'Inconnu',
        artistName: value['artistName'] ?? 'Inconnu',
        songTitle: value['songTitle'] ?? 'Inconnu',
        dateTime: value['dateTime'] ?? '',
        duration: value['duration'] ?? '0:00',
        audioUrl: value['audioUrl'] ?? '',
      );
    }).where((d) => 
      d.artistName.toLowerCase().contains(artistName.toLowerCase()) && 
      d.songTitle.toLowerCase().contains(songTitle.toLowerCase())
    ).toList();
  }

  Stream<List<Map<String, dynamic>>> getTracks(String? userId) {
    Query query = _db.ref(_tracksPath);
    if (userId != null) {
      query = query.orderByChild('artistId').equalTo(userId);
    }
    return query.onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      List<Map<String, dynamic>> tracks = [];
      data.forEach((key, value) {
        tracks.add(Map<String, dynamic>.from(value as Map));
      });
      tracks.sort((a, b) => (b['timestamp'] ?? 0).compareTo(a['timestamp'] ?? 0));
      return tracks;
    });
  }

  Future<void> addTrack(String artistId, String title, String audioUrl) async {
    await _db.ref(_tracksPath).push().set({
      'artistId': artistId,
      'title': title,
      'audioUrl': audioUrl,
      'status': 'pending_fingerprint',
      'timestamp': ServerValue.timestamp,
    });
  }

  // --- 6. GESTION DES SÉLECTIONS MÉDIAS ---
  
  Future<void> saveMediaSelections(String userId, List<String> selectedMediaNames) async {
    await _db.ref('$_mediaSelectionsPath/$userId').set(selectedMediaNames);
  }

  Stream<List<String>> getMediaSelections(String userId) {
    return _db.ref('$_mediaSelectionsPath/$userId').onValue.map((event) {
      final data = event.snapshot.value as List<dynamic>?;
      if (data == null) return [];
      return data.cast<String>();
    });
  }

  Future<void> updateWebMediaSetting(String userId, String platformName, bool isEnabled) async {
    await _db.ref('$_webMediaSettingsPath/$userId').update({
      platformName: isEnabled,
    });
  }

  Stream<Map<String, bool>> getWebMediaSettings(String userId) {
    return _db.ref('$_webMediaSettingsPath/$userId').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return {};
      return Map<String, bool>.from(data);
    });
  }
}
