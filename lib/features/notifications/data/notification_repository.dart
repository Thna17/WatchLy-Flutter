import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/notifications/models/app_notification.dart';
import 'package:watchly_app/features/profile/models/notification_settings_model.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  User? get _currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> _preferencesDoc(String uid) {
    return _userDoc(uid).collection('preferences').doc('app');
  }

  CollectionReference<Map<String, dynamic>> _notificationsForUser(String uid) {
    return _userDoc(uid).collection('notifications');
  }

  Stream<List<AppNotification>> streamNotifications() {
    final user = _currentUser;
    if (user == null) return Stream.value(const []);

    return _notificationsForUser(
      user.uid,
    ).orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AppNotification.fromFirestore(doc.id, doc.data()))
          .toList();
    });
  }

  Stream<int> streamUnreadCount() {
    return streamNotifications().map(
      (items) => items.where((item) => item.isUnread).length,
    );
  }

  Future<void> ensureDefaultNotifications() async {
    final user = _currentUser;
    if (user == null) return;

    await _firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(_userDoc(user.uid));
      if ((userSnapshot.data()?['notificationSeededAt']) != null) return;

      final notifications = _notificationsForUser(user.uid);
      final now = FieldValue.serverTimestamp();

      transaction.set(_userDoc(user.uid), {
        'notificationSeededAt': now,
      }, SetOptions(merge: true));

      transaction.set(notifications.doc('welcome'), {
        'type': AppNotificationType.account.name,
        'title': 'Welcome to Watchly',
        'body':
            'Your notification center is live. Track updates, reminders, and account signals in one place.',
        'imageUrl': '',
        'targetRoute': AppRoutes.profile,
        'targetMovieId': null,
        'createdAt': now,
        'readAt': null,
      }, SetOptions(merge: true));

      transaction.set(notifications.doc('tune_preferences'), {
        'type': AppNotificationType.product.name,
        'title': 'Tune your notification mix',
        'body':
            'Open preferences any time to control release alerts, recommendation prompts, and watchlist reminders.',
        'imageUrl': '',
        'targetRoute': AppRoutes.notificationSettings,
        'targetMovieId': null,
        'createdAt': now,
        'readAt': null,
      }, SetOptions(merge: true));
    });
  }

  Future<void> createNotification({
    required AppNotificationType type,
    required String title,
    required String body,
    String imageUrl = '',
    String targetRoute = AppRoutes.notifications,
    int? targetMovieId,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final allowed = await _isTypeEnabled(user.uid, type);
    if (!allowed) return;

    await _notificationsForUser(user.uid).add({
      'type': type.name,
      'title': title.trim(),
      'body': body.trim(),
      'imageUrl': imageUrl.trim(),
      'targetRoute': targetRoute,
      'targetMovieId': targetMovieId,
      'createdAt': FieldValue.serverTimestamp(),
      'readAt': null,
    });
  }

  Future<void> markAsRead(String notificationId) async {
    final user = _currentUser;
    if (user == null) return;

    await _notificationsForUser(user.uid).doc(notificationId).set({
      'readAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> markAllAsRead() async {
    final user = _currentUser;
    if (user == null) return;

    final unreadSnapshot = await _notificationsForUser(
      user.uid,
    ).where('readAt', isNull: true).get();

    if (unreadSnapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in unreadSnapshot.docs) {
      batch.set(doc.reference, {
        'readAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<bool> _isTypeEnabled(String uid, AppNotificationType type) async {
    if (type == AppNotificationType.account) return true;

    final snapshot = await _preferencesDoc(uid).get();
    final settings = NotificationSettingsModel.fromFirestore(
      (snapshot.data()?['notifications'] as Map<String, dynamic>?) ?? const {},
    );

    switch (type) {
      case AppNotificationType.watchlist:
        return settings.watchlistReminders;
      case AppNotificationType.recommendation:
        return settings.recommendations;
      case AppNotificationType.product:
        return settings.productNews;
      case AppNotificationType.release:
        return settings.releases;
      case AppNotificationType.account:
        return true;
    }
  }
}
