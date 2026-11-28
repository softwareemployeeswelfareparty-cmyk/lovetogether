import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';

class ConnectStepScreen extends StatefulWidget {
  final String userName;
  final String userHandle;
  final String avatarEmoji;
  final PairType initialType;
  final VoidCallback onComplete;

  const ConnectStepScreen({
    super.key,
    required this.userName,
    required this.userHandle,
    required this.avatarEmoji,
    required this.initialType,
    required this.onComplete,
  });

  @override
  State<ConnectStepScreen> createState() => _ConnectStepScreenState();
}

class _ConnectStepScreenState extends State<ConnectStepScreen> {
  final _handleController = TextEditingController();
  bool _isSending = false;
  String? _statusMessage;

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  void _shareLink() {
    HapticFeedback.lightImpact();
    final link = IdGenerator.buildInviteLink(widget.userHandle);
    final isLove = widget.initialType == PairType.love;
    final isCrush = widget.initialType == PairType.crush;
    final typeName = isLove ? 'couple space' : (isCrush ? 'crush space' : 'bestie space');

    Share.share(
      'Connect with me on Love app! Let\'s build our daily streak in our private $typeName: $link',
      subject: 'Connect with me on Love',
    );
  }

  Future<void> _sendRequest() async {
    final target = _handleController.text.trim();
    if (target.isEmpty) return;

    setState(() {
      _isSending = true;
      _statusMessage = null;
    });

    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 600));

    setState(() {
      _isSending = false;
      _statusMessage = 'Request sent to $target! You will be connected once they accept.';
    });

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.initialType);
    final inviteLink = IdGenerator.buildInviteLink(widget.userHandle);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect with Partner'),
        actions: [
          TextButton(
            onPressed: widget.onComplete,
            child: Text(
              'Skip for now',
              style: TextStyle(color: tokens.textSecondary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.initialType,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Text(
                  widget.initialType == PairType.love
                      ? 'Invite Your Partner'
                      : 'Invite Your Bestie',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Strict Privacy: Users can only connect via exact unique handle or invite link. No public directory exists.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: tokens.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 28),

                // Share Invite Link Card
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.share_rounded, color: tokens.primary, size: 22),
                          const SizedBox(width: 10),
                          const Text(
                            'Option 1: Share Your Link',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: tokens.surfaceBorder),
                        ),
                        child: Text(
                          inviteLink,
                          style: TextStyle(fontSize: 13, color: tokens.textSecondary, fontFamily: 'monospace'),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _shareLink,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Share Invite Link'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tokens.primary,
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Enter Partner Handle Card
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person_add_alt_1_rounded, color: tokens.secondary, size: 22),
                          const SizedBox(width: 10),
                          const Text(
                            'Option 2: Enter Their Handle',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _handleController,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: '@partner_handle',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          prefixIcon: Icon(Icons.alternate_email_rounded, color: tokens.textSecondary),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.2),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.surfaceBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.secondary, width: 2),
                          ),
                        ),
                      ),
                      if (_statusMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _statusMessage!,
                          style: TextStyle(fontSize: 13, color: tokens.accent, fontWeight: FontWeight.w600),
                        ),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _isSending ? null : _sendRequest,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: tokens.secondary, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text('Send Connection Request', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Finish Button
                ElevatedButton(
                  onPressed: widget.onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Enter App & Explore', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
