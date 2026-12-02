import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final profileAvatarProvider =
    StateNotifierProvider<ProfileAvatarNotifier, String?>((ref) {
  return ProfileAvatarNotifier();
});

class ProfileAvatarNotifier extends StateNotifier<String?> {
  ProfileAvatarNotifier() : super(null);

  final ImagePicker _picker = ImagePicker();

  Future<bool> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (image != null) {
        state = image.path;
        return true;
      }
    } catch (e) {
      debugPrint('Gallery picker note: $e');
    }
    return false;
  }

  Future<bool> pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (image != null) {
        state = image.path;
        return true;
      }
    } catch (e) {
      debugPrint('Camera picker note: $e');
    }
    return false;
  }

  void setAvatarUrl(String url) {
    state = url;
  }

  void removeAvatar() {
    state = null;
  }
}
