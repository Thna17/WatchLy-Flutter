class UserProfileModel {
  const UserProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.username,
    required this.bio,
    required this.photoUrl,
    required this.photoPublicId,
    required this.photoDeleteToken,
    required this.photoUploadedAtMillis,
  });

  final String uid;
  final String fullName;
  final String email;
  final String username;
  final String bio;
  final String photoUrl;
  final String photoPublicId;
  final String photoDeleteToken;
  final int photoUploadedAtMillis;

  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'WL';
    if (words.length == 1) {
      final word = words.first;
      final end = word.length >= 2 ? 2 : 1;
      return word.substring(0, end).toUpperCase();
    }
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }

  factory UserProfileModel.fromFirestore(Map<String, dynamic> json) {
    return UserProfileModel(
      uid: json['uid'] as String? ?? '',
      fullName: json['fullName'] as String? ?? 'Movie lover',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      photoUrl: json['photoUrl'] as String? ?? '',
      photoPublicId:
          json['photoPublicId'] as String? ??
          json['photoStoragePath'] as String? ??
          '',
      photoDeleteToken: json['photoDeleteToken'] as String? ?? '',
      photoUploadedAtMillis:
          (json['photoUploadedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  UserProfileModel copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? username,
    String? bio,
    String? photoUrl,
    String? photoPublicId,
    String? photoDeleteToken,
    int? photoUploadedAtMillis,
  }) {
    return UserProfileModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPublicId: photoPublicId ?? this.photoPublicId,
      photoDeleteToken: photoDeleteToken ?? this.photoDeleteToken,
      photoUploadedAtMillis:
          photoUploadedAtMillis ?? this.photoUploadedAtMillis,
    );
  }
}
