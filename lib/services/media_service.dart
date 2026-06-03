import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../models/models.dart';

class MediaService {
  static final MediaService _instance = MediaService._internal();
  final ImagePicker _imagePicker = ImagePicker();

  MediaService._internal();

  factory MediaService() {
    return _instance;
  }

  Future<MediaFile?> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        return MediaFile.fromFile(File(image.path));
      }
    } catch (e) {
      print('Error picking image: $e');
    }
    return null;
  }

  Future<MediaFile?> pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );
      if (video != null) {
        return MediaFile.fromFile(File(video.path));
      }
    } catch (e) {
      print('Error picking video: $e');
    }
    return null;
  }

  Future<MediaFile?> pickAnyFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: false,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        return MediaFile.fromFile(file);
      }
    } catch (e) {
      print('Error picking file: $e');
    }
    return null;
  }

  bool isImageFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
  }

  bool isVideoFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(ext);
  }
}