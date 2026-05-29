import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:watchly_app/app/router/app_routes.dart';
import 'package:watchly_app/features/notifications/data/notification_repository.dart';
import 'package:watchly_app/features/notifications/models/app_notification.dart';
import 'package:watchly_app/features/watchlist/models/watchlist_entry.dart';

class WatchlistRepository {
  WatchlistRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    NotificationRepository? notificationRepository,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance,
       _notificationRepository =
           notificationRepository ?? NotificationRepository();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final NotificationRepository _notificationRepository;

  User? get _currentUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> _collectionForUser(String userId) {
    return _firestore.collection('users').doc(userId).collection('watchlist');
  }

  Stream<List<WatchlistEntry>> streamEntries() {
    final user = _currentUser;
    if (user == null) return Stream.value(const []);

    return _collectionForUser(
      user.uid,
    ).orderBy('updatedAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => WatchlistEntry.fromFirestore(doc.data()))
          .toList();
    });
  }

  Future<WatchlistEntry?> getEntry(int movieId) async {
    final user = _currentUser;
    if (user == null) return null;

    final snapshot = await _collectionForUser(user.uid).doc('$movieId').get();
    if (!snapshot.exists) return null;
    return WatchlistEntry.fromFirestore(snapshot.data()!);
  }

  Future<void> saveEntry(WatchlistEntry entry) async {
    final user = _currentUser;
    if (user == null) throw StateError('User not signed in.');

    final document = _collectionForUser(user.uid).doc('${entry.movieId}');
    final existingSnapshot = await document.get();
    final previousEntry = existingSnapshot.exists
        ? WatchlistEntry.fromFirestore(existingSnapshot.data()!)
        : null;
    final payload = entry.toFirestore()
      ..['updatedAt'] = FieldValue.serverTimestamp();

    if (!existingSnapshot.exists) {
      payload['createdAt'] = FieldValue.serverTimestamp();
    }

    await document.set(payload, SetOptions(merge: true));
    await _emitNotificationForSavedEntry(
      previousEntry: previousEntry,
      currentEntry: entry,
    );
  }

  Future<void> updateTracking({
    required WatchlistEntry baseEntry,
    bool? isFavorite,
    bool? isWatched,
    double? userRating,
    bool userRatingChanged = false,
  }) async {
    await saveEntry(
      baseEntry.copyWith(
        isFavorite: isFavorite,
        isWatched: isWatched,
        userRating: userRating,
        userRatingChanged: userRatingChanged,
      ),
    );
  }

  Future<void> removeEntry(int movieId) async {
    final user = _currentUser;
    if (user == null) throw StateError('User not signed in.');

    final doc = _collectionForUser(user.uid).doc('$movieId');
    final snapshot = await doc.get();
    final previousEntry = snapshot.exists
        ? WatchlistEntry.fromFirestore(snapshot.data()!)
        : null;

    await doc.delete();

    if (previousEntry != null) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.watchlist,
        title: 'Removed from watchlist',
        body:
            '${previousEntry.title} was removed from your saved list. You can always add it back later.',
        imageUrl: previousEntry.imageUrl,
        targetRoute: AppRoutes.search,
        targetMovieId: previousEntry.movieId,
      );
    }
  }

  Future<void> _emitNotificationForSavedEntry({
    required WatchlistEntry? previousEntry,
    required WatchlistEntry currentEntry,
  }) async {
    if (previousEntry == null) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.watchlist,
        title: 'Added to watchlist',
        body:
            '${currentEntry.title} is saved. Add a note, rating, or favorite mark whenever you want.',
        imageUrl: currentEntry.imageUrl,
        targetRoute: AppRoutes.movieDetails,
        targetMovieId: currentEntry.movieId,
      );
      return;
    }

    final previousNote = previousEntry.note.trim();
    final currentNote = currentEntry.note.trim();
    if (previousNote != currentNote) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.watchlist,
        title: currentNote.isEmpty ? 'Note cleared' : 'Note saved',
        body: currentNote.isEmpty
            ? 'Your note for ${currentEntry.title} was removed.'
            : 'Your latest thoughts on ${currentEntry.title} are saved.',
        imageUrl: currentEntry.imageUrl,
        targetRoute: AppRoutes.watchlist,
        targetMovieId: currentEntry.movieId,
      );
      return;
    }

    if (!previousEntry.isWatched && currentEntry.isWatched) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.watchlist,
        title: 'Marked as watched',
        body:
            '${currentEntry.title} is now logged as watched. Keep the streak moving.',
        imageUrl: currentEntry.imageUrl,
        targetRoute: AppRoutes.watchlist,
        targetMovieId: currentEntry.movieId,
      );
      return;
    }

    if (!previousEntry.isFavorite && currentEntry.isFavorite) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.recommendation,
        title: 'Favorite added',
        body:
            '${currentEntry.title} is now shaping your taste profile for smarter suggestions.',
        imageUrl: currentEntry.imageUrl,
        targetRoute: AppRoutes.movieDetails,
        targetMovieId: currentEntry.movieId,
      );
      return;
    }

    if (previousEntry.userRating != currentEntry.userRating &&
        currentEntry.userRating != null) {
      await _notificationRepository.createNotification(
        type: AppNotificationType.recommendation,
        title: 'Rating captured',
        body:
            'You rated ${currentEntry.title} ${currentEntry.userRating!.toStringAsFixed(1)}/5. Watchly can use that to sharpen future picks.',
        imageUrl: currentEntry.imageUrl,
        targetRoute: AppRoutes.movieDetails,
        targetMovieId: currentEntry.movieId,
      );
      return;
    }
  }
}
