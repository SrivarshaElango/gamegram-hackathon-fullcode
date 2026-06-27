class Game {
  Game({
    required this.id,
    required this.title,
    required this.creatorId,
    required this.creatorName,
    required this.likeCount,
    required this.dislikeCount,
    required this.playCount,
    required this.runnableUrl,
    this.iconUrl,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String creatorId;
  final String creatorName;
  final int likeCount;
  final int dislikeCount;
  final int playCount;
  final String runnableUrl;
  final String? iconUrl;
  final DateTime createdAt;

  factory Game.fromJson(Map<String, dynamic> json)  {
    return Game(
      id: json['game_id'].toString(),
      title: json['title'] ?? 'Untitled',
      creatorId: json['creator_id'].toString(),
      creatorName: json['creator_name'] ?? 'Unknown Creator',
      likeCount: json['like_count'] ?? 0,
      dislikeCount: json['dislike_count'] ?? 0,
      playCount: json['play_count'] ?? 0,
      runnableUrl: json['runnable_url'] ?? '',
      iconUrl: json['icon_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class SandboxGame {
  SandboxGame({
    required this.id,
    required this.name,
    required this.sandboxUrl,
    this.runnableUrl,
  });

  final String id;
  final String name;
  final String sandboxUrl;
  final String? runnableUrl;

  factory SandboxGame.fromJson(Map<String, dynamic> json) {
    return SandboxGame(
      id: json['id'].toString(),
      name: json['name'] ?? 'Untitled Sandbox',
      sandboxUrl: json['sandbox_url'] ?? '',
      runnableUrl: json['runnable_url'],
    );
  }
}

class UserProfile {
  UserProfile({
    required this.id,
    required this.email,
    required this.username,
    this.avatarUrl,
    this.bio,
    this.createdAt,
  });

  final String id;
  final String email;
  final String username;
  final String? avatarUrl;
  final String? bio;
  final DateTime? createdAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'].toString(),
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at']), 
    );
  }
}
