class NotificationSettingsModel {
  const NotificationSettingsModel({
    required this.releases,
    required this.recommendations,
    required this.watchlistReminders,
    required this.productNews,
  });

  final bool releases;
  final bool recommendations;
  final bool watchlistReminders;
  final bool productNews;

  factory NotificationSettingsModel.fromFirestore(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      releases: json['releases'] as bool? ?? true,
      recommendations: json['recommendations'] as bool? ?? true,
      watchlistReminders: json['watchlistReminders'] as bool? ?? true,
      productNews: json['productNews'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'releases': releases,
      'recommendations': recommendations,
      'watchlistReminders': watchlistReminders,
      'productNews': productNews,
    };
  }

  NotificationSettingsModel copyWith({
    bool? releases,
    bool? recommendations,
    bool? watchlistReminders,
    bool? productNews,
  }) {
    return NotificationSettingsModel(
      releases: releases ?? this.releases,
      recommendations: recommendations ?? this.recommendations,
      watchlistReminders: watchlistReminders ?? this.watchlistReminders,
      productNews: productNews ?? this.productNews,
    );
  }
}
