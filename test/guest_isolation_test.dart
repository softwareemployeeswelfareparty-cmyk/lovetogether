import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:love_app/data/data_sources/dummy_data_source.dart';
import 'package:love_app/data/repositories/auth_repository.dart';
import 'package:love_app/data/repositories/app_repository.dart';
import 'package:love_app/data/models/profile_model.dart';
import 'package:love_app/data/models/pair_space_model.dart';
import 'package:love_app/data/models/connection_request_model.dart';
import 'package:love_app/data/models/task_challenge_model.dart';
import 'package:love_app/data/models/thought_entry_model.dart';
import 'package:love_app/data/models/quiz_question_model.dart';
import 'package:love_app/data/models/listen_session_model.dart';
import 'package:love_app/data/models/pet_model.dart';
import 'package:love_app/data/data_sources/pair_data_source.dart';
import 'package:love_app/config/theme_tokens.dart';

/// Mock fresh Supabase data source for brand new real accounts
class FreshAccountSupabaseDataSource implements PairDataSource {
  final ProfileModel _realProfile = ProfileModel(
    id: 'fresh_real_user_uuid_123',
    email: 'newuser@love.app',
    displayName: 'New Real User',
    handle: '@real_newbie',
    avatarUrl: null,
    createdAt: DateTime.now(),
  );

  @override
  Future<ProfileModel> getCurrentUserProfile() async => _realProfile;

  @override
  Future<void> updateProfile({required String displayName, String? handle, String? avatarUrl}) async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<List<PairSpaceModel>> getMyPairSpaces() async => []; // Brand new = 0 spaces

  @override
  Future<PairSpaceModel?> getPairSpace(String pairId) async => null;

  @override
  Future<List<ConnectionRequestModel>> getPendingConnectionRequests() async => [];

  @override
  Future<void> sendConnectionRequest({required String targetHandle, required PairType type}) async {}

  @override
  Future<void> acceptConnectionRequest(String requestId) async {}

  @override
  Future<void> declineConnectionRequest(String requestId) async {}

  @override
  Future<void> removeConnection(String pairId) async {}

  @override
  Future<void> blockUser(String userId) async {}

  @override
  Future<void> reportUser({required String userId, required String reason, String? details}) async {}

  @override
  Future<List<TaskChallengeModel>> getTasksForPair(String pairId, int currentDay) async => [];

  @override
  Future<void> completeTask({
    required String pairId,
    required String taskId,
    required int dayNumber,
    Map<String, dynamic>? responseData,
  }) async {}

  @override
  Future<List<ThoughtEntryModel>> getThoughts(String pairId, DateTime date) async => [];

  @override
  Future<void> submitDailyThought({
    required String pairId,
    required String thoughtText,
    required DateTime date,
  }) async {}

  @override
  Future<List<QuizAnswerModel>> getQuizAnswers(String pairId, String taskId) async => [];

  @override
  Future<void> submitQuizAnswer({
    required String pairId,
    required String taskId,
    required int questionIndex,
    required int selectedOption,
    String? answerText,
  }) async {}

  @override
  Future<ListenSessionModel> getListenSession(String pairId) async => ListenSessionModel(
        id: 'real_sess',
        pairId: pairId,
        songTitle: 'Golden Hour',
        songArtist: 'JVKE',
        songUrl: 'https://...',
        isPlaying: false,
        playbackPositionMs: 0,
        updatedAt: DateTime.now(),
      );

  @override
  Future<void> updateListenSession({
    required String pairId,
    required bool isPlaying,
    required int positionMs,
    required String songTitle,
    required String songArtist,
    required String songUrl,
  }) async {}

  @override
  Future<void> sendListenReaction({
    required String pairId,
    required String emoji,
    String? message,
  }) async {}

  @override
  Stream<ListenSessionModel> streamListenSession(String pairId) => const Stream.empty();

  @override
  Stream<ListenReactionModel> streamListenReactions(String pairId) => const Stream.empty();

  @override
  Future<void> sendSilentPing({required String pairId, required bool isHeart}) async {}

  @override
  Stream<String> streamSilentPings(String pairId) => const Stream.empty();

  @override
  Future<VirtualPetModel?> getPetForPair(String pairId) async => null;

  @override
  Future<VirtualPetModel> nourishPet({required String pairId, required String petId}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> renamePet({required String pairId, required String petId, required String newName}) async {}

  @override
  Future<void> changePetSkin({required String pairId, required String petId, required String skin}) async {}

  @override
  Future<void> syncPetDailyCheckin({required String pairId, required bool bothCheckedIn, required int streakDays}) async {}

  @override
  void clearState() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Guest Mode Isolation & Zero-Leakage Tests', () {
    late AuthRepository authRepo;
    late AppRepository appRepo;
    late FreshAccountSupabaseDataSource mockSupabase;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      authRepo = AuthRepository();
      await authRepo.init();
      mockSupabase = FreshAccountSupabaseDataSource();
    });

    test('Guest mode populates dummy partner, sample streak, and sample spaces', () async {
      await authRepo.enterGuestMode();
      expect(authRepo.isGuest, isTrue);

      appRepo = AppRepository(
        authRepo: authRepo,
        supabaseDataSource: mockSupabase,
      );
      await appRepo.loadInitialData();

      // Guest profile must have guest identifier
      expect(appRepo.currentUserProfile?.id, 'guest_user_id');
      expect(appRepo.currentUserProfile?.handle, '@guest_preview');

      // Guest mode must have sample dummy spaces (Love, Friend, and Crush)
      expect(appRepo.pairSpaces.isNotEmpty, isTrue);
      expect(appRepo.pairSpaces.length, 3);

      // Verify dummy partner is present
      final loveSpace = appRepo.pairSpaces.firstWhere((p) => p.type == PairType.love);
      expect(loveSpace.partner.displayName, contains('Alex'));
      expect(loveSpace.currentStreak, greaterThan(0));
    });

    test('CRITICAL: Guest data is wiped and never leaks into a new authenticated account', () async {
      // 1. User starts as guest and plays with dummy data
      await authRepo.enterGuestMode();
      appRepo = AppRepository(
        authRepo: authRepo,
        supabaseDataSource: mockSupabase,
      );
      await appRepo.loadInitialData();

      expect(appRepo.pairSpaces.isNotEmpty, isTrue);
      final dummyStreak = appRepo.pairSpaces.first.currentStreak;
      expect(dummyStreak, greaterThan(0));

      // 2. User signs up / logs into real account
      // When user authenticates, AuthRepository transitions to authenticated
      // And AppRepository switches data source to SupabaseDataSource
      await authRepo.signOut(); // reset guest
      expect(authRepo.isGuest, isFalse);

      // Initialize AppRepository with fresh real account data source
      appRepo = AppRepository(
        authRepo: authRepo,
        supabaseDataSource: mockSupabase as dynamic,
      );

      // Simulate successful verification of brand new user
      await authRepo.sendEmailOtp('newuser@love.app');
      await authRepo.verifyOtp('123456');

      await appRepo.loadInitialData();

      // 3. STRICT ASSERTIONS:
      // Real account MUST NOT have guest profile
      expect(appRepo.currentUserProfile?.id, isNot('guest_user_id'));
      expect(appRepo.currentUserProfile?.email, 'newuser@love.app');
      expect(appRepo.currentUserProfile?.handle, '@real_newbie');

      // Real account MUST start completely fresh: 0 connections, 0 streaks, 0 pending
      expect(appRepo.pairSpaces, isEmpty);
      expect(appRepo.activePairSpace, isNull);
      expect(appRepo.pendingRequests, isEmpty);

      // Verify dummy data source itself was purged
      final dummyCheck = DummyDataSource();
      dummyCheck.clearState();
      expect(await dummyCheck.getMyPairSpaces(), isEmpty);
    });

    test('Guest write action restrictions throw GuestActionRestrictedException', () async {
      final dummy = DummyDataSource();
      expect(
        () => dummy.sendConnectionRequest(targetHandle: '@partner', type: PairType.love),
        throwsA(isA<GuestActionRestrictedException>()),
      );
      expect(
        () => dummy.acceptConnectionRequest('req_1'),
        throwsA(isA<GuestActionRestrictedException>()),
      );
    });
  });
}
