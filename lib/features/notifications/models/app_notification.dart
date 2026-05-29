import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:watchly_app/app/router/app_routes.dart';

enum AppNotificationType {
  account,
  watchlist,
  recommendation,
  product,
  release,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.targetRoute,
    required this.targetMovieId,
    required this.createdAt,
    required this.readAt,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String body;
  final String imageUrl;
  final String targetRoute;
  final int? targetMovieId;
  final DateTime? createdAt;
  final DateTime? readAt;

  bool get isUnread => readAt == null;

  factory AppNotification.fromFirestore(String id, Map<String, dynamic> json) {
    return AppNotification(
      id: id,
      type: _parseType(json['type'] as String?),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      targetRoute: json['targetRoute'] as String? ?? AppRoutes.notifications,
      targetMovieId: (json['targetMovieId'] as num?)?.toInt(),
      createdAt: _readTimestamp(json['createdAt']),
      readAt: _readTimestamp(json['readAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.name,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'targetRoute': targetRoute,
      'targetMovieId': targetMovieId,
      'createdAt': createdAt,
      'readAt': readAt,
    };
  }

  static AppNotificationType _parseType(String? value) {
    return AppNotificationType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => AppNotificationType.product,
    );
  }

  static DateTime? _readTimestamp(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
