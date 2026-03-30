import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/tracking_controller.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../core/widgets/rating_selector.dart';
import '../../models/anime_model.dart';
import '../../models/anime_progress_model.dart';

class AnimeDetailView extends StatefulWidget {
  const AnimeDetailView({super.key, required this.anime, required this.userId});

  final AnimeModel anime;
  final String userId;

  @override
  State<AnimeDetailView> createState() => _AnimeDetailViewState();
}

class _AnimeDetailViewState extends State<AnimeDetailView> {
  WatchStatus _status = WatchStatus.watching;
  int _rating = 1;
  int _currentEpisode = 0;
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    final trackingController = context.watch<TrackingController>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.anime.name)),
      body: StreamBuilder<AnimeProgressModel?>(
        stream: trackingController.streamTrackingByAnime(
          userId: widget.userId,
          animeId: widget.anime.id,
        ),
        builder: (context, snapshot) {
          final progress = snapshot.data;

          if (!_initialized) {
            _status = progress?.status ?? WatchStatus.watching;
            _rating = progress?.rating ?? 1;
            _currentEpisode = progress?.currentEpisode ?? 0;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.anime.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(widget.anime.details),
                      const SizedBox(height: 12),
                      Text('Total Episodes: ${widget.anime.totalEpisodes}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: widget.anime.genres
                            .map((genre) => Chip(label: Text(genre)))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Tracking',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<WatchStatus>(
                        value: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(
                            value: WatchStatus.watching,
                            child: Text('Watching'),
                          ),
                          DropdownMenuItem(
                            value: WatchStatus.completed,
                            child: Text('Completed'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _status = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Text('Rating: $_rating/10'),
                      const SizedBox(height: 6),
                      RatingSelector(
                        rating: _rating,
                        onChanged: (value) => setState(() => _rating = value),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Current Episode Watched: $_currentEpisode/${widget.anime.totalEpisodes}',
                      ),
                      Slider(
                        min: 0,
                        max: widget.anime.totalEpisodes.toDouble(),
                        divisions: widget.anime.totalEpisodes,
                        value: _currentEpisode
                            .clamp(0, widget.anime.totalEpisodes)
                            .toDouble(),
                        label: _currentEpisode.toString(),
                        onChanged: (value) {
                          setState(() => _currentEpisode = value.round());
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save_rounded),
                              label: const Text('Save Tracking'),
                              onPressed: trackingController.isLoading
                                  ? null
                                  : () async {
                                      final ratingError = Validators.rating(
                                        _rating,
                                      );
                                      if (ratingError != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(ratingError)),
                                        );
                                        return;
                                      }

                                      if (_currentEpisode < 0 ||
                                          _currentEpisode >
                                              widget.anime.totalEpisodes) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Current episode must be within the anime episode range.',
                                            ),
                                          ),
                                        );
                                        return;
                                      }

                                      final confirm = await ConfirmationDialog.show(
                                        context: context,
                                        title: 'Save changes?',
                                        message:
                                            'This will update your tracking data.',
                                        confirmText: 'Save',
                                      );
                                      if (!confirm) {
                                        return;
                                      }

                                      final ok = await trackingController
                                          .upsertTracking(
                                            userId: widget.userId,
                                            animeId: widget.anime.id,
                                            status: _status,
                                            rating: _rating,
                                            currentEpisode: _currentEpisode,
                                          );

                                      if (!context.mounted) {
                                        return;
                                      }

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'Tracking saved.'
                                                : 'Failed to save tracking.',
                                          ),
                                        ),
                                      );
                                    },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Remove Tracking'),
                              onPressed:
                                  progress == null ||
                                      trackingController.isLoading
                                  ? null
                                  : () async {
                                      final confirm = await ConfirmationDialog.show(
                                        context: context,
                                        title: 'Remove tracking?',
                                        message:
                                            'This will delete your rating and status for this anime.',
                                        confirmText: 'Remove',
                                      );
                                      if (!confirm) {
                                        return;
                                      }

                                      final ok = await trackingController
                                          .removeTracking(
                                            userId: widget.userId,
                                            animeId: widget.anime.id,
                                          );

                                      if (!context.mounted) {
                                        return;
                                      }

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'Tracking removed.'
                                                : 'Failed to remove tracking.',
                                          ),
                                        ),
                                      );
                                    },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
