import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/errors/failures.dart';

abstract class CameraDataSource {
  Future<String> takePhoto();
  Future<bool> requestPermission();
}

class CameraDataSourceImpl implements CameraDataSource {
  final ImagePicker imagePicker = ImagePicker();

  @override
  Future<String> takePhoto() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        throw CameraFailure('No image was captured');
      }

      // Get the directory for saving the image
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'delivery_photo_$timestamp.jpg';
      final filePath = '${directory.path}/$fileName';

      // Copy the image to app directory
      final File savedImage = await File(image.path).copy(filePath);

      return savedImage.path;
    } catch (e) {
      if (e is CameraFailure) rethrow;
      throw CameraFailure('Failed to take photo: $e');
    }
  }

  @override
  Future<bool> requestPermission() async {
    // Image picker handles permissions automatically
    // You can add explicit permission handling here if needed
    return true;
  }
}

