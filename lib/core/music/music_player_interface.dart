import 'dart:async';

class SongTrack {
  final String id;
  final String title;
  final String artist;
  final String audioUrl;
  final String? coverUrl;
  final Duration duration;

  const SongTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.audioUrl,
    this.coverUrl,
    this.duration = const Duration(minutes: 3, seconds: 30),
  });
}

abstract class MusicPlayerInterface {
  Stream<Duration> get positionStream;
  Stream<bool> get playingStateStream;

  Future<void> playTrack(SongTrack track);
  Future<void> pause();
  Future<void> resume();
  Future<void> seek(Duration position);
  Future<void> stop();
  void dispose();
}
