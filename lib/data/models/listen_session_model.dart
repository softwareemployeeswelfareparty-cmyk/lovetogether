class ListenSessionModel {
  final String id;
  final String pairId;
  final String songTitle;
  final String songArtist;
  final String songUrl;
  final String? albumArt;
  final bool isPlaying;
  final int playbackPositionMs;
  final String? lastActionBy;
  final DateTime updatedAt;

  ListenSessionModel({
    required this.id,
    required this.pairId,
    required this.songTitle,
    required this.songArtist,
    required this.songUrl,
    this.albumArt,
    required this.isPlaying,
    required this.playbackPositionMs,
    this.lastActionBy,
    required this.updatedAt,
  });

  factory ListenSessionModel.fromJson(Map<String, dynamic> json) {
    return ListenSessionModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      songTitle: json['song_title'] as String? ?? 'Golden Hour',
      songArtist: json['song_artist'] as String? ?? 'JVKE',
      songUrl: json['song_url'] as String? ?? '',
      albumArt: json['album_art'] as String?,
      isPlaying: json['is_playing'] as bool? ?? false,
      playbackPositionMs: json['playback_position_ms'] as int? ?? 0,
      lastActionBy: json['last_action_by'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  ListenSessionModel copyWith({
    bool? isPlaying,
    int? playbackPositionMs,
    String? lastActionBy,
    DateTime? updatedAt,
  }) {
    return ListenSessionModel(
      id: id,
      pairId: pairId,
      songTitle: songTitle,
      songArtist: songArtist,
      songUrl: songUrl,
      albumArt: albumArt,
      isPlaying: isPlaying ?? this.isPlaying,
      playbackPositionMs: playbackPositionMs ?? this.playbackPositionMs,
      lastActionBy: lastActionBy ?? this.lastActionBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ListenReactionModel {
  final String id;
  final String pairId;
  final String userId;
  final String reactionEmoji;
  final String? message;
  final DateTime createdAt;

  ListenReactionModel({
    required this.id,
    required this.pairId,
    required this.userId,
    required this.reactionEmoji,
    this.message,
    required this.createdAt,
  });

  factory ListenReactionModel.fromJson(Map<String, dynamic> json) {
    return ListenReactionModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      userId: json['user_id'] as String,
      reactionEmoji: json['reaction_emoji'] as String,
      message: json['message'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }
}
