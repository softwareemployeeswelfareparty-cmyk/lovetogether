import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/music/default_music_player.dart';
import '../../core/music/music_player_interface.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/tilt_card_3d.dart';
import '../../data/models/listen_session_model.dart';
import '../../data/repositories/app_repository.dart';

class ListenTogetherView extends StatefulWidget {
  final AppRepository appRepo;

  const ListenTogetherView({super.key, required this.appRepo});

  @override
  State<ListenTogetherView> createState() => _ListenTogetherViewState();
}

class _ListenTogetherViewState extends State<ListenTogetherView> with SingleTickerProviderStateMixin {
  final MusicPlayerInterface _musicPlayer = DefaultMusicPlayer();
  final _urlController = TextEditingController();
  final _songTitleController = TextEditingController();
  final _songArtistController = TextEditingController();

  ListenSessionModel? _currentSession;
  StreamSubscription? _sessionSub;
  StreamSubscription? _reactionSub;
  final List<String> _floatingReactions = [];

  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  final Duration _totalDuration = const Duration(minutes: 3, seconds: 45);

  final List<String> _emojiReactions = ['❤️', '🔥', '✨', '🎶', '💃', '🥺', '🎉'];

  Timer? _sleepTimer;
  int? _sleepMinutesRemaining;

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
                  ? 'இரவில் இருவரும் பாட்டு கேட்டுக்கொண்டே தூங்கும்போது தானாக ஆடியோ நின்றுவிடும்.'
                  : 'Audio automatically fades out as you both fall asleep together.',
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
                  labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: FontWeight.bold),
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
        setState(() {
          _isPlaying = false;
          _sleepMinutesRemaining = null;
        });
      }
    });
  }

  Future<void> _playPresetTrack(Map<String, String> track) async {
    HapticFeedback.lightImpact();
    final title = track['title']!;
    final artist = track['artist']!;
    final url = track['url']!;

    await _musicPlayer.playTrack(SongTrack(
      id: 'track_${title.hashCode}',
      title: title,
      artist: artist,
      audioUrl: url,
    ));

    setState(() {
      _isPlaying = true;
      _currentPosition = Duration.zero;
    });

    await widget.appRepo.updateListenSession(
      isPlaying: true,
      positionMs: 0,
      songTitle: title,
      songArtist: artist,
      songUrl: url,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadInitialSession();
    _listenToStreams();
  }

  Future<void> _loadInitialSession() async {
    final sess = await widget.appRepo.getListenSession();
    if (mounted && sess != null) {
      setState(() {
        _currentSession = sess;
        _isPlaying = sess.isPlaying;
        _currentPosition = Duration(milliseconds: sess.playbackPositionMs);
      });
    }
  }

  void _listenToStreams() {
    final sessionStream = widget.appRepo.streamListenSession();
    if (sessionStream != null) {
      _sessionSub = sessionStream.listen((sess) {
        if (!mounted) return;
        setState(() {
          _currentSession = sess;
          _isPlaying = sess.isPlaying;
          _currentPosition = Duration(milliseconds: sess.playbackPositionMs);
        });
        if (sess.isPlaying) {
          _musicPlayer.resume();
        } else {
          _musicPlayer.pause();
        }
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
          if (mounted) {
            setState(() {
              if (_floatingReactions.isNotEmpty) _floatingReactions.removeAt(0);
            });
          }
        });
      });
    }

    _musicPlayer.positionStream.listen((pos) {
      if (mounted) setState(() => _currentPosition = pos);
    });
  }

  @override
  void dispose() {
    _sessionSub?.cancel();
    _reactionSub?.cancel();
    _musicPlayer.dispose();
    _urlController.dispose();
    _songTitleController.dispose();
    _songArtistController.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    HapticFeedback.lightImpact();
    final newPlaying = !_isPlaying;

    if (newPlaying) {
      final url = _currentSession?.songUrl.isNotEmpty == true
          ? _currentSession!.songUrl
          : 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      await _musicPlayer.playTrack(SongTrack(
        id: 'track_1',
        title: _currentSession?.songTitle ?? 'Synced Track',
        artist: _currentSession?.songArtist ?? 'Artist',
        audioUrl: url,
      ));
    } else {
      await _musicPlayer.pause();
    }

    setState(() => _isPlaying = newPlaying);

    // Sync to Supabase Realtime
    await widget.appRepo.updateListenSession(
      isPlaying: newPlaying,
      positionMs: _currentPosition.inMilliseconds,
      songTitle: _currentSession?.songTitle ?? 'Golden Hour',
      songArtist: _currentSession?.songArtist ?? 'JVKE',
      songUrl: _currentSession?.songUrl ?? 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    );
  }

  Future<void> _seek(double value) async {
    final newPos = Duration(milliseconds: value.toInt());
    await _musicPlayer.seek(newPos);
    setState(() => _currentPosition = newPos);

    await widget.appRepo.updateListenSession(
      isPlaying: _isPlaying,
      positionMs: newPos.inMilliseconds,
      songTitle: _currentSession?.songTitle ?? 'Golden Hour',
      songArtist: _currentSession?.songArtist ?? 'JVKE',
      songUrl: _currentSession?.songUrl ?? 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    );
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

  void _openSongSourceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E071A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Change Shared Song', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _songTitleController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Song Title', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _songArtistController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Artist', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Direct Audio Stream / MP3 URL',
                labelStyle: TextStyle(color: Colors.white70),
                hintText: 'https://...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () async {
              final title = _songTitleController.text.trim().isEmpty ? 'Shared Song' : _songTitleController.text.trim();
              final artist = _songArtistController.text.trim().isEmpty ? 'Artist' : _songArtistController.text.trim();
              final url = _urlController.text.trim().isEmpty
                  ? 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'
                  : _urlController.text.trim();

              await widget.appRepo.updateListenSession(
                isPlaying: true,
                positionMs: 0,
                songTitle: title,
                songArtist: artist,
                songUrl: url,
              );
              Navigator.of(ctx).pop();
              _loadInitialSession();
            },
            child: const Text('Play in Sync'),
          ),
        ],
      ),
    );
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
    final songTitle = _currentSession?.songTitle ?? 'Golden Hour';
    final songArtist = _currentSession?.songArtist ?? 'JVKE';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Main player content
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Banner with Quick Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.appRepo.isTamil ? 'ஒன்றாகக் கேட்கலாம்' : 'Listen Together',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                          Text(
                            widget.appRepo.isTamil
                                ? '${partner?.displayName ?? "பார்ட்னர்"} உடன் நேரடி சின்க்'
                                : 'Realtime Synced Playback with ${partner?.displayName ?? "Partner"}',
                            style: TextStyle(fontSize: 13, color: tokens.textSecondary),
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
                    IconButton(
                      icon: const Icon(Icons.queue_music_rounded, color: Colors.white),
                      tooltip: 'Custom Song URL',
                      onPressed: _openSongSourceDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // 3D Vinyl / Album Art Card
                Center(
                  child: TiltCard3D(
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: tokens.accentGradient,
                        boxShadow: [
                          BoxShadow(
                            color: tokens.primary.withOpacity(0.5),
                            blurRadius: 36,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black87,
                          ),
                          child: Icon(
                            _isPlaying ? Icons.music_note_rounded : Icons.headphones_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Song Info
                Text(
                  songTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  songArtist,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: tokens.textSecondary),
                ),
                const SizedBox(height: 24),

                // Progress Bar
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
                    max: _totalDuration.inMilliseconds.toDouble(),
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
                const SizedBox(height: 16),

                // Play / Pause Controls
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
                        width: 68,
                        height: 68,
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
                          size: 38,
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
                const SizedBox(height: 24),

                // Night Sleep & Relaxing Synced Tracks
                Text(
                  widget.appRepo.isTamil ? '🌙 இரவு நிம்மதியான தூக்கப் பாடல்கள் (Night Sync)' : '🌙 Night Sleep & Lo-Fi Synced Tracks',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _nightSleepTracks.length,
                    itemBuilder: (ctx, i) {
                      final track = _nightSleepTracks[i];
                      final isCurrent = _currentSession?.songTitle == track['title'];
                      return GestureDetector(
                        onTap: () => _playPresetTrack(track),
                        child: Container(
                          width: 170,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isCurrent ? tokens.primary.withOpacity(0.35) : Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCurrent ? tokens.primary : Colors.white12,
                              width: isCurrent ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Text(track['emoji']!, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 6),
                                  if (isCurrent && _isPlaying)
                                    Icon(Icons.equalizer_rounded, color: tokens.accent, size: 16),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                track['title']!,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                track['artist']!,
                                style: TextStyle(fontSize: 10, color: tokens.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Synced Reaction Bar
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt_rounded, color: tokens.accent, size: 16),
                          const SizedBox(width: 6),
                          const Text(
                            'Live Synced Reactions',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white70),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _emojiReactions.map((emoji) {
                          return GestureDetector(
                            onTap: () => _sendReaction(emoji),
                            child: Text(emoji, style: const TextStyle(fontSize: 26)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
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
}
