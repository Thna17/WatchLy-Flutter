import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:watchly_app/app/config/cloudinary_config.dart';

class CloudinaryImageService {
  CloudinaryImageService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<CloudinaryUploadResult> uploadProfileImage({
    required String uid,
    required Uint8List imageBytes,
  }) async {
    _assertConfigured();

    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse(
              'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
            ),
          )
          ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
          ..fields['folder'] = 'watchly/users/$uid/profile'
          ..fields['tags'] = 'watchly,profile_avatar,user_$uid'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              imageBytes,
              filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
            ),
          );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final body = (jsonDecode(response.body) as Map<String, dynamic>? ?? {});

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = body['error'] is Map<String, dynamic>
          ? (body['error'] as Map<String, dynamic>)['message'] as String?
          : null;
      throw CloudinaryUploadException(
        message ?? 'Cloudinary upload failed with ${response.statusCode}.',
      );
    }

    return CloudinaryUploadResult(
      secureUrl: body['secure_url'] as String? ?? '',
      publicId: body['public_id'] as String? ?? '',
      deleteToken: body['delete_token'] as String? ?? '',
      uploadedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> deleteByToken(String deleteToken) async {
    _assertConfigured();
    if (deleteToken.trim().isEmpty) return;

    final response = await _client.post(
      Uri.parse(
        'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/delete_by_token',
      ),
      body: {'token': deleteToken},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CloudinaryUploadException('Cloudinary token delete failed.');
    }
  }

  void _assertConfigured() {
    if (!CloudinaryConfig.isConfigured) {
      throw const CloudinaryUploadException(
        'Missing Cloudinary config. Set CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET with --dart-define.',
      );
    }
  }
}

class CloudinaryUploadResult {
  const CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
    required this.deleteToken,
    required this.uploadedAtMillis,
  });

  final String secureUrl;
  final String publicId;
  final String deleteToken;
  final int uploadedAtMillis;
}

class CloudinaryUploadException implements Exception {
  const CloudinaryUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}
