import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/anime_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tracking_controller.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../models/anime_model.dart';
import '../../models/anime_progress_model.dart';
import '../../models/user_profile_model.dart';
import 'anime_detail_view.dart';

class UserHomeView extends StatefulWidget {
  const UserHomeView({super.key, required this.profile});

  final UserProfileModel profile;

  @override
  State<UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<UserHomeView> {
  String _search = '';
  WatchStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final animeController = context.watch<AnimeController>();
    final trackingController = context.watch<TrackingController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anipedia'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(child: Text(widget.profile.displayName)),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              final confirm = await ConfirmationDialog.show(
                context: context,
                title: 'Log out?',
                message: 'You can sign in again anytime.',
                confirmText: 'Logout',
              );
              if (!confirm || !mounted) {
                return;
              }
              await context.read<AuthController>().logout();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<AnimeModel>>(
        stream: animeController.streamAnimes(),
        builder: (context, animeSnapshot) {
          if (animeSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final animes = animeSnapshot.data ?? <AnimeModel>[];

          return StreamBuilder<List<AnimeProgressModel>>(
            stream: trackingController.streamUserTracking(widget.profile.uid),
            builder: (context, trackingSnapshot) {
              final trackingList =
                  trackingSnapshot.data ?? <AnimeProgressModel>[];
              final trackingByAnime = {
                for (final item in trackingList) item.animeId: item,
              };

              final filtered = animes.where((anime) {
                final matchesSearch = anime.name.toLowerCase().contains(
                  _search.toLowerCase(),
                );
                final progress = trackingByAnime[anime.id];
                final matchesStatus =
                    _statusFilter == null || progress?.status == _statusFilter;
                return matchesSearch && matchesStatus;
              }).toList();

              if (animes.isEmpty) {
                return const Center(
                  child: Text(
                    'No anime available yet. Please check back later.',
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (value) =>
                                setState(() => _search = value),
                            decoration: const InputDecoration(
                              hintText: 'Search anime...',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<WatchStatus?>(
                          value: _statusFilter,
                          items: const [
                            DropdownMenuItem<WatchStatus?>(
                              value: null,
                              child: Text('All'),
                            ),
                            DropdownMenuItem<WatchStatus?>(
                              value: WatchStatus.watching,
                              child: Text('Watching'),
                            ),
                            DropdownMenuItem<WatchStatus?>(
                              value: WatchStatus.completed,
                              child: Text('Completed'),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _statusFilter = value),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: Responsive.adaptiveGridCount(context),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final anime = filtered[index];
                        final progress = trackingByAnime[anime.id];

                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AnimeDetailView(
                                    anime: anime,
                                    userId: widget.profile.uid,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (anime.imageUrl != null &&
                                      anime.imageUrl!.isNotEmpty) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        anime.imageUrl!,
                                        height: 96,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(
                                    anime.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    anime.details,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Spacer(),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: anime.genres
                                        .map(
                                          (genre) => Chip(
                                            label: Text(genre),
                                            visualDensity:
                                                VisualDensity.compact,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text('Episodes: ${anime.totalEpisodes}'),
                                      const Spacer(),
                                      if (progress != null)
                                        Text(
                                          '${progress.status.name} | ${progress.rating}/10 | Ep ${progress.currentEpisode}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
