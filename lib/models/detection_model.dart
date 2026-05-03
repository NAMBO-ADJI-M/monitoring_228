class DetectionModel {
  final String? artistId; // Nouvel identifiant pour le filtrage
  final String mediaName;
  final String artistName;
  final String songTitle;
  final String dateTime; // Format ISO pour le tri/filtrage
  final String duration;
  final String audioUrl;
  final bool isVerified;

  DetectionModel({
    this.artistId,
    required this.mediaName,
    required this.artistName,
    required this.songTitle,
    required this.dateTime,
    required this.duration,
    required this.audioUrl,
    this.isVerified = true,
  });
}
