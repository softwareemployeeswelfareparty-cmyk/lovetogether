import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../config/theme_tokens.dart';
import '../../core/music/default_music_player.dart';
import '../../core/music/music_player_interface.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/models/listen_session_model.dart';
import '../../data/repositories/app_repository.dart';

enum TogetherMediaMode { localAudio, localVideo, youtube, ambientSleep }

class ListenTogetherView extends StatefulWidget {
  final AppRepository appRepo;

  const ListenTogetherView({super.key, required this.appRepo});

  @override
  State<ListenTogetherView> createState() => _ListenTogetherViewState();
}

class _ListenTogetherViewState extends State<ListenTogetherView>
    with SingleTickerProviderStateMixin {
  final MusicPlayerInterface _musicPlayer = DefaultMusicPlayer();
  final _youtubeUrlController = TextEditingController();

  TogetherMediaMode _currentMode = TogetherMediaMode.localAudio;

  // Local Audio State
  String? _localAudioPath;
  String _audioTitle = 'Select Local Song';
  String _audioArtist = 'From Your Phone Storage';

  // Video State
  VideoPlayerController? _videoController;
  String? _localVideoPath;
  String _videoTitle = 'Select Local Movie / Video';
  bool _isVideoInitialized = false;

  // YouTube State
  YoutubePlayerController? _youtubeController;
  String? _currentYoutubeVideoId;

  // Supabase Realtime Session State
  ListenSessionModel? _currentSession;
  StreamSubscription? _sessionSub;
  StreamSubscription? _reactionSub;
  final List<String> _floatingReactions = [];

  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = const Duration(minutes: 3, seconds: 45);

  final List<String> _emojiReactions = ['❤️', '🔥', '✨', '🎶', '🎬', '🍿', '🥺', '🎉'];

  Timer? _sleepTimer;
  int? _sleepMinutesRemaining;

  // Ambient Sleep Tracks
  final List<Map<String, String>> _nightSleepTracks = [
    {
      'title': 'Sweet Dreams & Night Rain',
      'artist': 'Relaxing Ambience',
      'emoji': '🌧️',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    },
    {
      'title': 'Starlight Acoustic Lo-Fi',
      'artist': 'Cozy Night Vibes',
      'emoji': '✨',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
    },
    {
      'title': 'Calm Midnight Piano',
      'artist': 'Peaceful Sleep Melody',
      'emoji': '🎹',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
    },
    {
      'title': 'Peaceful Ocean Waves',
      'artist': 'Nature Sleep Waves',
      'emoji': '🌊',
      'url': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialSession();
    _listenToStreams();
  }

  Future<void> _loadInitialSession() async {
    final sess = await widget.appRepo.getListenSession();
    if (mounted && sess != null) {
      _applySession(sess);
    }
  }

  void _applySession(ListenSessionModel sess) {
    setState(() {
      _currentSession = sess;
      _isPlaying = sess.isPlaying;
      _currentPosition = Duration(milliseconds: sess.playbackPositionMs);

      if (sess.songUrl.startsWith('youtube://')) {
        final videoId = sess.songUrl.replaceFirst('youtube://', '');
        if (videoId != _currentYoutubeVideoId) {
          _initYoutube(videoId, autoPlay: sess.isPlaying);
        }
        _currentMode = TogetherMediaMode.youtube;
      } else if (sess.songUrl.startsWith('video://')) {
        _videoTitle = sess.songTitle;
        _currentMode = TogetherMediaMode.localVideo;
      } else {
        _audioTitle = sess.songTitle;
        _audioArtist = sess.songArtist;
      }
    });

    if (sess.isPlaying) {
      if (_currentMode == TogetherMediaMode.localAudio || _currentMode == TogetherMediaMode.ambientSleep) {
        _musicPlayer.resume();
      }
      _videoController?.play();
      _youtubeController?.play();
    } else {
      _musicPlayer.pause();
      _videoController?.pause();
      _youtubeController?.pause();
    }
  }

  void _listenToStreams() {
    final sessionStream = widget.appRepo.streamListenSession();
    if (sessionStream != null) {
      _sessionSub = sessionStream.listen((sess) {
        if (!mounted) return;
        _applySession(sess);
      });
    }

    final reactionStream = widget.appRepo.streamListenReactions();
    if (reactionStream != null) {
      _reactionSub = reactionStream.listen((rx) {
        if (!mounted) return;
        setState(() {
          _floatingReactions.add(rx.reactionEmoji);
        });
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _floatingReactions.isNotEmpty) {
            setState(() => _floatingReactions.removeAt(0));
          }
        });
      });
    }

    _musicPlayer.positionStream.listen((pos) {
      if (mounted && _currentMode != TogetherMediaMode.localVideo) {
        setState(() => _currentPosition = pos);
      }
    });
  }

  @override
  void dispose() {
    _sessionSub?.cancel();
    _reactionSub?.cancel();
    _musicPlayer.dispose();
    _videoController?.dispose();
    _youtubeController?.dispose();
    _youtubeUrlController.dispose();
    _sleepTimer?.cancel();
    super.dispose();
  }

  // 1. Pick and Play Local Audio File
  Future<void> _pickLocalAudioFile() async {
    HapticFeedback.lightImpact();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final name = result.files.single.name;

        setState(() {
          _localAudioPath = path;
          _audioTitle = name;
          _audioArtist = 'Local Storage Audio';
          _currentMode = TogetherMediaMode.localAudio;
          _isPlaying = true;
          _currentPosition = Duration.zero;
        });

        // Stop video/youtube if playing
        _videoController?.pause();
        _youtubeController?.pause();

        await _musicPlayer.playTrack(SongTrack(
          id: 'local_${name.hashCode}',
          title: name,
          artist: 'Phone Audio',
          audioUrl: path,
        ));

        // Sync to Supabase Realtime
        await widget.appRepo.updateListenSession(
          isPlaying: true,
          positionMs: 0,
          songTitle: name,
          songArtist: 'Local Audio File 📁',
          songUrl: 'local://$name',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking audio: $e')),
        );
      }
    }
  }

  // 2. Pick and Play Local Video/Movie File
  Future<void> _pickLocalVideoFile() async {
    HapticFeedback.lightImpact();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final name = result.files.single.name;

        await _musicPlayer.stop();
        _youtubeController?.pause();
        await _videoController?.dispose();

        final controller = VideoPlayerController.file(File(path));
        await controller.initialize();
        controller.play();

        controller.addListener(() {
          if (mounted && _currentMode == TogetherMediaMode.localVideo) {
            setState(() {
              _currentPosition = controller.value.position;
              _totalDuration = controller.value.duration;
              _isPlaying = controller.value.isPlaying;
            });
          }
        });

        setState(() {
          _videoController = controller;
          _localVideoPath = path;
          _videoTitle = name;
          _currentMode = TogetherMediaMode.localVideo;
          _isVideoInitialized = true;
          _isPlaying = true;
          _totalDuration = controller.value.duration;
        });

        // Sync to Supabase Realtime
        await widget.appRepo.updateListenSession(
          isPlaying: true,
          positionMs: 0,
          songTitle: name,
          songArtist: 'Local Movie / Video 🎬',
          songUrl: 'video://$name',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading video: $e')),
        );
      }
    }
  }

  // 3. YouTube Watch Together
  void _initYoutube(String videoId, {bool autoPlay = true}) {
    _musicPlayer.stop();
    _videoController?.pause();
    _youtubeController?.dispose();

    _currentYoutubeVideoId = videoId;
    _youtubeController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: YoutubePlayerFlags(
        autoPlay: autoPlay,
        mute: false,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
      ),
    );

    setState(() {
      _currentMode = TogetherMediaMode.youtube;
      _isPlaying = autoPlay;
    });
  }

  Future<void> _loadYoutubeUrl(String inputUrl) async {
    final videoId = YoutubePlayer.convertUrlToId(inputUrl.trim());
    if (videoId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.appRepo.isTamil
                  ? 'செல்லுபடியாகும் YouTube லிங்க் உள்ளிடவும்.'
                  : 'Please enter a valid YouTube video link.',
            ),
          ),
        );
      }
      return;
    }

    _initYoutube(videoId, autoPlay: true);

    await widget.appRepo.updateListenSession(
      isPlaying: true,
      positionMs: 0,
      songTitle: 'YouTube Video ($videoId)',
      songArtist: 'YouTube Watch Together 🔴',
      songUrl: 'youtube://$videoId',
    );
  }

  // Common Controls (Play, Pause, Seek Sync)
  Future<void> _togglePlayPause() async {
    HapticFeedback.lightImpact();
    final newPlaying = !_isPlaying;

    if (_currentMode == TogetherMediaMode.localVideo && _videoController != null) {
      if (newPlaying) {
        _videoController!.play();
      } else {
        _videoController!.pause();
      }
    } else if (_currentMode == TogetherMediaMode.youtube && _youtubeController != null) {
      if (newPlaying) {
        _youtubeController!.play();
      } else {
        _youtubeController!.pause();
      }
    } else {
      if (newPlaying) {
        if (_localAudioPath != null) {
          await _musicPlayer.playTrack(SongTrack(
            id: 'local_audio',
            title: _audioTitle,
            artist: _audioArtist,
            audioUrl: _localAudioPath!,
          ));
        } else {
          final url = _currentSession?.songUrl.isNotEmpty == true && !_currentSession!.songUrl.startsWith('local://')
              ? _currentSession!.songUrl
              : 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
          await _musicPlayer.playTrack(SongTrack(
            id: 'track_1',
            title: _audioTitle,
            artist: _audioArtist,
            audioUrl: url,
          ));
        }
      } else {
        await _musicPlayer.pause();
      }
    }

    setState(() => _isPlaying = newPlaying);

    // Sync to Supabase Realtime
    await widget.appRepo.updateListenSession(
      isPlaying: newPlaying,
      positionMs: _currentPosition.inMilliseconds,
      songTitle: _currentMode == TogetherMediaMode.localVideo ? _videoTitle : _audioTitle,
      songArtist: _currentMode == TogetherMediaMode.localVideo ? 'Movie Sync 🎬' : _audioArtist,
      songUrl: _currentSession?.songUrl ?? 'local://$_audioTitle',
    );
  }

  Future<void> _seek(double value) async {
    final newPos = Duration(milliseconds: value.toInt());

    if (_currentMode == TogetherMediaMode.localVideo && _videoController != null) {
      await _videoController!.seekTo(newPos);
    } else if (_currentMode == TogetherMediaMode.youtube && _youtubeController != null) {
      _youtubeController!.seekTo(newPos);
    } else {
      await _musicPlayer.seek(newPos);
    }

    setState(() => _currentPosition = newPos);

    // Sync Seek Position to Partner via Realtime
    await widget.appRepo.updateListenSession(
      isPlaying: _isPlaying,
      positionMs: newPos.inMilliseconds,
      songTitle: _currentMode == TogetherMediaMode.localVideo ? _videoTitle : _audioTitle,
      songArtist: _currentMode == TogetherMediaMode.localVideo ? 'Movie Sync 🎬' : _audioArtist,
      songUrl: _currentSession?.songUrl ?? 'local://$_audioTitle',
    );
  }

  Future<void> _notifyPartnerToJoin() async {
    HapticFeedback.heavyImpact();
    await widget.appRepo.sendSilentPing(true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.appRepo.isTamil
                ? '🔔 பார்ட்னருக்கு Together Room அழைப்பு நோட்டிபிகேஷன் அனுப்பப்பட்டது!'
                : '🔔 Sent Together Room invite notification to your partner!',
          ),
          backgroundColor: AppThemeTokens.of(widget.appRepo.activePairType).primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showSleepTimerDialog() {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E071A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.bedtime_rounded, color: Colors.amber, size: 22),
                const SizedBox(width: 8),
                Text(
                  widget.appRepo.isTamil ? 'ஒன்றாகத் தூங்க Sleep Timer' : 'Sleep Together Timer',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.appRepo.isTamil
                  ? 'இரவில் இருவரும் பாட்டு / படம் பார்த்துக்கொண்டே தூங்கும்போது தானாக நின்றுவிடும்.'
                  : 'Audio/Video automatically stops as you both fall asleep together.',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [15, 30, 45, 60].map((mins) {
                final isSelected = _sleepMinutesRemaining == mins;
                return ChoiceChip(
                  label: Text('$mins mins'),
                  selected: isSelected,
                  selectedColor: tokens.primary,
                  backgroundColor: Colors.white12,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (val) {
                    _startSleepTimer(val ? mins : null);
                    Navigator.of(ctx).pop();
                  },
                );
              }).toList(),
            ),
            if (_sleepMinutesRemaining != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  _startSleepTimer(null);
                  Navigator.of(ctx).pop();
                },
                child: Text(
                  widget.appRepo.isTamil ? 'டைமரை ரத்து செய்' : 'Turn Off Timer',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _startSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      setState(() => _sleepMinutesRemaining = null);
      return;
    }
    setState(() => _sleepMinutesRemaining = minutes);
    _sleepTimer = Timer(Duration(minutes: minutes), () {
      if (mounted) {
        _musicPlayer.pause();
        _videoController?.pause();
        _youtubeController?.pause();
        setState(() {
          _isPlaying = false;
          _sleepMinutesRemaining = null;
        });
      }
    });
  }

  Future<void> _sendReaction(String emoji) async {
    HapticFeedback.lightImpact();
    setState(() {
      _floatingReactions.add(emoji);
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _floatingReactions.isNotEmpty) {
        setState(() => _floatingReactions.removeAt(0));
      }
    });

    await widget.appRepo.sendListenReaction(emoji);
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.appRepo.activePairType);
    final partner = widget.appRepo.activePairSpace?.partner;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Banner
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.appRepo.isTamil ? 'Together Room (ஒன்றாகப் பார்க்க & கேட்க)' : 'Together Room (Watch & Listen)',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          Text(
                            widget.appRepo.isTamil
                                ? '${partner?.displayName ?? "பார்ட்னர்"} உடன் நேரடி சின்க் (Realtime Sync)'
                                : 'Realtime Synced with ${partner?.displayName ?? "Partner"}',
                            style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_active_rounded, color: Colors.amber),
                      tooltip: 'Notify Partner to Join',
                      onPressed: _notifyPartnerToJoin,
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.bedtime_rounded,
                        color: _sleepMinutesRemaining != null ? Colors.amber : Colors.white70,
                      ),
                      tooltip: 'Sleep Timer',
                      onPressed: _showSleepTimerDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Source Switcher Buttons: Local Audio / Local Video / YouTube / Ambient
                Row(
                  children: [
                    Expanded(
                      child: _buildSourceTab(
                        mode: TogetherMediaMode.localAudio,
                        icon: Icons.audio_file_rounded,
                        label: widget.appRepo.isTamil ? 'லோக்கல் பாட்டு' : 'Local Music',
                        tokens: tokens,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSourceTab(
                        mode: TogetherMediaMode.localVideo,
                        icon: Icons.movie_rounded,
                        label: widget.appRepo.isTamil ? 'லோக்கல் படம்' : 'Local Movie',
                        tokens: tokens,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSourceTab(
                        mode: TogetherMediaMode.youtube,
                        icon: Icons.play_circle_filled_rounded,
                        label: 'YouTube',
                        tokens: tokens,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Player Display Container based on Selected Mode
                if (_currentMode == TogetherMediaMode.localVideo)
                  _buildLocalVideoPlayer(tokens)
                else if (_currentMode == TogetherMediaMode.youtube)
                  _buildYoutubePlayer(tokens)
                else
                  _buildAudioPlayerCard(tokens),

                const SizedBox(height: 20),

                // Progress Bar and Time (for Audio and Video)
                if (_currentMode != TogetherMediaMode.youtube) ...[
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: tokens.primary,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: tokens.accent,
                      trackHeight: 4,
                    ),
                    child: Slider(
                      value: _currentPosition.inMilliseconds
                          .clamp(0, _totalDuration.inMilliseconds)
                          .toDouble(),
                      min: 0,
                      max: _totalDuration.inMilliseconds > 0 ? _totalDuration.inMilliseconds.toDouble() : 1.0,
                      onChanged: _seek,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(_currentPosition), style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        Text(_formatDuration(_totalDuration), style: const TextStyle(color: Colors.white60, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Play / Pause / Replay Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 30),
                        onPressed: () {
                          final pos = (_currentPosition - const Duration(seconds: 10)).inMilliseconds.toDouble();
                          _seek(pos < 0 ? 0 : pos);
                        },
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: _togglePlayPause,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: tokens.accentGradient,
                            boxShadow: [
                              BoxShadow(
                                color: tokens.primary.withOpacity(0.4),
                                blurRadius: 18,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      IconButton(
                        icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 30),
                        onPressed: () {
                          final pos = (_currentPosition + const Duration(seconds: 10)).inMilliseconds.toDouble();
                          _seek(pos);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Action Buttons for picking local media
                if (_currentMode == TogetherMediaMode.localAudio)
                  ElevatedButton.icon(
                    onPressed: _pickLocalAudioFile,
                    icon: const Icon(Icons.folder_open_rounded, size: 20),
                    label: Text(
                      widget.appRepo.isTamil
                          ? '📁 உங்கள் ஃபோனில் உள்ள பாட்டைத் தேர்ந்தெடுக்கவும்'
                          : '📁 Pick Music File from Your Phone',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  )
                else if (_currentMode == TogetherMediaMode.localVideo)
                  ElevatedButton.icon(
                    onPressed: _pickLocalVideoFile,
                    icon: const Icon(Icons.video_library_rounded, size: 20),
                    label: Text(
                      widget.appRepo.isTamil
                          ? '🎬 உங்கள் ஃபோனில் உள்ள படம் / வீடியோவைத் தேர்ந்தெடுக்கவும்'
                          : '🎬 Pick Movie / Video File from Your Phone',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),

                const SizedBox(height: 20),

                // Night Sleep & Lo-Fi Presets
                Text(
                  widget.appRepo.isTamil
                      ? '🌙 அல்லது இரவு தூக்கப் பாடல்கள் (Night Sleep Sync)'
                      : '🌙 Or Relaxing Night Sleep Tracks',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _nightSleepTracks.length,
                    itemBuilder: (ctx, i) {
                      final track = _nightSleepTracks[i];
                      return GestureDetector(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _audioTitle = track['title']!;
                            _audioArtist = track['artist']!;
                            _currentMode = TogetherMediaMode.ambientSleep;
                            _isPlaying = true;
                          });
                          await _musicPlayer.playTrack(SongTrack(
                            id: 'ambient_$i',
                            title: track['title']!,
                            artist: track['artist']!,
                            audioUrl: track['url']!,
                          ));
                          await widget.appRepo.updateListenSession(
                            isPlaying: true,
                            positionMs: 0,
                            songTitle: track['title']!,
                            songArtist: track['artist']!,
                            songUrl: track['url']!,
                          );
                        },
                        child: Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(track['emoji']!, style: const TextStyle(fontSize: 18)),
                              const SizedBox(height: 4),
                              Text(
                                track['title']!,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                track['artist']!,
                                style: TextStyle(fontSize: 9, color: tokens.textSecondary),
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Live Synced Reactions
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _emojiReactions.map((emoji) {
                      return GestureDetector(
                        onTap: () => _sendReaction(emoji),
                        child: Text(emoji, style: const TextStyle(fontSize: 26)),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Floating Reactions Overlay
          ...List.generate(_floatingReactions.length, (i) {
            return Positioned(
              bottom: 120.0 + (i * 35),
              right: 40.0 + ((i % 3) * 20),
              child: Text(
                _floatingReactions[i],
                style: const TextStyle(fontSize: 34),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSourceTab({
    required TogetherMediaMode mode,
    required IconData icon,
    required String label,
    required AppThemeTokens tokens,
  }) {
    final isSelected = _currentMode == mode;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentMode = mode);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? tokens.primary : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? tokens.primary : tokens.surfaceBorder,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: isSelected ? Colors.white : Colors.white70),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Audio Player View
  Widget _buildAudioPlayerCard(AppThemeTokens tokens) {
    return Column(
      children: [
        Center(
          child: TiltCard3D(
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: tokens.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: tokens.primary.withOpacity(0.5),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black87,
                  ),
                  child: Icon(
                    _isPlaying ? Icons.music_note_rounded : Icons.headphones_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          _audioTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          _audioArtist,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: tokens.textSecondary),
        ),
      ],
    );
  }

  // Local Video Player View
  Widget _buildLocalVideoPlayer(AppThemeTokens tokens) {
    if (_videoController == null || !_isVideoInitialized) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: tokens.surfaceBorder),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.movie_creation_rounded, size: 48, color: Colors.white54),
              const SizedBox(height: 12),
              Text(
                widget.appRepo.isTamil
                    ? 'திரைப்படம் / வீடியோ இன்னும் தேர்ந்தெடுக்கப்படவில்லை'
                    : 'No Local Movie / Video Selected Yet',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.primary.withOpacity(0.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio > 0
                ? _videoController!.value.aspectRatio
                : 16 / 9,
            child: VideoPlayer(_videoController!),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: Colors.black87,
            child: Row(
              children: [
                const Icon(Icons.movie_rounded, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _videoTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // YouTube Player View
  Widget _buildYoutubePlayer(AppThemeTokens tokens) {
    return Column(
      children: [
        if (_youtubeController != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: YoutubePlayer(
              controller: _youtubeController!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: tokens.primary,
              progressColors: ProgressBarColors(
                playedColor: tokens.primary,
                handleColor: tokens.accent,
              ),
            ),
          )
        else
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tokens.surfaceBorder),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.ondemand_video_rounded, size: 48, color: Colors.redAccent),
                  SizedBox(height: 8),
                  Text('YouTube Watch Together', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),

        // YouTube URL Input Card
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _youtubeUrlController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Paste YouTube link (https://youtu.be/...)',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_youtubeUrlController.text.trim().isNotEmpty) {
                    _loadYoutubeUrl(_youtubeUrlController.text.trim());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(widget.appRepo.isTamil ? 'சிங்க்' : 'Sync'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
