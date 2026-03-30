import 'package:cloud_firestore/cloud_firestore.dart';

class AnimeModel {
  const AnimeModel({
    required this.id,
    required this.name,
    required this.details,
    required this.totalEpisodes,
    required this.genres,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String details;
  final int totalEpisodes;
  final List<String> genres;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory AnimeModel.fromMap(String id, Map<String, dynamic> map) {
    return AnimeModel(
      id: id,
      name: (map['name'] ?? '') as String,
      details: (map['details'] ?? '') as String,
      totalEpisodes: (map['totalEpisodes'] ?? 0) as int,
      genres: List<String>.from((map['genres'] ?? []) as List<dynamic>),
      imageUrl: map['imageUrl'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'details': details,
      'totalEpisodes': totalEpisodes,
      'genres': genres,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AnimeModel copyWith({
    String? id,
    String? name,
    String? details,
    int? totalEpisodes,
    List<String>? genres,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AnimeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      details: details ?? this.details,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      genres: genres ?? this.genres,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
