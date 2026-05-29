import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:watchly_app/app/services/cloudinary_image_service.dart';
import 'package:watchly_app/features/profile/data/profile_repository.dart';
import 'package:watchly_app/features/profile/models/user_profile_model.dart';
import 'package:watchly_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_background_layer.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final ProfileRepository _profileRepository = ProfileRepository();
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _imagePicker = ImagePicker();

  var _isSaving = false;
  var _isUploadingImage = false;
  var _initialized = false;
  Uint8List? _pendingProfileImageBytes;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _isSaving || _isUploadingImage) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _profileRepository.updateProfile(
        fullName: _fullNameController.text,
        username: _usernameController.text,
        bio: _bioController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated.')));
      Navigator.of(context).maybePop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update profile.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickProfilePhoto(UserProfileModel profile) async {
    if (_isUploadingImage) return;

    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 72,
      maxWidth: 960,
      maxHeight: 960,
      requestFullMetadata: false,
    );

    if (pickedFile == null) return;

    final bytes = await pickedFile.readAsBytes();
    if (bytes.isEmpty || !mounted) return;

    setState(() {
      _pendingProfileImageBytes = bytes;
      _isUploadingImage = true;
    });

    try {
      await _profileRepository.uploadProfilePhoto(
        imageBytes: bytes,
        previousDeleteToken: profile.photoDeleteToken,
        previousUploadedAtMillis: profile.photoUploadedAtMillis,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile photo updated.')));
    } on CloudinaryUploadException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload profile photo.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
          _pendingProfileImageBytes = null;
        });
      }
    }
  }

  Future<void> _removeProfilePhoto(UserProfileModel profile) async {
    if (_isUploadingImage) return;

    setState(() => _isUploadingImage = true);
    try {
      await _profileRepository.removeProfilePhoto(
        previousDeleteToken: profile.photoDeleteToken,
        previousUploadedAtMillis: profile.photoUploadedAtMillis,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile photo removed.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove profile photo.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
          _pendingProfileImageBytes = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: AppBackgroundLayer()),
          SafeArea(
            child: StreamBuilder<UserProfileModel>(
              stream: _profileRepository.streamProfile(),
              builder: (context, snapshot) {
                final profile = snapshot.data;
                if (profile == null) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.accent),
                  );
                }

                if (!_initialized) {
                  _fullNameController.text = profile.fullName;
                  _usernameController.text = profile.username;
                  _bioController.text = profile.bio;
                  _initialized = true;
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SettingsHeader(
                          title: 'Account',
                          onBack: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(height: 28),
                        _ProfilePhotoCard(
                          profile: profile,
                          previewBytes: _pendingProfileImageBytes,
                          isUploading: _isUploadingImage,
                          onPickPhoto: () => _pickProfilePhoto(profile),
                          onRemovePhoto: profile.photoUrl.trim().isEmpty
                              ? null
                              : () => _removeProfilePhoto(profile),
                        ),
                        const SizedBox(height: 24),
                        _SettingsField(
                          label: 'Display Name',
                          controller: _fullNameController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter your display name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        _SettingsField(
                          label: 'Username',
                          controller: _usernameController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a username';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        _SettingsField(
                          label: 'Email',
                          controller: TextEditingController(
                            text: profile.email,
                          ),
                          readOnly: true,
                        ),
                        const SizedBox(height: 18),
                        _SettingsField(
                          label: 'Bio',
                          controller: _bioController,
                          minLines: 4,
                          maxLines: 4,
                        ),
                        const SizedBox(height: 26),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account strategy',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Use the display name for personality and the username for a clean social handle. A short bio helps your profile feel intentional instead of generic.',
                                style: TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 14,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: (_isSaving || _isUploadingImage)
                                ? null
                                : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFCCB4FF),
                              foregroundColor: AppColors.secondary,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _isSaving ? 'Saving...' : 'Save Changes',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePhotoCard extends StatelessWidget {
  const _ProfilePhotoCard({
    required this.profile,
    required this.previewBytes,
    required this.isUploading,
    required this.onPickPhoto,
    required this.onRemovePhoto,
  });

  final UserProfileModel profile;
  final Uint8List? previewBytes;
  final bool isUploading;
  final VoidCallback onPickPhoto;
  final VoidCallback? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          ProfileAvatar(
            profile: profile,
            size: 88,
            previewBytes: previewBytes,
            showStatusBadge: false,
            isBusy: isUploading,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile photo',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: isUploading ? null : onPickPhoto,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFCCB4FF),
                        foregroundColor: AppColors.secondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: Icon(
                        isUploading
                            ? Icons.hourglass_top_rounded
                            : Icons.photo_library_outlined,
                        size: 18,
                      ),
                      label: Text(
                        isUploading ? 'Uploading...' : 'Choose photo',
                      ),
                    ),
                    if (onRemovePhoto != null)
                      OutlinedButton.icon(
                        onPressed: isUploading ? null : onRemovePhoto,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Remove'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsField extends StatelessWidget {
  const _SettingsField({
    required this.label,
    required this.controller,
    this.validator,
    this.minLines = 1,
    this.maxLines = 1,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final int minLines;
  final int maxLines;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textLight,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          readOnly: readOnly,
          minLines: minLines,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide(color: AppColors.accent),
            ),
          ),
        ),
      ],
    );
  }
}
