import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/media_model.dart';
import '../models/detection_model.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';

class MonitoringProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();
  
  List<MediaModel> _medias = [];
  List<DetectionModel> _detections = [];
  bool _isLoading = true;
  bool _isPro = false;
  int _currentTabIndex = 0; 
  String? _profileImageUrl;
  
  StreamSubscription? _proSubscription;
  StreamSubscription? _detectionsSubscription;
  StreamSubscription? _mediaSelectionsSubscription;

  Function(String title, String body)? onNewDetection;

  MonitoringProvider() {
    _init();
  }

  Future<void> _init() async {
    await loadMedias(); 
    _listenToUserChanges();
  }

  // NAVIGATION : Changer d'onglet de n'importe où
  int get currentTabIndex => _currentTabIndex;
  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // NOUVEAU : Sélection contextuelle par ville/région
  Future<void> selectMediasByRegion(String region) async {
    final user = _authService.currentUser;
    
    // On réinitialise pour un audit précis sur la zone cliquée
    for (var m in _medias) {
      m.isSelected = false;
    }

    // On sélectionne les médias dont le nom contient la ville (ex: Lomé, Kara...)
    for (var m in _medias) {
      if (m.name.toLowerCase().contains(region.toLowerCase())) {
        m.isSelected = true;
      }
    }

    if (user != null) {
      await _syncSelectionsToFirebase(user.uid);
    }
    notifyListeners();
  }

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  bool get isLoading => _isLoading;
  bool get isPro => _isPro;
  List<MediaModel> get medias => _medias;
  List<DetectionModel> get detections => _detections;
  String? get profileImageUrl => _profileImageUrl;
  int get selectedMediaCount => _medias.where((m) => m.isSelected).length;
  List<MediaModel> get selectedMedias => _medias.where((m) => m.isSelected).toList();

  void _listenToUserChanges() {
    _authService.user.listen((user) {
      _proSubscription?.cancel();
      _detectionsSubscription?.cancel();
      _mediaSelectionsSubscription?.cancel();
      
      if (user != null) {
        _proSubscription = _firebaseService.isUserPro(user.uid).listen((proStatus) {
          _isPro = proStatus;
          notifyListeners();
        });
        
        _detectionsSubscription = _firebaseService.getDetections(user.uid).listen((newDetections) {
          if (newDetections.length > _detections.length && _detections.isNotEmpty) {
            final latest = newDetections.first;
            onNewDetection?.call(
              "NOUVELLE DIFFUSION !",
              "Votre morceau '${latest.songTitle}' est sur ${latest.mediaName} !"
            );
          }
          _detections = newDetections;
          notifyListeners();
        });

        _mediaSelectionsSubscription = _firebaseService.getMediaSelections(user.uid).listen((selectedNames) {
          for (var media in _medias) {
            media.isSelected = selectedNames.contains(media.name);
          }
          notifyListeners();
        });
      } else {
        _isPro = false;
        _detections = [];
        for (var media in _medias) {
          media.isSelected = false;
        }
        notifyListeners();
      }
    });
  }

  void setProfileImage(String url) {
    _profileImageUrl = url;
    notifyListeners();
  }

  Future<void> loadMedias() async {
    _isLoading = true;
    notifyListeners();
    _medias = await _dbService.getMedias();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleAllMedias(String type, bool selectAll) async {
    if (!isPro && selectAll) return;
    final user = _authService.currentUser;
    for (var media in _medias.where((m) => m.type == type)) {
      media.isSelected = selectAll;
    }
    if (user != null) {
      await _syncSelectionsToFirebase(user.uid);
    }
    notifyListeners();
  }

  Future<void> toggleMediaSelection(MediaModel media) async {
    if (!isPro && !media.isSelected && selectedMediaCount >= 2) return;
    media.isSelected = !media.isSelected;
    final user = _authService.currentUser;
    if (user != null) {
      await _syncSelectionsToFirebase(user.uid);
    }
    notifyListeners();
  }

  Future<void> _syncSelectionsToFirebase(String userId) async {
    final selectedNames = _medias.where((m) => m.isSelected).map((m) => m.name).toList();
    await _firebaseService.saveMediaSelections(userId, selectedNames);
  }

  List<FlSpot> get chartSpots {
    if (_detections.isEmpty) return [const FlSpot(0, 0)];
    Map<int, int> countsByDay = {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
    for (var i = 0; i < _detections.length; i++) {
      int dayIndex = i % 7; 
      countsByDay[dayIndex] = (countsByDay[dayIndex] ?? 0) + 1;
    }
    return List.generate(7, (index) {
      return FlSpot(index.toDouble(), countsByDay[index]!.toDouble());
    });
  }

  Future<String> addSampleDetection() async {
    if (!await hasInternet()) return "Pas de connexion internet";
    final user = _authService.currentUser;
    if (user == null) return "Utilisateur non connecté";
    await _firebaseService.addDetection(
      DetectionModel(
        artistId: user.uid,
        mediaName: 'Radio Lomé',
        artistName: user.displayName ?? 'Artiste Togo',
        songTitle: 'Morceau Test',
        dateTime: DateTime.now().toIso8601String(),
        duration: '03:45',
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      ),
    );
    return "Détection simulée avec succès";
  }

  @override
  void dispose() {
    _proSubscription?.cancel();
    _detectionsSubscription?.cancel();
    _mediaSelectionsSubscription?.cancel();
    super.dispose();
  }

  int get totalDetections => _detections.length;
  String get estimatedRights => '${_detections.length * 500} F';
}
