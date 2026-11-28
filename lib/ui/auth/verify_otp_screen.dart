import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/repositories/auth_repository.dart';

class VerifyOtpScreen extends StatefulWidget {
  final AuthRepository authRepo;

  const VerifyOtpScreen({super.key, required this.authRepo});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _otpController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if (code.length < 6) return;

    setState(() => _isVerifying = true);
    HapticFeedback.lightImpact();

    final success = await widget.authRepo.verifyOtp(code);
    setState(() => _isVerifying = false);

    if (success && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    const tokens = AppThemeTokens.love;
    final isTa = widget.authRepo.isTamil;
    final email = widget.authRepo.pendingEmail ?? 'your email';

    return Scaffold(
      appBar: AppBar(
        title: Text(isTa ? 'மின்னஞ்சலைச் சரிபார்க்கவும்' : 'Verify Email'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: PairType.love,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Verification Shield Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: tokens.accentGradient,
                      boxShadow: [
                        BoxShadow(
                          color: tokens.primary.withOpacity(0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mark_email_read_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    isTa ? 'மின்னஞ்சலை சரிபார்க்கவும்' : 'Check Your Inbox',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isTa
                        ? 'சரிபார்ப்புக் குறியீடு அனுப்பப்பட்ட மின்னஞ்சல்:\n$email'
                        : 'We sent a verification code to:\n$email',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: tokens.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Card
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Error banner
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

                        // OTP Text Field (supports both 6 and 8 digit tokens)
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(8),
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 6,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: '6-8 DIGIT OTP',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.25),
                              fontSize: 16,
                              letterSpacing: 2,
                            ),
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
                          onChanged: (val) {
                            final clean = val.replaceAll(RegExp(r'\D'), '');
                            if (clean != val) {
                              _otpController.text = clean;
                              _otpController.selection = TextSelection.fromPosition(
                                TextPosition(offset: clean.length),
                              );
                            }
                            if (clean.length == 8) {
                              _verify();
                            }
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isTa
                              ? 'குறிப்பு: மின்னஞ்சலில் குறியீடு இரண்டு வரிகளாக இருந்தால் அனைத்து 8 இலக்கங்களையும் உள்ளிடவும்.'
                              : 'Note: If the code in your email wraps onto 2 lines, please enter all 8 digits.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.textSecondary.withOpacity(0.8),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Verify Button
                        ElevatedButton(
                          onPressed: (_isVerifying || _otpController.text.trim().length < 6)
                              ? null
                              : _verify,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tokens.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isVerifying
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  isTa
                                      ? (widget.authRepo.isSignUpMode
                                          ? 'சரிபார்த்து கணக்கைத் தொடங்கு'
                                          : 'சரிபார்த்து உள்நுழைக')
                                      : (widget.authRepo.isSignUpMode
                                          ? 'Verify OTP & Complete Sign Up'
                                          : 'Verify OTP & Sign In'),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                        ),
                        const SizedBox(height: 16),

                        // Resend Countdown
                        ListenableBuilder(
                          listenable: widget.authRepo,
                          builder: (context, _) {
                            final canResend = widget.authRepo.canResendOtp;
                            final cooldown = widget.authRepo.resendCooldown;

                            if (canResend) {
                              return TextButton(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  widget.authRepo.resendOtp();
                                },
                                child: Text(
                                  isTa ? 'OTP-ஐ மீண்டும் அனுப்புக' : 'Resend OTP Code',
                                  style: TextStyle(
                                    color: tokens.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              );
                            }

                            return Text(
                              isTa ? 'மறுமுறை அனுப்ப ${cooldown}s' : 'Resend code in ${cooldown}s',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: tokens.textSecondary.withOpacity(0.8),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
