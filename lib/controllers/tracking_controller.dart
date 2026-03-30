import 'package:flutter/material.dart';

import '../models/anime_progress_model.dart';
import '../services/tracking_service.dart';

class TrackingController extends ChangeNotifier {
  TrackingController({required TrackingService trackingService})
    : _trackingService = trackingService;

  final TrackingService _trackingService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Stream<List<AnimeProgressModel>> streamUserTracking(String userId) {
    return _trackingService.streamUserTracking(userId);
  }

  Stream<List<AnimeProgressModel>> streamAllTracking() {
    return _trackingService.streamAllTracking();
  }

  Stream<AnimeProgressModel?> streamTrackingByAnime({
    required String userId,
    required String animeId,
  }) {
    return _trackingService.streamTrackingByAnime(
      userId: userId,
      animeId: animeId,
    );
  }

  Future<bool> upsertTracking({
    required String userId,
    required String animeId,
    required WatchStatus status,
    required int rating,
    required int currentEpisode,
  }) {
    return _runGuarded(() {
      return _trackingService.upsertTracking(
        userId: userId,
        animeId: animeId,
        status: status,
        rating: rating,
        currentEpisode: currentEpisode,
      );
    });
  }

  Future<bool> removeTracking({
    required String userId,
    required String animeId,
  }) {
    return _runGuarded(() {
      return _trackingService.removeTracking(userId: userId, animeId: animeId);
    });
  }

  Future<bool> _runGuarded(Future<void> Function() task) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await task();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to save tracking data. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
