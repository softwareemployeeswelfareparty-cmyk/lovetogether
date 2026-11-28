import 'package:flutter/foundation.dart';
import '../../config/theme_tokens.dart';
import '../models/profile_model.dart';
import '../models/connection_request_model.dart';
import '../models/pair_space_model.dart';
import '../models/task_challenge_model.dart';
import '../models/thought_entry_model.dart';
import '../models/listen_session_model.dart';
import '../models/pet_model.dart';
import '../data_sources/pair_data_source.dart';
import '../data_sources/dummy_data_source.dart';
import '../data_sources/supabase_data_source.dart';
import 'auth_repository.dart';

class AppRepository extends ChangeNotifier {
  final AuthRepository _authRepo;
  late PairDataSource _activeDataSource;
  final DummyDataSource _dummyDataSource = DummyDataSource();
  final PairDataSource _supabaseDataSource;

  ProfileModel? _currentUserProfile;
  List<PairSpaceModel> _pairSpaces = [];
  String? _activePairId;
  List<ConnectionRequestModel> _pendingRequests = [];
  bool _isLoading = false;
  String? _error;

  AppRepository({
    required AuthRepository authRepo,
    PairDataSource? supabaseDataSource,
  })  : _authRepo = authRepo,
        _supabaseDataSource = supabaseDataSource ?? SupabaseDataSource() {
    _updateActiveDataSource();
    _authRepo.addListener(_onAuthChanged);
  }

  bool get isGuest => _authRepo.isGuest;
  bool get isTamil => _authRepo.isTamil;
  AuthRepository get authRepo => _authRepo;
  ProfileModel? get currentUserProfile => _currentUserProfile;
  List<PairSpaceModel> get pairSpaces => _pairSpaces;
  String? get activePairId => _activePairId;
  List<ConnectionRequestModel> get pendingRequests => _pendingRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PairSpaceModel? get activePairSpace {
    if (_pairSpaces.isEmpty) return null;
    if (_activePairId == null) return _pairSpaces.first;
    try {
      return _pairSpaces.firstWhere((p) => p.id == _activePairId);
    } catch (_) {
      return _pairSpaces.first;
    }
  }

  PairType get activePairType => activePairSpace?.type ?? PairType.love;

  void setActivePair(String pairId) {
    _activePairId = pairId;
    notifyListeners();
  }

  void _updateActiveDataSource() {
    if (_authRepo.isGuest) {
      _activeDataSource = _dummyDataSource;
    } else {
      // Real authenticated user
      // CRITICAL FOR GUEST ISOLATION: Wipe all guest data completely!
      _dummyDataSource.clearState();
      _activeDataSource = _supabaseDataSource;
    }
  }

  void _onAuthChanged() {
    _updateActiveDataSource();
    loadInitialData();
  }

  /// Initial load of profile, connections, and spaces
  Future<void> loadInitialData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (_authRepo.status == AuthStatus.unauthenticated) {
        _currentUserProfile = null;
        _pairSpaces = [];
        _activePairId = null;
        _pendingRequests = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      _currentUserProfile = await _activeDataSource.getCurrentUserProfile();
      _pairSpaces = await _activeDataSource.getMyPairSpaces();
      _pendingRequests = await _activeDataSource.getPendingConnectionRequests();

      if (_pairSpaces.isNotEmpty) {
        _activePairId = _pairSpaces.first.id;
      } else {
        _activePairId = null;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({required String displayName, String? handle, String? avatarUrl}) async {
    await _activeDataSource.updateProfile(displayName: displayName, handle: handle, avatarUrl: avatarUrl);
    _currentUserProfile = await _activeDataSource.getCurrentUserProfile();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await _activeDataSource.deleteAccount();
    await _authRepo.signOut();
  }

  Future<void> sendConnectionRequest({required String targetHandle, required PairType type}) async {
    await _activeDataSource.sendConnectionRequest(targetHandle: targetHandle, type: type);
    notifyListeners();
  }

  Future<void> reportUser({required String userId, required String reason, String? details}) async {
    await _activeDataSource.reportUser(userId: userId, reason: reason, details: details);
    notifyListeners();
  }

  Future<void> acceptConnectionRequest(String requestId) async {
    await _activeDataSource.acceptConnectionRequest(requestId);
    await loadInitialData();
  }

  Future<void> declineConnectionRequest(String requestId) async {
    await _activeDataSource.declineConnectionRequest(requestId);
    _pendingRequests.removeWhere((r) => r.id == requestId);
    notifyListeners();
  }

  Future<void> removeConnection(String pairId) async {
    await _activeDataSource.removeConnection(pairId);
    _pairSpaces.removeWhere((p) => p.id == pairId);
    if (_activePairId == pairId) {
      _activePairId = _pairSpaces.isNotEmpty ? _pairSpaces.first.id : null;
    }
    notifyListeners();
  }

  Future<void> blockUser(String userId) async {
    await _activeDataSource.blockUser(userId);
    await loadInitialData();
  }

  Future<List<TaskChallengeModel>> getTasksForActivePair(int currentDay) async {
    final pairId = _activePairId;
    if (pairId == null) return [];
    return await _activeDataSource.getTasksForPair(pairId, currentDay);
  }

  Future<void> completeTask({
    required String taskId,
    required int dayNumber,
    Map<String, dynamic>? responseData,
  }) async {
    final pairId = _activePairId;
    if (pairId == null) return;

    await _activeDataSource.completeTask(
      pairId: pairId,
      taskId: taskId,
      dayNumber: dayNumber,
      responseData: responseData,
    );
    // Refresh pair spaces to fetch updated streaks
    _pairSpaces = await _activeDataSource.getMyPairSpaces();
    notifyListeners();
  }

  Future<List<ThoughtEntryModel>> getDailyThoughts(DateTime date) async {
    final pairId = _activePairId;
    if (pairId == null) return [];
    return await _activeDataSource.getThoughts(pairId, date);
  }

  Future<void> submitDailyThought(String thoughtText, DateTime date) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.submitDailyThought(pairId: pairId, thoughtText: thoughtText, date: date);
    notifyListeners();
  }

  Future<ListenSessionModel?> getListenSession() async {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return await _activeDataSource.getListenSession(pairId);
  }

  Future<void> updateListenSession({
    required bool isPlaying,
    required int positionMs,
    required String songTitle,
    required String songArtist,
    required String songUrl,
  }) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.updateListenSession(
      pairId: pairId,
      isPlaying: isPlaying,
      positionMs: positionMs,
      songTitle: songTitle,
      songArtist: songArtist,
      songUrl: songUrl,
    );
  }

  Future<void> sendListenReaction(String emoji, [String? message]) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.sendListenReaction(pairId: pairId, emoji: emoji, message: message);
  }

  Stream<ListenSessionModel>? streamListenSession() {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return _activeDataSource.streamListenSession(pairId);
  }

  Stream<ListenReactionModel>? streamListenReactions() {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return _activeDataSource.streamListenReactions(pairId);
  }

  Future<void> sendSilentPing(bool isHeart) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.sendSilentPing(pairId: pairId, isHeart: isHeart);
  }

  Stream<String>? streamSilentPings() {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return _activeDataSource.streamSilentPings(pairId);
  }

  // Virtual Pet / Plant
  Future<VirtualPetModel?> getPetForActivePair() async {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return _activeDataSource.getPetForPair(pairId);
  }

  Future<VirtualPetModel?> nourishActivePet(String petId) async {
    final pairId = _activePairId;
    if (pairId == null) return null;
    return _activeDataSource.nourishPet(pairId: pairId, petId: petId);
  }

  Future<void> renameActivePet(String petId, String newName) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.renamePet(pairId: pairId, petId: petId, newName: newName);
  }

  Future<void> changeActivePetSkin(String petId, String skin) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.changePetSkin(pairId: pairId, petId: petId, skin: skin);
  }

  Future<void> syncActivePetDailyCheckin({required bool bothCheckedIn, required int streakDays}) async {
    final pairId = _activePairId;
    if (pairId == null) return;
    await _activeDataSource.syncPetDailyCheckin(
      pairId: pairId,
      bothCheckedIn: bothCheckedIn,
      streakDays: streakDays,
    );
  }

  @override
  void dispose() {
    _authRepo.removeListener(_onAuthChanged);
    super.dispose();
  }
}
