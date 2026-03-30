import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/account_controller.dart';
import '../../controllers/anime_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/tracking_controller.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../models/anime_model.dart';
import '../../models/anime_progress_model.dart';
import '../../models/user_profile_model.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key, required this.profile});

  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Anipedia Admin'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Anime CRUD'),
              Tab(text: 'Accounts'),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(child: Text(profile.displayName)),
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

                if (!confirm || !context.mounted) {
                  return;
                }

                await context.read<AuthController>().logout();
              },
            ),
          ],
        ),
        body: const Column(
          children: [
            _AdminAnalyticsSection(),
            Expanded(
              child: TabBarView(children: [_AnimeCrudTab(), _AccountsTab()]),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminAnalyticsSection extends StatelessWidget {
  const _AdminAnalyticsSection();

  @override
  Widget build(BuildContext context) {
    final accountController = context.read<AccountController>();
    final animeController = context.read<AnimeController>();
    final trackingController = context.read<TrackingController>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: StreamBuilder<List<UserProfileModel>>(
        stream: accountController.streamAccounts(),
        builder: (context, usersSnapshot) {
          final users = usersSnapshot.data ?? <UserProfileModel>[];

          return StreamBuilder<List<AnimeModel>>(
            stream: animeController.streamAnimes(),
            builder: (context, animeSnapshot) {
              final animes = animeSnapshot.data ?? <AnimeModel>[];

              return StreamBuilder<List<AnimeProgressModel>>(
                stream: trackingController.streamAllTracking(),
                builder: (context, trackingSnapshot) {
                  final tracking =
                      trackingSnapshot.data ?? <AnimeProgressModel>[];
                  final topRated = _topRatedAnimeName(animes, tracking);

                  final cards = [
                    _AnalyticsCard(
                      title: 'Total Users',
                      value: users.length.toString(),
                      icon: Icons.people_alt_rounded,
                    ),
                    _AnalyticsCard(
                      title: 'Total Anime',
                      value: animes.length.toString(),
                      icon: Icons.movie_filter_rounded,
                    ),
                    _AnalyticsCard(
                      title: 'Top Rated Anime',
                      value: topRated,
                      icon: Icons.emoji_events_rounded,
                    ),
                  ];

                  if (Responsive.isMobile(context)) {
                    return Column(
                      children: cards
                          .map(
                            (card) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: card,
                            ),
                          )
                          .toList(),
                    );
                  }

                  return Row(
                    children: cards
                        .map(
                          (card) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: card,
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _topRatedAnimeName(
    List<AnimeModel> animes,
    List<AnimeProgressModel> tracking,
  ) {
    if (animes.isEmpty || tracking.isEmpty) {
      return 'N/A';
    }

    final stats = <String, List<int>>{};
    for (final item in tracking) {
      if (item.rating <= 0) {
        continue;
      }
      stats.putIfAbsent(item.animeId, () => <int>[]).add(item.rating);
    }

    if (stats.isEmpty) {
      return 'N/A';
    }

    String? bestAnimeId;
    double bestAverage = 0;
    stats.forEach((animeId, ratings) {
      final avg = ratings.reduce((a, b) => a + b) / ratings.length;
      if (bestAnimeId == null || avg > bestAverage) {
        bestAnimeId = animeId;
        bestAverage = avg;
      }
    });

    final anime = animes
        .where((a) => a.id == bestAnimeId)
        .cast<AnimeModel?>()
        .firstWhere((a) => a != null, orElse: () => null);

    if (anime == null) {
      return 'N/A';
    }

    return '${anime.name} (${bestAverage.toStringAsFixed(1)}/10)';
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(radius: 18, child: Icon(icon, size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimeCrudTab extends StatelessWidget {
  const _AnimeCrudTab();

  @override
  Widget build(BuildContext context) {
    final animeController = context.watch<AnimeController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => const _AnimeFormDialog(),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Anime'),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<AnimeModel>>(
            stream: animeController.streamAnimes(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final animes = snapshot.data ?? <AnimeModel>[];
              if (animes.isEmpty) {
                return const Center(child: Text('No anime records found.'));
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemBuilder: (context, index) {
                  final anime = animes[index];
                  return Card(
                    child: ListTile(
                      leading:
                          anime.imageUrl != null && anime.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                anime.imageUrl!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const CircleAvatar(
                              child: Icon(Icons.image_not_supported_outlined),
                            ),
                      title: Text(anime.name),
                      subtitle: Text(
                        '${anime.totalEpisodes} episodes | ${anime.genres.join(', ')}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_rounded),
                            onPressed: () {
                              showDialog<void>(
                                context: context,
                                builder: (_) =>
                                    _AnimeFormDialog(existing: anime),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final confirm = await ConfirmationDialog.show(
                                context: context,
                                title: 'Delete anime?',
                                message:
                                    'This will permanently remove ${anime.name}.',
                                confirmText: 'Delete',
                              );
                              if (!confirm || !context.mounted) {
                                return;
                              }

                              final ok = await context
                                  .read<AnimeController>()
                                  .deleteAnime(anime.id);
                              if (!context.mounted) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Anime deleted.'
                                        : 'Failed to delete anime.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemCount: animes.length,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AnimeFormDialog extends StatefulWidget {
  const _AnimeFormDialog({this.existing});

  final AnimeModel? existing;

  @override
  State<_AnimeFormDialog> createState() => _AnimeFormDialogState();
}

class _AnimeFormDialogState extends State<_AnimeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _detailsController;
  late final TextEditingController _episodesController;
  late final TextEditingController _genresController;
  late final TextEditingController _imageUrlController;

  @override
  void initState() {
    super.initState();
    final anime = widget.existing;
    _nameController = TextEditingController(text: anime?.name ?? '');
    _detailsController = TextEditingController(text: anime?.details ?? '');
    _episodesController = TextEditingController(
      text: anime?.totalEpisodes.toString() ?? '',
    );
    _genresController = TextEditingController(
      text: anime?.genres.join(', ') ?? '',
    );
    _imageUrlController = TextEditingController(text: anime?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _detailsController.dispose();
    _episodesController.dispose();
    _genresController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Anime' : 'Edit Anime'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Anime Name'),
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Anime Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detailsController,
                  decoration: const InputDecoration(labelText: 'Details'),
                  minLines: 3,
                  maxLines: 5,
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Details'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _episodesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Episodes',
                  ),
                  validator: (value) => Validators.positiveInt(
                    value,
                    fieldName: 'Total Episodes',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _genresController,
                  decoration: const InputDecoration(
                    labelText: 'Genres (comma separated)',
                  ),
                  validator: (value) =>
                      Validators.requiredField(value, fieldName: 'Genres'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                if (_imageUrlController.text.trim().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _imageUrlController.text.trim(),
                      height: 140,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) {
              return;
            }

            final confirm = await ConfirmationDialog.show(
              context: context,
              title: widget.existing == null ? 'Add anime?' : 'Save changes?',
              message: 'Please confirm this action.',
              confirmText: 'Confirm',
            );
            if (!confirm || !context.mounted) {
              return;
            }

            final anime = AnimeModel(
              id: widget.existing?.id ?? '',
              name: _nameController.text.trim(),
              details: _detailsController.text.trim(),
              totalEpisodes: int.parse(_episodesController.text.trim()),
              genres: _genresController.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList(),
              imageUrl: _imageUrlController.text.trim().isEmpty
                  ? null
                  : _imageUrlController.text.trim(),
              createdAt: widget.existing?.createdAt ?? DateTime.now(),
              updatedAt: DateTime.now(),
            );

            final controller = context.read<AnimeController>();
            final ok = widget.existing == null
                ? await controller.addAnime(anime)
                : await controller.updateAnime(anime);

            if (!context.mounted) {
              return;
            }

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  ok
                      ? (widget.existing == null
                            ? 'Anime added.'
                            : 'Anime updated.')
                      : 'Failed to save anime.',
                ),
              ),
            );

            if (ok) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AccountsTab extends StatelessWidget {
  const _AccountsTab();

  @override
  Widget build(BuildContext context) {
    final accountController = context.watch<AccountController>();

    return StreamBuilder<List<UserProfileModel>>(
      stream: accountController.streamAccounts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final users = snapshot.data ?? <UserProfileModel>[];
        if (users.isEmpty) {
          return const Center(child: Text('No accounts found.'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final user = users[index];

            return Card(
              child: ListTile(
                title: Text(user.displayName),
                subtitle: Text('${user.email}\nRole: ${user.role.name}'),
                isThreeLine: true,
                trailing: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DropdownButton<UserRole>(
                      value: user.role,
                      items: const [
                        DropdownMenuItem(
                          value: UserRole.user,
                          child: Text('User'),
                        ),
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Text('Admin'),
                        ),
                      ],
                      onChanged: (value) async {
                        if (value == null || value == user.role) {
                          return;
                        }

                        final confirm = await ConfirmationDialog.show(
                          context: context,
                          title: 'Update role?',
                          message:
                              'Change ${user.displayName} to ${value.name}?',
                          confirmText: 'Update',
                        );

                        if (!confirm || !context.mounted) {
                          return;
                        }

                        await context.read<AccountController>().updateRole(
                          uid: user.uid,
                          role: value,
                        );
                      },
                    ),
                    Switch(
                      value: user.isActive,
                      onChanged: (value) async {
                        final confirm = await ConfirmationDialog.show(
                          context: context,
                          title: value
                              ? 'Activate account?'
                              : 'Deactivate account?',
                          message:
                              'Confirm account status update for ${user.displayName}.',
                          confirmText: 'Confirm',
                        );
                        if (!confirm || !context.mounted) {
                          return;
                        }

                        await context.read<AccountController>().updateStatus(
                          uid: user.uid,
                          isActive: value,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete Profile Document',
                      icon: const Icon(Icons.delete_forever_outlined),
                      onPressed: () async {
                        final confirm = await ConfirmationDialog.show(
                          context: context,
                          title: 'Delete profile document?',
                          message:
                              'This removes Firestore profile data only (Auth record remains).',
                          confirmText: 'Delete',
                        );
                        if (!confirm || !context.mounted) {
                          return;
                        }

                        await context
                            .read<AccountController>()
                            .deleteAccountProfile(user.uid);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemCount: users.length,
        );
      },
    );
  }
}
