import 'package:image_picker/image_picker.dart';
import 'package:portfolioph/core/constants/app_constants.dart';
import 'asset_storage_service.dart';

class ImageStorageService {
  final ImagePicker _picker;
  final AssetStorageService storage;
  ImageStorageService({ImagePicker? imagePicker, AssetStorageService? storage})
    : _picker = imagePicker ?? ImagePicker(),
      storage = storage ?? AssetStorageService();
  Future<List<String>> pickAndStoreImages({
    required List<String> existingPaths,
    int maxImages = AppConstants.maxProjectImages,
  }) async {
    final slots = maxImages - existingPaths.length;
    if (slots <= 0) {
      return List.unmodifiable(existingPaths);
    }
    final picked = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1600,
      maxHeight: 1600,
      limit: slots,
    );
    final paths = <String>[...existingPaths];
    for (final file in picked.take(slots)) {
      paths.add(
        await storage.store(
          file,
          category: 'projects',
          maxBytes: AppConstants.maxProjectImageBytes,
        ),
      );
    }
    return List.unmodifiable(paths);
  }

  Future<void> deleteImage(String imagePath) =>
      storage.deleteManaged(imagePath, category: 'projects');
}
