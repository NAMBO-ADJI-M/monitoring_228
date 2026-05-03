import 'dart:developer' as developer;
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class CloudinaryService {
  final cloudinary = CloudinaryPublic(
    'dj3rpgcih', 
    'monitoring228_preset', 
    cache: false,
  );

  final ImagePicker _picker = ImagePicker();

  // Upload d'image (Profil compressé)
  Future<String?> uploadImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800, // Réduit la résolution si trop grande
        imageQuality: 85, // Compresse à 85% pour économiser la data
      );
      
      if (image == null) return null;

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(image.path, folder: 'profile_photos'),
      );
      return response.secureUrl;
    } catch (e) {
      developer.log('Erreur Cloudinary Image', error: e);
      return null;
    }
  }

  // Upload Audio (Morceaux pour fingerprinting)
  Future<String?> uploadAudio() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.single.path == null) return null;

      // Note technique : Pour une compression MP3 réelle avant upload, 
      // il faudrait intégrer ffmpeg_kit_flutter, ce qui alourdit l'app de 50Mo.
      // Ici nous forçons le type de ressource pour Cloudinary.

      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          result.files.single.path!, 
          folder: 'tracks',
          resourceType: CloudinaryResourceType.Auto,
        ),
      );

      return response.secureUrl;
    } catch (e) {
      developer.log('Erreur Cloudinary Audio', error: e);
      return null;
    }
  }
}
