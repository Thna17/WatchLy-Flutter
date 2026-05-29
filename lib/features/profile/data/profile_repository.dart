import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:watchly_app/app/services/cloudinary_image_service.dart';
import 'package:watchly_app/features/profile/models/app_theme_preference.dart';
import 'package:watchly_app/features/profile/models/notification_settings_model.dart';
import 'package:watchly_app/features/profile/models/profile_preferences_model.dart';
import 'package:watchly_app/features/profile/models/user_profile_model.dart';

class ProfileRepository {
  ProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    CloudinaryImageService? cloudinaryImageService,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _cloudinaryImageService =
           cloudinaryImageService ?? CloudinaryImageService();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final CloudinaryImageService _cloudinaryImageService;

  User? get _user => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _preferencesDoc(String uid) {
    return _userDoc(uid).collection('preferences').doc('app');
  }

  Stream<UserProfileModel> streamProfile() {
    final user = _user;
    if (user == null) {
      return Stream.value(
        const UserProfileModel(
          uid: '',
          fullName: 'Movie lover',
          email: '',
          username: '@watchly',
          bio: '',
          photoUrl: '',
          photoPublicId: '',
          photoDeleteToken: '',
          photoUploadedAtMillis: 0,
        ),
      );
    }

    return _userDoc(user.uid).snapshots().map((snapshot) {
      final data = snapshot.data() ?? const <String, dynamic>{};
      return UserProfileModel.fromFirestore({
        'uid': user.uid,
        'fullName': (data['fullName'] as String?)?.trim().isNotEmpty == true
            ? data['fullName']
            : (user.displayName?.trim().isNotEmpty == true
                  ? user.displayName
                  : 'Movie lover'),
        'email': (data['email'] as String?)?.trim().isNotEmpty == true
            ? data['email']
            : (user.email ?? ''),
        'username': (data['username'] as String?)?.trim().isNotEmpty == true
            ? data['username']
            : _defaultUsername(
                fullName: data['fullName'] as String? ?? user.displayName,
                email: data['email'] as String? ?? user.email,
              ),
        'bio': data['bio'] as String? ?? '',
        'photoUrl': (data['photoUrl'] as String?)?.trim().isNotEmpty == true
            ? data['photoUrl']
            : (user.photoURL ?? ''),
        'photoPublicId': data['photoPublicId'] as String? ?? '',
        'photoDeleteToken': data['photoDeleteToken'] as String? ?? '',
        'photoUploadedAtMillis':
            (data['photoUploadedAtMillis'] as num?)?.toInt() ?? 0,
      });
    });
  }

  Stream<ProfilePreferencesModel> streamPreferences() {
    final user = _user;
    if (user == null) {
      return Stream.value(
        ProfilePreferencesModel(
          theme: AppThemePreference.obsidian,
          notifications: const NotificationSettingsModel(
            releases: true,
            recommendations: true,
            watchlistReminders: true,
            productNews: false,
          ),
        ),
      );
    }

    return _preferencesDoc(user.uid).snapshots().map((snapshot) {
      return ProfilePreferencesModel.fromFirestore(
        snapshot.data() ?? const <String, dynamic>{},
      );
    });
  }

  Future<void> updateProfile({
    required String fullName,
    required String username,
    required String bio,
  }) async {
    final user = _user;
    if (user == null) throw StateError('User not signed in.');

    final normalizedName = fullName.trim();
    final normalizedUsername = _normalizeUsername(username);

    await _userDoc(user.uid).set({
      'uid': user.uid,
      'fullName': normalizedName,
      'email': user.email ?? '',
      'username': normalizedUsername,
      'bio': bio.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (normalizedName.isNotEmpty && user.displayName != normalizedName) {
      await user.updateDisplayName(normalizedName);
    }
  }

  Future<void> updateNotificationSettings(
    NotificationSettingsModel settings,
  ) async {
    final user = _user;
    if (user == null) throw StateError('User not signed in.');

    await _preferencesDoc(user.uid).set({
      'notifications': settings.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateTheme(AppThemePreference theme) async {
    final user = _user;
    if (user == null) throw StateError('User not signed in.');

    await _preferencesDoc(user.uid).set({
      'theme': theme.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> uploadProfilePhoto({
    required Uint8List imageBytes,
    String previousDeleteToken = '',
    int previousUploadedAtMillis = 0,
  }) async {
    final user = _user;
    if (user == null) throw StateError('User not signed in.');

    final upload = await _cloudinaryImageService.uploadProfileImage(
      uid: user.uid,
      imageBytes: imageBytes,
    );

    await _userDoc(user.uid).set({
      'photoUrl': upload.secureUrl,
      'photoPublicId': upload.publicId,
      'photoDeleteToken': upload.deleteToken,
      'photoUploadedAtMillis': upload.uploadedAtMillis,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (user.photoURL != upload.secureUrl) {
      await user.updatePhotoURL(upload.secureUrl);
    }

    await _tryDeletePreviousCloudinaryAsset(
      deleteToken: previousDeleteToken,
      uploadedAtMillis: previousUploadedAtMillis,
    );
  }

  Future<void> removeProfilePhoto({
    String previousDeleteToken = '',
    int previousUploadedAtMillis = 0,
  }) async {
    final user = _user;
    if (user == null) throw StateError('User not signed in.');

    await _userDoc(user.uid).set({
      'photoUrl': '',
      'photoPublicId': '',
      'photoDeleteToken': '',
      'photoUploadedAtMillis': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if ((user.photoURL ?? '').isNotEmpty) {
      await user.updatePhotoURL(null);
    }

    await _tryDeletePreviousCloudinaryAsset(
      deleteToken: previousDeleteToken,
      uploadedAtMillis: previousUploadedAtMillis,
    );
  }

  Future<void> _tryDeletePreviousCloudinaryAsset({
    required String deleteToken,
    required int uploadedAtMillis,
  }) async {
    if (deleteToken.trim().isEmpty || uploadedAtMillis <= 0) return;

    final uploadedAt = DateTime.fromMillisecondsSinceEpoch(uploadedAtMillis);
    final age = DateTime.now().difference(uploadedAt);
    if (age > const Duration(minutes: 10)) return;

    try {
      await _cloudinaryImageService.deleteByToken(deleteToken);
    } catch (_) {
      // Best effort only. Token deletes expire after 10 minutes.
    }
  }

  String _defaultUsername({String? fullName, String? email}) {
    final source = (fullName?.trim().isNotEmpty ?? false)
        ? fullName!
        : (email ?? 'watchly');
    final cleaned = source
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return '@${cleaned.isEmpty ? 'watchly_user' : cleaned}';
  }

  String _normalizeUsername(String value) {
    final cleaned = value
        .trim()
        .toLowerCase()
        .replaceAll('@', '')
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return '@${cleaned.isEmpty ? 'watchly_user' : cleaned}';
  }
}
