import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:watchly_app/features/profile/models/user_profile_model.dart';
import 'package:watchly_app/features/shared/presentation/widgets/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 108,
    this.previewBytes,
    this.showStatusBadge = true,
    this.isBusy = false,
  });

  final UserProfileModel profile;
  final double size;
  final Uint8List? previewBytes;
  final bool showStatusBadge;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final badgeSize = size * 0.24;
    final photoUrl = profile.photoUrl.trim();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.037),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF0C6FF), Color(0xFF856BFF), Color(0xFF2DE7F0)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFAB8BFF).withValues(alpha: 0.26),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xFF151127),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: previewBytes != null
                    ? _AvatarImage.memory(
                        previewBytes!,
                        key: const ValueKey('memory'),
                      )
                    : photoUrl.isNotEmpty
                    ? _AvatarImage.network(photoUrl, key: ValueKey(photoUrl))
                    : _AvatarInitials(
                        key: const ValueKey('initials'),
                        initials: profile.initials,
                      ),
              ),
            ),
          ),
        ),
        if (isBusy)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (showStatusBadge)
          Positioned(
            right: size * 0.04,
            bottom: -(size * 0.02),
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: const Color(0xFF16DAE5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.background,
                  width: badgeSize * 0.115,
                ),
              ),
              child: Icon(
                Icons.verified_rounded,
                size: badgeSize * 0.54,
                color: const Color(0xFF07111C),
              ),
            ),
          ),
      ],
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage.memory(this.bytes, {super.key})
    : imageUrl = null,
      isMemory = true;

  const _AvatarImage.network(this.imageUrl, {super.key})
    : bytes = null,
      isMemory = false;

  final Uint8List? bytes;
  final String? imageUrl;
  final bool isMemory;

  @override
  Widget build(BuildContext context) {
    if (isMemory) {
      return Image.memory(
        bytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Colors.white,
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) => const _AvatarInitials(initials: 'WL'),
    );
  }
}

class _AvatarInitials extends StatelessWidget {
  const _AvatarInitials({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.4, -0.5),
          radius: 1.2,
          colors: [Color(0xFF2A2348), Color(0xFF151127)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
