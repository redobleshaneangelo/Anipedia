import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/anime_model.dart';

class AnimeService {
  AnimeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _animeCollection =>
      _firestore.collection('animes');

  Stream<List<AnimeModel>> streamAnimes() {
    return _animeCollection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AnimeModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<AnimeModel?> getAnimeById(String animeId) async {
    final snapshot = await _animeCollection.doc(animeId).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }
    return AnimeModel.fromMap(snapshot.id, data);
  }

  Future<void> addAnime(AnimeModel anime) async {
    await _animeCollection.add(
      anime
          .copyWith(createdAt: DateTime.now(), updatedAt: DateTime.now())
          .toMap(),
    );
  }

  Future<void> updateAnime(AnimeModel anime) async {
    await _animeCollection
        .doc(anime.id)
        .update(anime.copyWith(updatedAt: DateTime.now()).toMap());
  }

  Future<void> deleteAnime(String animeId) async {
    await _animeCollection.doc(animeId).delete();
  }
}
