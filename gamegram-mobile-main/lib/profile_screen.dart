import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'services/api_client.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiClient _apiClient = ApiClient();
  late Future<_ProfileData> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<_ProfileData> _loadProfile() async {
    final user = await _apiClient.getCurrentUser();
    debugPrint('User ID : ${user.id}');
    final allGames = <Game>[];

    for (var counter = 1; counter <= 5; counter++) {
      final games = await _apiClient.getGameFeed(counter: counter);

      if (games.isEmpty) {
        break;
      }

      allGames.addAll(games);

      if (games.length < 10) {
        break;
      }
    }

    final userGames = allGames.where((game) {
      return game.creatorId == user.id;
    }).toList();

    return _ProfileData(user: user, games: userGames);

  }

  Future<void> _openGame(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open game link')),
      );
    }
  }

  ImageProvider _gameImage(Game game) {
    if (game.iconUrl != null && game.iconUrl!.isNotEmpty) {
      return NetworkImage(game.iconUrl!);
    }

    return const AssetImage('assets/placeholder_space.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: FutureBuilder<_ProfileData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Could not load profile: ${snapshot.error}'),
            );
          }

          final data = snapshot.data!;
          final user = data.user;
          final games = data.games;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.purple,
                        child: Icon(Icons.person, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.username,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Creator', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Column(
                        children: [
                          Text(
                            '${games.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Text('Posts', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        children: [
                          Text(
                            '0',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Followers', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        children: [
                          Text(
                            '0',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Following', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {},
                        child: const Text('Edit Profile'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('Upload Game'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Games',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: games.isEmpty
                      ? const Center(
                          child: Text('No games uploaded yet'),
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: games.length,
                          itemBuilder: (context, index) {
                            final game = games[index];

                            return InkWell(
                              onTap: () async {
                                try {
                                  debugPrint('Loading single game: ${game.id}');
                                  final fullGame = await _apiClient.getGame(game.id);
                                  debugPrint('Opening runnable URL: ${fullGame.runnableUrl}');

                                  if (!context.mounted) return;

                                  await _openGame(fullGame.runnableUrl, context);
                                } catch (error) {
                                  if (!context.mounted) return;

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Could not load game: $error')),
                                  );
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.white.withValues(alpha: 0.05),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          image: DecorationImage(
                                            image: _gameImage(game),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Padding(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 4),
                                      child: Text(
                                        game.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                  ],
                                ),
                              ),
                            );
                          },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileData {
  _ProfileData({
    required this.user,
    required this.games,
  });

  final UserProfile user;
  final List<Game> games;
}