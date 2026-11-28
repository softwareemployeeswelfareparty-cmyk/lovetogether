import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/theme_tokens.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/animated_mesh_gradient.dart';
import '../../core/widgets/glass_card.dart';
import 'notification_permission_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final PairType initialType;
  final VoidCallback onComplete;

  const ProfileSetupScreen({
    super.key,
    required this.initialType,
    required this.onComplete,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _handleController = TextEditingController();
  int _selectedAvatarIndex = 0;

  final List<String> _avatarEmojis = ['🌸', '🦊', '✨', '🌙', '🍓', '🥑', '🧸', '🚀'];

  @override
  void initState() {
    super.initState();
    _handleController.text = IdGenerator.generateHandle();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _handleController.dispose();
    super.dispose();
  }

  void _onNameChanged(String val) {
    if (val.trim().isNotEmpty && _handleController.text.startsWith('@user_')) {
      setState(() {
        _handleController.text = IdGenerator.generateHandle(val.trim());
      });
    }
  }

  void _regenerateHandle() {
    HapticFeedback.lightImpact();
    setState(() {
      _handleController.text = IdGenerator.generateHandle(_nameController.text.trim());
    });
  }

  void _continue() {
    HapticFeedback.lightImpact();
    final name = _nameController.text.trim().isEmpty ? 'Partner' : _nameController.text.trim();
    String handle = _handleController.text.trim();
    if (!handle.startsWith('@')) handle = '@$handle';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationPermissionScreen(
          userName: name,
          userHandle: handle,
          avatarEmoji: _avatarEmojis[_selectedAvatarIndex],
          initialType: widget.initialType,
          onComplete: widget.onComplete,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(widget.initialType);
    final handleText = _handleController.text.trim().isEmpty
        ? '@user'
        : (_handleController.text.trim().startsWith('@')
            ? _handleController.text.trim()
            : '@${_handleController.text.trim()}');
    final inviteLink = IdGenerator.buildInviteLink(handleText);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: AnimatedMeshGradientBackground(
        pairType: widget.initialType,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Avatar Picker
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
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
                        child: Center(
                          child: Text(
                            _avatarEmojis[_selectedAvatarIndex],
                            style: const TextStyle(fontSize: 48),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.edit_rounded, color: tokens.primary, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Avatar Horizontal Scroll
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _avatarEmojis.length,
                    itemBuilder: (context, i) {
                      final isSelected = i == _selectedAvatarIndex;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedAvatarIndex = i);
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? tokens.primary.withOpacity(0.3) : Colors.white.withOpacity(0.06),
                            border: Border.all(
                              color: isSelected ? tokens.primary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(_avatarEmojis[i], style: const TextStyle(fontSize: 22)),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Profile Fields Card
                GlassCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Display Name',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        decoration: InputDecoration(
                          hintText: 'e.g. Alex or Taylor',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.2),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.surfaceBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.primary, width: 2),
                          ),
                        ),
                        onChanged: _onNameChanged,
                      ),
                      const SizedBox(height: 20),

                      // Custom Unique ID / Handle
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Your Unique Handle / ID',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white70),
                            label: const Text('Auto', style: TextStyle(color: Colors.white70, fontSize: 12)),
                            onPressed: _regenerateHandle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: _handleController,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.alternate_email_rounded, color: tokens.primary, size: 20),
                          hintText: '@your_unique_name',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                          helperText: 'Your partner uses this exact handle to connect with you.',
                          helperStyle: TextStyle(color: tokens.textSecondary.withOpacity(0.8), fontSize: 11),
                          filled: true,
                          fillColor: Colors.black.withOpacity(0.2),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.surfaceBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: tokens.primary, width: 2),
                          ),
                        ),
                        onChanged: (v) => setState(() {}),
                      ),
                      const SizedBox(height: 16),

                      // Shareable Invite Link Preview
                      const Text(
                        'Your Shareable Invite Link',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: tokens.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: tokens.primary.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.link_rounded, color: Colors.white70, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                inviteLink,
                                style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 18),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: inviteLink));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Invite link copied to clipboard!')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Continue Button
                ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Save & Next', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
