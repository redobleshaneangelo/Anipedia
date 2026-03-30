import 'package:cloud_firestore/cloud_firestore.dart';

enum WatchStatus { watching, completed }

class AnimeProgressModel {
  const AnimeProgressModel({
    required this.id,
    required this.userId,
    required this.animeId,
    required this.status,
    required this.rating,
    required this.currentEpisode,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String animeId;
  final WatchStatus status;
  final int rating;
  final int currentEpisode;
  final DateTime updatedAt;

  factory AnimeProgressModel.fromMap(String id, Map<String, dynamic> map) {
    final statusValue = (map['status'] ?? 'watching') as String;
    return AnimeProgressModel(
      id: id,
      userId: (map['userId'] ?? '') as String,
      animeId: (map['animeId'] ?? '') as String,
      status: statusValue == 'completed'
          ? WatchStatus.completed
          : WatchStatus.watching,
      rating: (map['rating'] ?? 0) as int,
      currentEpisode: (map['currentEpisode'] ?? 0) as int,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'animeId': animeId,
      'status': status.name,
      'rating': rating,
      'currentEpisode': currentEpisode,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
