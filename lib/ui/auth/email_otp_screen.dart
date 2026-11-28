import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/auth_repository.dart';
import 'verify_otp_screen.dart';

class EmailOtpScreen extends StatefulWidget {
  final AuthRepository authRepo;
  final VoidCallback onGuestContinue;

  const EmailOtpScreen({
    super.key,
    required this.authRepo,
    required this.onGuestContinue,
  });

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isSignUp = true;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.authRepo.isSignUpMode;
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    final success = await widget.authRepo.sendEmailOtp(email, isSignUp: _isSignUp);
    setState(() => _isLoading = false);

    if (success && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(authRepo: widget.authRepo),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const tokens = AppThemeTokens.love;
    final isTa = widget.authRepo.isTamil;

    return Scaffold(
      body: AnimatedMeshGradientBackground(
        pairType: PairType.love,
        child: SafeArea(
          child: Stack(
            children: [
              // Language Toggle in Top-Right
              Positioned(
                top: 12,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: tokens.surfaceBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.authRepo.setLanguage('en');
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: !isTa ? tokens.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'EN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: !isTa ? Colors.white : tokens.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.authRepo.setLanguage('ta');
                          setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isTa ? tokens.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'தமிழ்',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isTa ? Colors.white : tokens.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Main Form Content
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      // Heart Logo
                      Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: tokens.accentGradient,
                          boxShadow: [
                            BoxShadow(
                              color: tokens.primary.withOpacity(0.5),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 46,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Header
                      Text(
                        isTa ? 'அன்பும் நட்பும் என்றும் இணைந்திருக்க' : 'Stay Close, Every Day',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTa
                            ? 'காதலர்கள் மற்றும் நண்பர்களுக்கான தினசரி தொடர்ச்சி, விளையாட்டுகள் & பகிரப்பட்ட இசை.'
                            : 'Streaks, tasks, mini-games & shared music\nfor couples and best friends.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: tokens.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Glass Input Card
                      GlassCard(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Control: Sign Up vs Sign In
                            Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: tokens.surfaceBorder),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() => _isSignUp = true);
                                        widget.authRepo.setSignUpMode(true);
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(
                                          color: _isSignUp ? tokens.primary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isTa ? 'புதிய கணக்கு' : 'Sign Up',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: _isSignUp ? Colors.white : tokens.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        setState(() => _isSignUp = false);
                                        widget.authRepo.setSignUpMode(false);
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(
                                          color: !_isSignUp ? tokens.primary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isTa ? 'உள்நுழைவு' : 'Sign In',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                            color: !_isSignUp ? Colors.white : tokens.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Text(
                              isTa
                                  ? (_isSignUp ? 'மின்னஞ்சல் OTP வழி பதிவு' : 'மின்னஞ்சல் OTP வழி உள்நுழைவு')
                                  : (_isSignUp ? 'Sign Up with Email OTP' : 'Sign In with Email OTP'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              isTa
                                  ? (_isSignUp
                                      ? 'கடவுச்சொல் தேவையில்லை. உங்கள் மின்னஞ்சலுக்கு வரும் OTP குறியீட்டை உள்ளிட்டு கணக்கு தொடங்கவும்.'
                                      : 'உங்கள் மின்னஞ்சலுக்கு வரும் OTP குறியீட்டை உள்ளிட்டு கணக்கில் நுழையவும்.')
                                  : (_isSignUp
                                      ? 'Enter your email to receive an OTP code to create your account. No password needed.'
                                      : 'Enter your email to receive a login verification code.'),
                              style: TextStyle(
                                fontSize: 13,
                                color: tokens.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Error Banner
                            ListenableBuilder(
                              listenable: widget.authRepo,
                              builder: (context, _) {
                                final err = widget.authRepo.errorMessage;
                                if (err == null) return const SizedBox.shrink();
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          err,
                                          style: const TextStyle(color: Colors.white, fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            // Email Field
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'name@example.com',
                                hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                                prefixIcon: Icon(Icons.email_outlined, color: tokens.textSecondary),
                                filled: true,
                                fillColor: Colors.black.withOpacity(0.2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: tokens.surfaceBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: tokens.surfaceBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(color: tokens.primary, width: 2),
                                ),
                              ),
                              onSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 20),

                            // Send OTP Button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tokens.primary,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : Text(
                                      isTa
                                          ? (_isSignUp ? 'OTP குறியீடு அனுப்புக' : 'உள்நுழைவு OTP அனுப்புக')
                                          : (_isSignUp ? 'Send Sign Up OTP Code' : 'Send Login OTP Code'),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Continue as Guest Option
                      OutlinedButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          widget.onGuestContinue();
                        },
                        icon: const Icon(Icons.explore_outlined, size: 20),
                        label: Text(isTa ? 'விருந்தினராக தொடரவும் (Preview UI)' : 'Continue as Guest (Preview UI)'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: tokens.textSecondary,
                          side: BorderSide(color: tokens.surfaceBorder),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isTa
                            ? 'விருந்தினர் முறை மாதிரித் தரவைப் பயன்படுத்துகிறது. உண்மையான கணக்கிற்குள் கசியாது.'
                            : 'Guest mode uses sample data. Never leaks into real accounts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: tokens.textSecondary.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
