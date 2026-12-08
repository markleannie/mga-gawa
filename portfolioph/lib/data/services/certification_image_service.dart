import 'package:image_picker/image_picker.dart';
import 'package:portfolioph/core/constants/app_constants.dart';
import 'asset_storage_service.dart';

class CertificationImageService {
  final ImagePicker _picker;
  final AssetStorageService storage;
  CertificationImageService({
    ImagePicker? imagePicker,
    AssetStorageService? storage,
  }) : _picker = imagePicker ?? ImagePicker(),
       storage = storage ?? AssetStorageService();
  Future<String?> pickAndStoreImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
      maxHeight: 1600,
    );
    if (file == null) {
      return null;
    }
    return storage.store(
      file,
      category: 'certifications',
      maxBytes: AppConstants.maxCertificateImageBytes,
    );
  }

  Future<void> deleteImage(String imagePath) =>
      storage.deleteManaged(imagePath, category: 'certifications');
}
