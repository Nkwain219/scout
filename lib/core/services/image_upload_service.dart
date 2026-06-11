import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../errors/failures.dart';

class ImageUploadService {
  final FirebaseStorage _storage;
  final ImagePicker _picker;

  ImageUploadService({
    FirebaseStorage? storage,
    ImagePicker? picker,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _picker = picker ?? ImagePicker();

  /// Pick multiple images from gallery (for properties)
  Future<Either<Failure, List<File>>> pickMultipleImages() async {
    try {
      final pickedFiles = await _picker.pickMultiImage(
        imageQuality: 70, // Optimize image size
        maxWidth: 1920,
        maxHeight: 1080,
      );
      
      if (pickedFiles.isEmpty) return const Right([]);
      
      final files = pickedFiles.map((x) => File(x.path)).toList();
      return Right(files);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to pick images: $e'));
    }
  }

  /// Pick a single image (for ID/Selfie)
  Future<Either<Failure, File?>> pickImage({required ImageSource source}) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile == null) return const Right(null);
      return Right(File(pickedFile.path));
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to pick image: $e'));
    }
  }

  /// Upload an image to Firebase Storage and return the download URL
  /// [path] is the storage path (e.g., 'properties/{propId}/{filename}')
  Future<Either<Failure, String>> uploadImage({
    required File file,
    required String path,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final task = await ref.putFile(file);
      final downloadUrl = await task.ref.getDownloadURL();
      return Right(downloadUrl);
    } catch (e) {
      return Left(StorageFailure(message: 'Failed to upload image: $e'));
    }
  }

  /// Batch upload images for a property
  Future<Either<Failure, List<String>>> uploadPropertyImages({
    required List<File> images,
    required String propertyId,
  }) async {
    try {
      final urls = <String>[];
      for (final image in images) {
        final filename = '${const Uuid().v4()}.jpg';
        final path = 'properties/$propertyId/$filename';
        
        final result = await uploadImage(file: image, path: path);
        if (result.isLeft()) {
          return Left(result.fold((l) => l, (r) => throw Exception('Unreachable')));
        }
        result.fold((l) => null, (url) => urls.add(url));
      }
      return Right(urls);
    } catch (e) {
      return Left(StorageFailure(message: 'Batch upload failed: $e'));
    }
  }
}
