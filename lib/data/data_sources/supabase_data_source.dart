import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/theme_tokens.dart';
import '../models/profile_model.dart';
import '../models/connection_request_model.dart';
import '../models/pair_space_model.dart';
import '../models/task_challenge_model.dart';
import '../models/thought_entry_model.dart';
import '../models/quiz_question_model.dart';
import '../models/listen_session_model.dart';
import '../models/pet_model.dart';
import '../seed/tasks_seed_data.dart';
import 'pair_data_source.dart';

class SupabaseDataSource implements PairDataSource {
  final SupabaseClient? _injectedClient;

  SupabaseDataSource({SupabaseClient? client}) : _injectedClient = client;

  SupabaseClient get _client {
    if (_injectedClient != null) return _injectedClient!;
    return Supabase.instance.client;
  }

  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<ProfileModel> getCurrentUserProfile() async {
    final uid = currentUserId;
    if (uid == null) throw Exception('User not authenticated');

    final response = await _client
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();

    if (response == null) {
      // Auto-initialize profile if first login
      final email = _client.auth.currentUser?.email ?? '';
      final defaultHandle = '@user_${uid.substring(0, 6)}';
      final newProfile = {
        'id': uid,
        'email': email,
        'display_name': email.split('@').first,
        'handle': defaultHandle,
      };
      await _client.from('profiles').insert(newProfile);
      return ProfileModel.fromJson(newProfile);
    }

    return ProfileModel.fromJson(response);
  }

  @override
  Future<void> updateProfile({required String displayName, String? handle, String? avatarUrl}) async {
    final uid = currentUserId;
    if (uid == null) return;

    final updates = <String, dynamic>{
      'display_name': displayName,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (handle != null) {
      updates['handle'] = handle.startsWith('@') ? handle : '@$handle';
    }
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

    await _client.from('profiles').update(updates).eq('id', uid);
  }

  @override
  Future<void> deleteAccount() async {
    await _client.rpc('delete_user_account');
    await _client.auth.signOut();
  }

  @override
  Future<List<PairSpaceModel>> getMyPairSpaces() async {
    final uid = currentUserId;
    if (uid == null) return [];

    // Query pair_members where current user is a member
    final memberships = await _client
        .from('pair_members')
        .select('pair_id, pairs(id, type, created_at)')
        .eq('user_id', uid);

    final List<PairSpaceModel> spaces = [];

    for (final m in memberships) {
      final pairData = m['pairs'] as Map<String, dynamic>?;
      if (pairData == null) continue;

      final pairId = pairData['id'] as String;
      final rawType = pairData['type'] as String?;
      final PairType pairType;
      if (rawType == 'friend') {
        pairType = PairType.friend;
      } else if (rawType == 'crush') {
        pairType = PairType.crush;
      } else {
        pairType = PairType.love;
      }

      // Find partner in this pair
      final partnerMemberships = await _client
          .from('pair_members')
          .select('user_id, profiles(id, email, display_name, handle, avatar_url, created_at)')
          .eq('pair_id', pairId)
          .neq('user_id', uid);

      ProfileModel partner;
      if (partnerMemberships.isNotEmpty && partnerMemberships.first['profiles'] != null) {
        partner = ProfileModel.fromJson(partnerMemberships.first['profiles'] as Map<String, dynamic>);
      } else {
        partner = ProfileModel(
          id: 'pending_partner',
          email: '',
          displayName: 'Connecting...',
          handle: '@partner',
          createdAt: DateTime.now(),
        );
      }

      // Fetch streak
      final streakRes = await _client
          .from('streaks')
          .select('current_streak, best_streak, last_completed_date')
          .eq('pair_id', pairId)
          .maybeSingle();

      int currentStreak = 0;
      int bestStreak = 0;
      bool isAtRisk = false;

      if (streakRes != null) {
        currentStreak = streakRes['current_streak'] as int? ?? 0;
        bestStreak = streakRes['best_streak'] as int? ?? 0;
        final lastDateStr = streakRes['last_completed_date'] as String?;
        if (lastDateStr != null) {
          final lastDate = DateTime.parse(lastDateStr);
          final now = DateTime.now();
          final isToday = lastDate.year == now.year && lastDate.month == now.month && lastDate.day == now.day;
          // If not completed today and current streak > 0, it's at risk before midnight!
          if (!isToday && currentStreak > 0) {
            isAtRisk = true;
          }
        }
      }

      spaces.add(PairSpaceModel(
        id: pairId,
        type: pairType,
        partner: partner,
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        isAtRisk: isAtRisk,
        createdAt: DateTime.parse(pairData['created_at'] as String),
      ));
    }

    return spaces;
  }

  @override
  Future<PairSpaceModel?> getPairSpace(String pairId) async {
    final spaces = await getMyPairSpaces();
    try {
      return spaces.firstWhere((s) => s.id == pairId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ConnectionRequestModel>> getPendingConnectionRequests() async {
    final uid = currentUserId;
    if (uid == null) return [];

    final response = await _client
        .from('connection_requests')
        .select('id, sender_id, receiver_id, type, status, created_at, profiles!sender_id(display_name, handle, avatar_url)')
        .eq('receiver_id', uid)
        .eq('status', 'pending');

    return (response as List<dynamic>)
        .map((e) => ConnectionRequestModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> sendConnectionRequest({required String targetHandle, required PairType type}) async {
    final uid = currentUserId;
    if (uid == null) return;

    final cleanHandle = targetHandle.startsWith('@') ? targetHandle : '@$targetHandle';

    // 1. Look up recipient profile by exact handle (Privacy: no wildcard search)
    final recipient = await _client
        .from('profiles')
        .select('id')
        .eq('handle', cleanHandle)
        .maybeSingle();

    if (recipient == null) {
      throw Exception('User with handle $cleanHandle was not found.');
    }

    final receiverId = recipient['id'] as String;
    if (receiverId == uid) {
      throw Exception('You cannot connect with your own handle!');
    }

    // 2. Insert request
    await _client.from('connection_requests').insert({
      'sender_id': uid,
      'receiver_id': receiverId,
      'type': type.name,
      'status': 'pending',
    });
  }

  @override
  Future<void> reportUser({required String userId, required String reason, String? details}) async {
    final uid = currentUserId;
    if (uid == null) return;
    await _client.from('reports').insert({
      'reporter_id': uid,
      'reported_id': userId,
      'reason': reason,
      'details': details,
    });
  }

  @override
  Future<void> acceptConnectionRequest(String requestId) async {
    await _client.rpc('accept_connection_request', params: {'request_id': requestId});
  }

  @override
  Future<void> declineConnectionRequest(String requestId) async {
    await _client
        .from('connection_requests')
        .update({'status': 'declined', 'updated_at': DateTime.now().toIso8601String()})
        .eq('id', requestId);
  }

  @override
  Future<void> removeConnection(String pairId) async {
    await _client.from('pairs').delete().eq('id', pairId);
  }

  @override
  Future<void> blockUser(String userId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await _client.from('blocks').insert({
      'blocker_id': uid,
      'blocked_id': userId,
    });
  }

  @override
  Future<List<TaskChallengeModel>> getTasksForPair(String pairId, int currentDay) async {
    final pair = await getPairSpace(pairId);
    final isLove = pair?.type == PairType.love;
    final typeStr = isLove ? 'love' : 'friend';

    // Fetch tasks from DB or fallback to seed
    List<dynamic> tasksRaw;
    try {
      tasksRaw = await _client
          .from('tasks')
          .select()
          .eq('type', typeStr)
          .order('day_number', ascending: true);
    } catch (_) {
      tasksRaw = [];
    }

    final baseTasks = tasksRaw.isNotEmpty
        ? tasksRaw.map((t) => TaskChallengeModel.fromJson(t as Map<String, dynamic>)).toList()
        : (isLove ? TasksSeedData.getLoveTasks() : TasksSeedData.getFriendTasks());

    // Fetch task progress for this pair
    final uid = currentUserId;
    final progressRes = await _client
        .from('task_progress')
        .select('task_id, user_id')
        .eq('pair_id', pairId);

    final completedByMeTaskIds = <String>{};
    final completedByPartnerTaskIds = <String>{};

    for (final row in progressRes) {
      final tId = row['task_id'] as String;
      final uId = row['user_id'] as String;
      if (uId == uid) {
        completedByMeTaskIds.add(tId);
      } else {
        completedByPartnerTaskIds.add(tId);
      }
    }

    return baseTasks.map((t) {
      return t.copyWith(
        isCompletedByMe: completedByMeTaskIds.contains(t.id),
        isCompletedByPartner: completedByPartnerTaskIds.contains(t.id),
      );
    }).toList();
  }

  @override
  Future<void> completeTask({
    required String pairId,
    required String taskId,
    required int dayNumber,
    Map<String, dynamic>? responseData,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _client.from('task_progress').upsert({
      'pair_id': pairId,
      'task_id': taskId,
      'user_id': uid,
      'day_number': dayNumber,
      'response_data': responseData ?? {},
      'completed_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<List<ThoughtEntryModel>> getThoughts(String pairId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T').first;
    final res = await _client
        .from('thoughts')
        .select()
        .eq('pair_id', pairId)
        .eq('thought_date', dateStr);

    return (res as List<dynamic>)
        .map((e) => ThoughtEntryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> submitDailyThought({
    required String pairId,
    required String thoughtText,
    required DateTime date,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;

    final dateStr = date.toIso8601String().split('T').first;
    await _client.from('thoughts').upsert({
      'pair_id': pairId,
      'user_id': uid,
      'thought_date': dateStr,
      'thought_text': thoughtText,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<List<QuizAnswerModel>> getQuizAnswers(String pairId, String taskId) async {
    final res = await _client
        .from('quiz_answers')
        .select()
        .eq('pair_id', pairId)
        .eq('task_id', taskId);

    return (res as List<dynamic>)
        .map((e) => QuizAnswerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> submitQuizAnswer({
    required String pairId,
    required String taskId,
    required int questionIndex,
    required int selectedOption,
    String? answerText,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _client.from('quiz_answers').upsert({
      'pair_id': pairId,
      'task_id': taskId,
      'user_id': uid,
      'question_index': questionIndex,
      'selected_option': selectedOption,
      'answer_text': answerText,
      'answered_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<ListenSessionModel> getListenSession(String pairId) async {
    final res = await _client
        .from('listen_sessions')
        .select()
        .eq('pair_id', pairId)
        .maybeSingle();

    if (res != null) {
      return ListenSessionModel.fromJson(res);
    }

    return ListenSessionModel(
      id: 'default_$pairId',
      pairId: pairId,
      songTitle: 'Golden Hour',
      songArtist: 'JVKE',
      songUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      isPlaying: false,
      playbackPositionMs: 0,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> updateListenSession({
    required String pairId,
    required bool isPlaying,
    required int positionMs,
    required String songTitle,
    required String songArtist,
    required String songUrl,
  }) async {
    final uid = currentUserId;
    await _client.from('listen_sessions').upsert({
      'pair_id': pairId,
      'song_title': songTitle,
      'song_artist': songArtist,
      'song_url': songUrl,
      'is_playing': isPlaying,
      'playback_position_ms': positionMs,
      'last_action_by': uid,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> sendListenReaction({
    required String pairId,
    required String emoji,
    String? message,
  }) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _client.from('listen_reactions').insert({
      'pair_id': pairId,
      'user_id': uid,
      'reaction_emoji': emoji,
      'message': message,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Stream<ListenSessionModel> streamListenSession(String pairId) {
    return _client
        .from('listen_sessions')
        .stream(primaryKey: ['id'])
        .eq('pair_id', pairId)
        .map((data) => data.isNotEmpty
            ? ListenSessionModel.fromJson(data.first)
            : ListenSessionModel(
                id: 'default_$pairId',
                pairId: pairId,
                songTitle: 'Golden Hour',
                songArtist: 'JVKE',
                songUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
                isPlaying: false,
                playbackPositionMs: 0,
                updatedAt: DateTime.now(),
              ));
  }

  @override
  Stream<ListenReactionModel> streamListenReactions(String pairId) {
    return _client
        .from('listen_reactions')
        .stream(primaryKey: ['id'])
        .eq('pair_id', pairId)
        .order('created_at', ascending: false)
        .limit(1)
        .map((list) => list.isNotEmpty ? ListenReactionModel.fromJson(list.first) : throw Exception('empty'));
  }

  @override
  Future<void> sendSilentPing({required String pairId, required bool isHeart}) async {
    final uid = currentUserId;
    if (uid == null) return;

    await _client.from('pings').insert({
      'pair_id': pairId,
      'sender_id': uid,
      'ping_type': isHeart ? 'silent_heart' : 'silent_star',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  @override
  Stream<String> streamSilentPings(String pairId) {
    final uid = currentUserId;
    return _client
        .from('pings')
        .stream(primaryKey: ['id'])
        .eq('pair_id', pairId)
        .order('created_at', ascending: false)
        .limit(1)
        .where((data) => data.isNotEmpty && data.first['sender_id'] != uid)
        .map((data) {
          final type = data.first['ping_type'] as String;
          return type == 'silent_heart'
              ? '❤️ Your partner sent you a silent heart!'
              : '⭐ Your bestie sent you a silent star!';
        });
  }

  @override
  Future<VirtualPetModel?> getPetForPair(String pairId) async {
    try {
      final res = await _client.from('pets').select().eq('pair_id', pairId).maybeSingle();
      if (res != null) {
        return VirtualPetModel.fromMap(res);
      }

      // Initialize pet for pair if not exists
      final pairData = await _client.from('pairs').select().eq('id', pairId).maybeSingle();
      final type = pairData?['type']?.toString();
      final isFriend = type == 'friend';

      final initialPet = {
        'pair_id': pairId,
        'name': isFriend ? 'Starry' : 'Blossom',
        'pet_type': isFriend ? 'star_creature' : 'heart_plant',
        'skin': 'default',
        'stage': 1,
        'streak_days': 0,
        'is_sad': false,
        'both_checked_in_today': false,
        'unlocked_skins': ['default'],
        'water_count': 0,
      };

      final inserted = await _client.from('pets').insert(initialPet).select().single();
      return VirtualPetModel.fromMap(inserted);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<VirtualPetModel> nourishPet({required String pairId, required String petId}) async {
    final pet = await getPetForPair(pairId);
    final newWater = (pet?.waterCount ?? 0) + 1;

    final updated = await _client
        .from('pets')
        .update({
          'water_count': newWater,
          'is_sad': false,
          'last_nourished_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', petId)
        .select()
        .single();

    final uid = currentUserId;
    if (uid != null) {
      await _client.from('pet_events').insert({
        'pet_id': petId,
        'pair_id': pairId,
        'user_id': uid,
        'event_type': 'nourish',
        'details': {'water_count': newWater},
      });
    }

    return VirtualPetModel.fromMap(updated);
  }

  @override
  Future<void> renamePet({required String pairId, required String petId, required String newName}) async {
    await _client.from('pets').update({
      'name': newName,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', petId);

    final uid = currentUserId;
    if (uid != null) {
      await _client.from('pet_events').insert({
        'pet_id': petId,
        'pair_id': pairId,
        'user_id': uid,
        'event_type': 'name_change',
        'details': {'new_name': newName},
      });
    }
  }

  @override
  Future<void> changePetSkin({required String pairId, required String petId, required String skin}) async {
    await _client.from('pets').update({
      'skin': skin,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', petId);

    final uid = currentUserId;
    if (uid != null) {
      await _client.from('pet_events').insert({
        'pet_id': petId,
        'pair_id': pairId,
        'user_id': uid,
        'event_type': 'skin_change',
        'details': {'skin': skin},
      });
    }
  }

  @override
  Future<void> syncPetDailyCheckin({required String pairId, required bool bothCheckedIn, required int streakDays}) async {
    final pet = await getPetForPair(pairId);
    if (pet == null) return;

    if (bothCheckedIn) {
      final newStage = VirtualPetModel.stageFromStreak(streakDays);
      final newSkins = VirtualPetModel.availableSkinsForStreak(streakDays);

      await _client.from('pets').update({
        'both_checked_in_today': true,
        'streak_days': streakDays,
        'stage': newStage,
        'unlocked_skins': newSkins,
        'is_sad': false, // Recovers next day
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', pet.id);
    } else {
      await _client.from('pets').update({
        'both_checked_in_today': false,
        'is_sad': true, // Looks sad when streak breaks, never dies!
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', pet.id);
    }
  }

  @override
  void clearState() {
    // SupabaseDataSource is stateless client wrapper
  }
}
