import 'package:watchly_app/features/profile/models/app_theme_preference.dart';
import 'package:watchly_app/features/profile/models/notification_settings_model.dart';

class ProfilePreferencesModel {
  const ProfilePreferencesModel({
    required this.theme,
    required this.notifications,
  });

  final AppThemePreference theme;
  final NotificationSettingsModel notifications;

  factory ProfilePreferencesModel.fromFirestore(Map<String, dynamic> json) {
    return ProfilePreferencesModel(
      theme: AppThemePreference.fromStorage(json['theme'] as String?),
      notifications: NotificationSettingsModel.fromFirestore(
        json['notifications'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {'theme': theme.name, 'notifications': notifications.toFirestore()};
  }

  ProfilePreferencesModel copyWith({
    AppThemePreference? theme,
    NotificationSettingsModel? notifications,
  }) {
    return ProfilePreferencesModel(
      theme: theme ?? this.theme,
      notifications: notifications ?? this.notifications,
    );
  }
}
