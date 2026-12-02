import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../features/auth/providers/auth_provider.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return StorageService(client);
});

class StorageService {
  final SupabaseClient _client;
  StorageService(this._client);

  /// Uploads an image file to the specified Supabase storage bucket
  /// and returns the public CDN URL.
  Future<String?> uploadImage({
    required File file,
    required String bucket,
    String? folder,
  }) async {
    try {
      final ext = file.path.split('.').last.toLowerCase();
      final validExt = (ext == 'png' || ext == 'webp' || ext == 'gif') ? ext : 'jpg';
      final fileName = '${folder != null ? '$folder/' : ''}${const Uuid().v4()}.$validExt';
      
      final bytes = await file.readAsBytes();

      await _client.storage.from(bucket).uploadBinary(
            fileName,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$validExt',
              upsert: true,
            ),
          );

      final publicUrl = _client.storage.from(bucket).getPublicUrl(fileName);
      debugPrint('StorageService: Uploaded successfully -> $publicUrl');
      return publicUrl;
    } catch (e) {
      debugPrint('StorageService upload error: $e');
      return null;
    }
  }
}
