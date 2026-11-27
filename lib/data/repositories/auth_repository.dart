import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus {
  unauthenticated,
  otpSent,
  authenticated,
  guestMode,
}

class AuthRepository extends ChangeNotifier {
  final SupabaseClient? _supabaseClient;
  late final SharedPreferences _prefs;
  bool _isInitialized = false;

  AuthStatus _status = AuthStatus.unauthenticated;
  String? _pendingEmail;
  String? _errorMessage;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;
  bool _isSignUpMode = true;

  AuthRepository({SupabaseClient? client}) : _supabaseClient = client;

  AuthStatus get status => _status;
  String? get pendingEmail => _pendingEmail;
  String? get errorMessage => _errorMessage;
  int get resendCooldown => _resendCooldown;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isGuest => _status == AuthStatus.guestMode;
  bool get canResendOtp => _resendCooldown <= 0;
  bool get isSignUpMode => _isSignUpMode;

  void setSignUpMode(bool isSignUp) {
    if (_isSignUpMode != isSignUp) {
      _isSignUpMode = isSignUp;
      _errorMessage = null;
      notifyListeners();
    }
  }

  User? get currentUser {
    try {
      return _supabaseClient?.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;
    _prefs = await SharedPreferences.getInstance();

    final isGuestSaved = _prefs.getBool('is_guest_mode') ?? false;

    if (_supabaseClient != null && _supabaseClient!.auth.currentUser != null) {
      _status = AuthStatus.authenticated;
    } else if (isGuestSaved) {
      _status = AuthStatus.guestMode;
    } else {
      _status = AuthStatus.unauthenticated;
    }

    _isInitialized = true;
    notifyListeners();
  }

  /// Sends a real Email OTP via Supabase Auth
  Future<bool> sendEmailOtp(String email, {bool? isSignUp}) async {
    _errorMessage = null;
    final cleanEmail = email.trim().toLowerCase();

    if (isSignUp != null) {
      _isSignUpMode = isSignUp;
    }

    if (cleanEmail.isEmpty || !cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      _errorMessage = 'Please enter a valid email address.';
      notifyListeners();
      return false;
    }

    try {
      if (_supabaseClient != null) {
        await _supabaseClient!.auth.signInWithOtp(
          email: cleanEmail,
          shouldCreateUser: _isSignUpMode,
        );
      }

      _pendingEmail = cleanEmail;
      _status = AuthStatus.otpSent;
      _startCooldown(60);
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      if (!_isSignUpMode && e.message.toLowerCase().contains('signups not allowed')) {
        _errorMessage = 'Account not found. Please switch to Sign Up to create an account.';
      } else {
        _errorMessage = e.message;
      }
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Unable to send OTP. Please check your network connection.';
      notifyListeners();
      return false;
    }
  }

  /// Verifies the 6-digit OTP code
  Future<bool> verifyOtp(String token) async {
    _errorMessage = null;
    final email = _pendingEmail;

    if (email == null) {
      _errorMessage = 'No active email found. Please request a new OTP.';
      notifyListeners();
      return false;
    }

    if (token.trim().length < 6) {
      _errorMessage = 'Please enter the complete 6-digit code.';
      notifyListeners();
      return false;
    }

    try {
      if (_supabaseClient != null) {
        final res = await _supabaseClient!.auth.verifyOTP(
          email: email,
          token: token.trim(),
          type: OtpType.email,
        );

        if (res.session == null) {
          _errorMessage = 'Verification failed or code expired.';
          notifyListeners();
          return false;
        }
      }

      // Clear guest preferences on successful real authentication
      await _prefs.setBool('is_guest_mode', false);
      if (_isSignUpMode) {
        // Brand new signup must start fresh with complete onboarding
        await _prefs.setBool('has_completed_onboarding', false);
      }
      _status = AuthStatus.authenticated;
      _pendingEmail = null;
      _stopCooldown();
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Verification error. Please verify the code and try again.';
      notifyListeners();
      return false;
    }
  }

  /// Resends the OTP if cooldown elapsed
  Future<bool> resendOtp() async {
    if (_pendingEmail == null || !canResendOtp) return false;
    return await sendEmailOtp(_pendingEmail!);
  }

  /// Enters Guest Mode
  Future<void> enterGuestMode() async {
    await _prefs.setBool('is_guest_mode', true);
    _status = AuthStatus.guestMode;
    _errorMessage = null;
    _pendingEmail = null;
    notifyListeners();
  }

  /// Logs out and resets authentication state
  Future<void> signOut() async {
    try {
      await _supabaseClient?.auth.signOut();
    } catch (_) {}
    await _prefs.remove('is_guest_mode');
    _status = AuthStatus.unauthenticated;
    _pendingEmail = null;
    _errorMessage = null;
    _stopCooldown();
    notifyListeners();
  }

  void _startCooldown(int seconds) {
    _resendCooldown = seconds;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown > 0) {
        _resendCooldown--;
        notifyListeners();
      } else {
        _stopCooldown();
      }
    });
  }

  void _stopCooldown() {
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _resendCooldown = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }
}
