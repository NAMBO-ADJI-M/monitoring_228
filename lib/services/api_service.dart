import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/detection_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.monitoring228.tg/v1';

  Future<List<DetectionModel>> fetchLatestDetections(String artistId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/detections?artistId=$artistId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((item) => DetectionModel(
          mediaName: item['media_name'] ?? 'Inconnu',
          artistName: item['artist_name'] ?? 'Inconnu',
          songTitle: item['song_title'] ?? 'Inconnu',
          dateTime: item['date_time'] ?? '',
          duration: item['duration'] ?? '',
          audioUrl: item['audio_url'] ?? '',
        )).toList();
      } else {
        throw HttpException('Erreur serveur (${response.statusCode})');
      }
    } on SocketException {
      throw const SocketException('Pas de connexion internet');
    } on http.ClientException {
      throw Exception('Erreur de connexion au service');
    } catch (e) {
      throw Exception('Une erreur inattendue est survenue : $e');
    }
  }

  Future<Map<String, dynamic>> getArtistStats(String artistId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stats/$artistId'))
          .timeout(const Duration(seconds: 10));
          
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw HttpException('Erreur serveur (${response.statusCode})');
      }
    } on SocketException {
      throw const SocketException('Pas de connexion internet');
    } catch (e) {
      throw Exception('Impossible de récupérer les statistiques');
    }
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);
  @override
  String toString() => message;
}
