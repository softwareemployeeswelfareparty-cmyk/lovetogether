import '../../config/theme_tokens.dart';
import '../models/profile_model.dart';
import '../models/connection_request_model.dart';
import '../models/pair_space_model.dart';
import '../models/task_challenge_model.dart';
import '../models/thought_entry_model.dart';
import '../models/quiz_question_model.dart';
import '../models/listen_session_model.dart';
import '../models/pet_model.dart';

class GuestActionRestrictedException implements Exception {
  final String message;
  GuestActionRestrictedException([this.message = 'Please create an account to save your progress!']);

  @override
  String toString() => message;
}

abstract class PairDataSource {
  // Profiles & User State
  Future<ProfileModel> getCurrentUserProfile();
  Future<void> updateProfile({required String displayName, String? handle, String? avatarUrl});
  Future<void> deleteAccount();

  // Connections & Pairs
  Future<List<PairSpaceModel>> getMyPairSpaces();
  Future<PairSpaceModel?> getPairSpace(String pairId);
  Future<List<ConnectionRequestModel>> getPendingConnectionRequests();
  Future<void> sendConnectionRequest({required String targetHandle, required PairType type});
  Future<void> acceptConnectionRequest(String requestId);
  Future<void> declineConnectionRequest(String requestId);
  Future<void> removeConnection(String pairId);
  Future<void> blockUser(String userId);
  Future<void> reportUser({required String userId, required String reason, String? details});

  // 30-Day Tasks & Streaks
  Future<List<TaskChallengeModel>> getTasksForPair(String pairId, int currentDay);
  Future<void> completeTask({
    required String pairId,
    required String taskId,
    required int dayNumber,
    Map<String, dynamic>? responseData,
  });

  // Thoughts
  Future<List<ThoughtEntryModel>> getThoughts(String pairId, DateTime date);
  Future<void> submitDailyThought({
    required String pairId,
    required String thoughtText,
    required DateTime date,
  });

  // Quizzes & Mini Games
  Future<List<QuizAnswerModel>> getQuizAnswers(String pairId, String taskId);
  Future<void> submitQuizAnswer({
    required String pairId,
    required String taskId,
    required int questionIndex,
    required int selectedOption,
    String? answerText,
  });

  // Listen Together & Realtime
  Future<ListenSessionModel> getListenSession(String pairId);
  Future<void> updateListenSession({
    required String pairId,
    required bool isPlaying,
    required int positionMs,
    required String songTitle,
    required String songArtist,
    required String songUrl,
  });
  Future<void> sendListenReaction({
    required String pairId,
    required String emoji,
    String? message,
  });
  Stream<ListenSessionModel> streamListenSession(String pairId);
  Stream<ListenReactionModel> streamListenReactions(String pairId);

  // Silent Ping
  Future<void> sendSilentPing({required String pairId, required bool isHeart});
  Stream<String> streamSilentPings(String pairId);

  // Virtual Pet / Plant
  Future<VirtualPetModel?> getPetForPair(String pairId);
  Future<VirtualPetModel> nourishPet({required String pairId, required String petId});
  Future<void> renamePet({required String pairId, required String petId, required String newName});
  Future<void> changePetSkin({required String pairId, required String petId, required String skin});
  Future<void> syncPetDailyCheckin({required String pairId, required bool bothCheckedIn, required int streakDays});

  // Cleanup/Reset (mandatory for isolating guest state)
  void clearState();
}
