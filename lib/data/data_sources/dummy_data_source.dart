import 'dart:async';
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

class DummyDataSource implements PairDataSource {
  ProfileModel _guestProfile = ProfileModel(
    id: 'guest_user_id',
    email: 'guest@love.app',
    displayName: 'Guest Explorer',
    handle: '@guest_preview',
    avatarUrl: null,
    createdAt: DateTime.now(),
  );

  late List<PairSpaceModel> _dummyPairs;
  final List<ThoughtEntryModel> _thoughts = [];
  final List<QuizAnswerModel> _quizAnswers = [];
  final Map<String, ListenSessionModel> _listenSessions = {};

  final _listenSessionController = StreamController<ListenSessionModel>.broadcast();
  final _reactionController = StreamController<ListenReactionModel>.broadcast();
  final _pingController = StreamController<String>.broadcast();

  DummyDataSource() {
    _initData();
  }

  void _initData() {
    _dummyPairs = [
      PairSpaceModel(
        id: 'dummy_pair_love_1',
        type: PairType.love,
        partner: ProfileModel(
          id: 'dummy_partner_alex',
          email: 'alex@love.app',
          displayName: 'Alex (Partner)',
          handle: '@alex_mylove',
          avatarUrl: null,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        currentStreak: 4,
        bestStreak: 7,
        isAtRisk: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      PairSpaceModel(
        id: 'dummy_pair_friend_1',
        type: PairType.friend,
        partner: ProfileModel(
          id: 'dummy_partner_jordan',
          email: 'jordan@besties.app',
          displayName: 'Jordan (Bestie)',
          handle: '@jordan_chaos',
          avatarUrl: null,
          createdAt: DateTime.now().subtract(const Duration(days: 45)),
        ),
        currentStreak: 8,
        bestStreak: 12,
        isAtRisk: false,
        createdAt: DateTime.now().subtract(const Duration(days: 45)),
      ),
      PairSpaceModel(
        id: 'dummy_pair_crush_1',
        type: PairType.crush,
        partner: ProfileModel(
          id: 'dummy_partner_sam',
          email: 'sam@crush.app',
          displayName: 'Sam (Crush)',
          handle: '@sam_dreamy',
          avatarUrl: null,
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
        currentStreak: 3,
        bestStreak: 5,
        isAtRisk: false,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];

    _thoughts.addAll([
      ThoughtEntryModel(
        id: 'dummy_t1',
        pairId: 'dummy_pair_love_1',
        userId: 'dummy_partner_alex',
        thoughtText: 'I loved making breakfast together this morning. You always know how to make me smile.',
        thoughtDate: DateTime.now(),
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      ThoughtEntryModel(
        id: 'dummy_t2',
        pairId: 'dummy_pair_love_1',
        userId: 'guest_user_id',
        thoughtText: 'Thank you for being my rock during this busy week. Looking forward to our walk tonight.',
        thoughtDate: DateTime.now(),
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ]);

    _listenSessions['dummy_pair_love_1'] = ListenSessionModel(
      id: 'session_love_1',
      pairId: 'dummy_pair_love_1',
      songTitle: 'Golden Hour',
      songArtist: 'JVKE',
      songUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      isPlaying: false,
      playbackPositionMs: 42000,
      updatedAt: DateTime.now(),
    );

    _listenSessions['dummy_pair_friend_1'] = ListenSessionModel(
      id: 'session_friend_1',
      pairId: 'dummy_pair_friend_1',
      songTitle: 'Count on Me',
      songArtist: 'Bruno Mars',
      songUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      isPlaying: false,
      playbackPositionMs: 15000,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<ProfileModel> getCurrentUserProfile() async {
    return _guestProfile;
  }

  @override
  Future<void> updateProfile({required String displayName, String? handle, String? avatarUrl}) async {
    _guestProfile = _guestProfile.copyWith(
      displayName: displayName,
      handle: handle ?? _guestProfile.handle,
      avatarUrl: avatarUrl ?? _guestProfile.avatarUrl,
    );
  }

  @override
  Future<void> deleteAccount() async {
    clearState();
  }

  @override
  Future<List<PairSpaceModel>> getMyPairSpaces() async {
    return List.from(_dummyPairs);
  }

  @override
  Future<PairSpaceModel?> getPairSpace(String pairId) async {
    try {
      return _dummyPairs.firstWhere((p) => p.id == pairId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ConnectionRequestModel>> getPendingConnectionRequests() async {
    return [
      ConnectionRequestModel(
        id: 'dummy_req_1',
        senderId: 'dummy_partner_sam',
        receiverId: 'guest_user_id',
        type: PairType.friend,
        status: ConnectionStatus.pending,
        senderName: 'Samira',
        senderHandle: '@samira_stars',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    ];
  }

  @override
  Future<void> sendConnectionRequest({required String targetHandle, required PairType type}) async {
    throw GuestActionRestrictedException('Sign up to connect with real friends and partners!');
  }

  @override
  Future<void> acceptConnectionRequest(String requestId) async {
    throw GuestActionRestrictedException('Sign up to accept real connection requests!');
  }

  @override
  Future<void> declineConnectionRequest(String requestId) async {
    // In-memory demo allowed
  }

  @override
  Future<void> removeConnection(String pairId) async {
    _dummyPairs.removeWhere((p) => p.id == pairId);
  }

  @override
  Future<void> blockUser(String userId) async {
    _dummyPairs.removeWhere((p) => p.partner.id == userId);
  }

  @override
  Future<void> reportUser({required String userId, required String reason, String? details}) async {
    // Demo report accepted in guest mode
  }

  @override
  Future<List<TaskChallengeModel>> getTasksForPair(String pairId, int currentDay) async {
    final pair = await getPairSpace(pairId);
    final isLove = pair?.type == PairType.love;
    final allTasks = isLove ? TasksSeedData.getLoveTasks() : TasksSeedData.getFriendTasks();

    return allTasks.map((task) {
      if (task.dayNumber < currentDay) {
        return task.copyWith(isCompletedByMe: true, isCompletedByPartner: true);
      } else if (task.dayNumber == currentDay) {
        return task.copyWith(isCompletedByMe: false, isCompletedByPartner: true);
      } else {
        return task.copyWith(isCompletedByMe: false, isCompletedByPartner: false);
      }
    }).toList();
  }

  @override
  Future<void> completeTask({
    required String pairId,
    required String taskId,
    required int dayNumber,
    Map<String, dynamic>? responseData,
  }) async {
    // Guest demo mode: update in-memory streak for the preview
    final index = _dummyPairs.indexWhere((p) => p.id == pairId);
    if (index != -1) {
      final old = _dummyPairs[index];
      _dummyPairs[index] = old.copyWith(
        currentStreak: old.currentStreak + 1,
        bestStreak: (old.currentStreak + 1 > old.bestStreak) ? old.currentStreak + 1 : old.bestStreak,
        isAtRisk: false,
      );
    }
  }

  @override
  Future<List<ThoughtEntryModel>> getThoughts(String pairId, DateTime date) async {
    return _thoughts.where((t) => t.pairId == pairId).toList();
  }

  @override
  Future<void> submitDailyThought({
    required String pairId,
    required String thoughtText,
    required DateTime date,
  }) async {
    _thoughts.add(ThoughtEntryModel(
      id: 'thought_${DateTime.now().millisecondsSinceEpoch}',
      pairId: pairId,
      userId: _guestProfile.id,
      thoughtText: thoughtText,
      thoughtDate: date,
      createdAt: DateTime.now(),
    ));
  }

  @override
  Future<List<QuizAnswerModel>> getQuizAnswers(String pairId, String taskId) async {
    return _quizAnswers.where((q) => q.pairId == pairId && q.taskId == taskId).toList();
  }

  @override
  Future<void> submitQuizAnswer({
    required String pairId,
    required String taskId,
    required int questionIndex,
    required int selectedOption,
    String? answerText,
  }) async {
    _quizAnswers.add(QuizAnswerModel(
      id: 'ans_${DateTime.now().millisecondsSinceEpoch}',
      pairId: pairId,
      taskId: taskId,
      userId: _guestProfile.id,
      questionIndex: questionIndex,
      selectedOption: selectedOption,
      answerText: answerText,
      answeredAt: DateTime.now(),
    ));
  }

  @override
  Future<ListenSessionModel> getListenSession(String pairId) async {
    return _listenSessions[pairId] ??
        ListenSessionModel(
          id: 'sess_$pairId',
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
    final updated = ListenSessionModel(
      id: 'sess_$pairId',
      pairId: pairId,
      songTitle: songTitle,
      songArtist: songArtist,
      songUrl: songUrl,
      isPlaying: isPlaying,
      playbackPositionMs: positionMs,
      lastActionBy: _guestProfile.id,
      updatedAt: DateTime.now(),
    );
    _listenSessions[pairId] = updated;
    _listenSessionController.add(updated);
  }

  @override
  Future<void> sendListenReaction({
    required String pairId,
    required String emoji,
    String? message,
  }) async {
    final reaction = ListenReactionModel(
      id: 'rx_${DateTime.now().millisecondsSinceEpoch}',
      pairId: pairId,
      userId: _guestProfile.id,
      reactionEmoji: emoji,
      message: message,
      createdAt: DateTime.now(),
    );
    _reactionController.add(reaction);
  }

  @override
  Stream<ListenSessionModel> streamListenSession(String pairId) =>
      _listenSessionController.stream;

  @override
  Stream<ListenReactionModel> streamListenReactions(String pairId) =>
      _reactionController.stream;

  @override
  Future<void> sendSilentPing({required String pairId, required bool isHeart}) async {
    _pingController.add(isHeart ? '❤️ Alex sent you a silent heart!' : '⭐ Jordan sent you a silent star!');
  }

  @override
  Stream<String> streamSilentPings(String pairId) => _pingController.stream;

  final Map<String, VirtualPetModel> _pets = {};

  @override
  Future<VirtualPetModel?> getPetForPair(String pairId) async {
    if (!_pets.containsKey(pairId)) {
      final pair = _dummyPairs.firstWhere((p) => p.id == pairId, orElse: () => _dummyPairs.first);
      final isFriend = pair.type == PairType.friend;
      final streak = pair.currentStreak;
      final initialStage = VirtualPetModel.stageFromStreak(streak);
      final skins = VirtualPetModel.availableSkinsForStreak(streak);

      _pets[pairId] = VirtualPetModel(
        id: 'pet_$pairId',
        pairId: pairId,
        name: isFriend ? 'Starry' : 'Blossom',
        petType: isFriend ? PetType.starCreature : PetType.heartPlant,
        skin: 'default',
        stage: initialStage,
        streakDays: streak,
        isSad: false,
        bothCheckedInToday: false,
        unlockedSkins: skins,
        waterCount: 3,
        lastNourishedAt: DateTime.now(),
      );
    }
    return _pets[pairId];
  }

  @override
  Future<VirtualPetModel> nourishPet({required String pairId, required String petId}) async {
    final pet = await getPetForPair(pairId);
    if (pet == null) throw Exception('Pet not found');

    final updated = pet.copyWith(
      waterCount: pet.waterCount + 1,
      isSad: false, // Nourishing immediately cheers up pet
      lastNourishedAt: DateTime.now(),
    );
    _pets[pairId] = updated;
    return updated;
  }

  @override
  Future<void> renamePet({required String pairId, required String petId, required String newName}) async {
    final pet = await getPetForPair(pairId);
    if (pet != null) {
      _pets[pairId] = pet.copyWith(name: newName);
    }
  }

  @override
  Future<void> changePetSkin({required String pairId, required String petId, required String skin}) async {
    final pet = await getPetForPair(pairId);
    if (pet != null && pet.unlockedSkins.contains(skin)) {
      _pets[pairId] = pet.copyWith(skin: skin);
    }
  }

  @override
  Future<void> syncPetDailyCheckin({required String pairId, required bool bothCheckedIn, required int streakDays}) async {
    final pet = await getPetForPair(pairId);
    if (pet == null) return;

    if (bothCheckedIn) {
      // Both completed: Grows, streak increases, skins unlock, recovers if sad
      final newStage = VirtualPetModel.stageFromStreak(streakDays);
      final newSkins = VirtualPetModel.availableSkinsForStreak(streakDays);
      _pets[pairId] = pet.copyWith(
        bothCheckedInToday: true,
        streakDays: streakDays,
        stage: newStage,
        unlockedSkins: newSkins,
        isSad: false, // Recovers next day
      );
    } else {
      // Streak broken: Looks sad, but NEVER DIES!
      _pets[pairId] = pet.copyWith(
        bothCheckedInToday: false,
        isSad: true,
      );
    }
  }

  @override
  void clearState() {
    _dummyPairs.clear();
    _thoughts.clear();
    _quizAnswers.clear();
    _listenSessions.clear();
    _pets.clear();
  }
}
