import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/anime_progress_model.dart';

class TrackingService {
  TrackingService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _trackingCollection =>
      _firestore.collection('user_anime_tracking');

  String trackingId(String userId, String animeId) => '${userId}_$animeId';

  Stream<List<AnimeProgressModel>> streamUserTracking(String userId) {
    return _trackingCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AnimeProgressModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<AnimeProgressModel>> streamAllTracking() {
    return _trackingCollection.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => AnimeProgressModel.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  Stream<AnimeProgressModel?> streamTrackingByAnime({
    required String userId,
    required String animeId,
  }) {
    return _trackingCollection.doc(trackingId(userId, animeId)).snapshots().map(
      (snapshot) {
        final data = snapshot.data();
        if (data == null) {
          return null;
        }
        return AnimeProgressModel.fromMap(snapshot.id, data);
      },
    );
  }

  Future<void> upsertTracking({
    required String userId,
    required String animeId,
    required WatchStatus status,
    required int rating,
    required int currentEpisode,
  }) async {
    final model = AnimeProgressModel(
      id: trackingId(userId, animeId),
      userId: userId,
      animeId: animeId,
      status: status,
      rating: rating,
      currentEpisode: currentEpisode,
      updatedAt: DateTime.now(),
    );

    await _trackingCollection.doc(model.id).set(model.toMap());
  }

  Future<void> removeTracking({
    required String userId,
    required String animeId,
  }) async {
    await _trackingCollection.doc(trackingId(userId, animeId)).delete();
  }
}
