import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'music_player_interface.dart';

class DefaultMusicPlayer implements MusicPlayerInterface {
  final AudioPlayer _player = AudioPlayer();
  final _positionController = StreamController<Duration>.broadcast();
  final _playingController = StreamController<bool>.broadcast();

  DefaultMusicPlayer() {
    _player.onPositionChanged.listen((pos) {
      _positionController.add(pos);
    });

    _player.onPlayerStateChanged.listen((state) {
      _playingController.add(state == PlayerState.playing);
    });
  }

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<bool> get playingStateStream => _playingController.stream;

  @override
  Future<void> playTrack(SongTrack track) async {
    await _player.stop();
    if (track.audioUrl.startsWith('http://') || track.audioUrl.startsWith('https://')) {
      await _player.play(UrlSource(track.audioUrl));
    } else {
      await _player.play(DeviceFileSource(track.audioUrl));
    }
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> resume() async {
    await _player.resume();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  void dispose() {
    _player.dispose();
    _positionController.close();
    _playingController.close();
  }
}
