import 'package:flutter/material.dart';

import '../models/anime_model.dart';
import '../services/anime_service.dart';

class AnimeController extends ChangeNotifier {
  AnimeController({required AnimeService animeService})
    : _animeService = animeService;

  final AnimeService _animeService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Stream<List<AnimeModel>> streamAnimes() => _animeService.streamAnimes();

  Future<AnimeModel?> getAnimeById(String animeId) {
    return _animeService.getAnimeById(animeId);
  }

  Future<bool> addAnime(AnimeModel anime) => _runGuarded(() {
    return _animeService.addAnime(anime);
  });

  Future<bool> updateAnime(AnimeModel anime) => _runGuarded(() {
    return _animeService.updateAnime(anime);
  });

  Future<bool> deleteAnime(String animeId) => _runGuarded(() {
    return _animeService.deleteAnime(animeId);
  });

  Future<bool> _runGuarded(Future<void> Function() task) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await task();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to complete the action. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
