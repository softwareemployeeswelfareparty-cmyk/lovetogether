import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/glass_card.dart';
import '../../data/models/connection_request_model.dart';
import '../../data/repositories/app_repository.dart';
import '../home/guest_banner.dart';

class ConnectionRequestsScreen extends StatefulWidget {
  final AppRepository appRepo;

  const ConnectionRequestsScreen({super.key, required this.appRepo});

  @override
  State<ConnectionRequestsScreen> createState() => _ConnectionRequestsScreenState();
}

class _ConnectionRequestsScreenState extends State<ConnectionRequestsScreen> {
  final _handleController = TextEditingController();
  PairType _selectedType = PairType.love;
  bool _isSending = false;

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    var handle = _handleController.text.trim();
    if (handle.isEmpty) return;
    if (!handle.startsWith('@')) handle = '@$handle';

    if (widget.appRepo.isGuest) {
      GuestBanner.showSignUpPrompt(context, onSignUp: () {
        Navigator.of(context).popUntil((r) => r.isFirst);
      });
      return;
    }

    setState(() => _isSending = true);
    HapticFeedback.lightImpact();

    try {
      await widget.appRepo.sendConnectionRequest(targetHandle: handle, type: _selectedType);
      _handleController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _selectedType == PairType.crush
                  ? 'Private Crush request sent to $handle!'
                  : 'Connection request sent to $handle!',
            ),
            backgroundColor: AppThemeTokens.of(_selectedType).primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _shareMyLink() {
    final handle = widget.appRepo.currentUserProfile?.handle ?? '@user';
    final link = IdGenerator.buildInviteLink(handle);
    final isTa = widget.appRepo.isTamil;
    final msg = isTa
        ? 'ஹாய்! Love & Friends ஆப்பில் என்னுடன் இணைந்து நமது விர்ச்சுவல் செடியை வளர்க்கவும், பாடல்களை ஒன்றாகக் கேட்கவும் இந்த லிங்கைத் திறக்கவும்: $link'
        : 'Hey! Join me on Love & Friends to grow our shared pet, complete daily tasks, and listen to music together: $link';
    Share.share(msg);
  }

  void _showReportDialog(String userId, String userName) {
    String selectedReason = 'Inappropriate content / behavior';
    final detailsController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF2C0924),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Report $userName', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select a reason for this report:', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: selectedReason,
                isExpanded: true,
                dropdownColor: const Color(0xFF1E071A),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                underline: Container(height: 1, color: Colors.white24),
                items: [
                  'Inappropriate content / behavior',
                  'Harassment or unwanted contact',
                  'Spam or fake profile',
                  'Other safety concern',
                ].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => selectedReason = val);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Additional details (optional)',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.3),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                HapticFeedback.lightImpact();
                await widget.appRepo.reportUser(
                  userId: userId,
                  reason: selectedReason,
                  details: detailsController.text.trim(),
                );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Report submitted. Our safety team will review it.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Submit Report'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAcceptRequest(ConnectionRequestModel req) {
    if (req.type == PairType.crush) {
      // For Crush mode, offer privacy disclosure choice
      showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF1A1230),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: const [
                  Icon(Icons.wb_twilight_rounded, color: Color(0xFFA29BFE), size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Accept Crush Request',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'A Crush request has been received. Accepting transforms this into an active connection where feelings, songs, and moments can be explored.',
                style: TextStyle(color: Color(0xFFE5DEFF), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  HapticFeedback.lightImpact();
                  await widget.appRepo.acceptConnectionRequest(req.id);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA29BFE),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Accept & Connect Space',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Review Later', style: TextStyle(color: Colors.white60)),
              ),
            ],
          ),
        ),
      );
    } else {
      widget.appRepo.acceptConnectionRequest(req.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(_selectedType);
    final requests = widget.appRepo.pendingRequests;
    final spaces = widget.appRepo.pairSpaces;

    return Scaffold(
      backgroundColor: const Color(0xFF140816),
      appBar: AppBar(
        title: const Text('Connections & Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share invite link',
            onPressed: _shareMyLink,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Quick WhatsApp Invite Card
            GlassCard(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              backgroundColor: const Color(0xFF25D366).withOpacity(0.15),
              borderColor: const Color(0xFF25D366).withOpacity(0.4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF25D366),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.share_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.appRepo.isTamil ? 'WhatsApp-ல் அழைக்கவும்' : 'Invite via WhatsApp',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                        ),
                        Text(
                          widget.appRepo.isTamil
                              ? 'ஒரே கிளிக்கில் உங்கள் பார்ட்னருக்கு நேரடி அழைப்பு அனுப்பலாம்.'
                              : 'Send an instant 1-tap invite link to your partner.',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _shareMyLink,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(widget.appRepo.isTamil ? 'அழை' : 'Invite'),
                  ),
                ],
              ),
            ),

            // Add New Connection Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Connect with Someone New',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Enter their exact handle. Search by name is intentionally blocked for strict privacy.',
                    style: TextStyle(fontSize: 13, color: Colors.white60, height: 1.35),
                  ),
                  const SizedBox(height: 16),

                  // Connection Mode Toggle: Love, Friend, or Crush
                  Row(
                    children: [
                      _buildTypeToggleItem(
                        type: PairType.love,
                        label: 'Love',
                        icon: Icons.favorite_rounded,
                        color: const Color(0xFFFF3366),
                      ),
                      const SizedBox(width: 8),
                      _buildTypeToggleItem(
                        type: PairType.friend,
                        label: 'Friend',
                        icon: Icons.auto_awesome_rounded,
                        color: const Color(0xFF6C5CE7),
                      ),
                      const SizedBox(width: 8),
                      _buildTypeToggleItem(
                        type: PairType.crush,
                        label: 'Crush',
                        icon: Icons.wb_twilight_rounded,
                        color: const Color(0xFFA29BFE),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Handle input
                  TextField(
                    controller: _handleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: '@unique_handle',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                      prefixIcon: const Icon(Icons.alternate_email_rounded, color: Colors.white60),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.25),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 14),

                  ElevatedButton(
                    onPressed: _isSending ? null : _sendRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            _selectedType == PairType.crush
                                ? 'Send Private Crush Request'
                                : 'Send Connection Request',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Pending Connection Requests Section
            if (requests.isNotEmpty) ...[
              Row(
                children: [
                  const Text(
                    'Pending Requests',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: tokens.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${requests.length}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...requests.map((req) {
                final reqTokens = AppThemeTokens.of(req.type);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: reqTokens.primary.withOpacity(0.3),
                              child: Text(
                                req.senderAvatar ?? '👤',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.senderName ?? 'User',
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                                  ),
                                  Text(
                                    req.senderHandle ?? '@partner',
                                    style: const TextStyle(fontSize: 13, color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: reqTokens.primary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${req.type.name.toUpperCase()} REQUEST',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: reqTokens.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _handleAcceptRequest(req),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: reqTokens.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Accept & Connect', style: TextStyle(fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () async {
                                HapticFeedback.lightImpact();
                                await widget.appRepo.declineConnectionRequest(req.id);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white70,
                                side: const BorderSide(color: Colors.white24),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Decline'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],

            // Active Connections Section (with Block, Report & Remove)
            const Text(
              'Active Connections',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 12),
            if (spaces.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No active connections yet. Share your invite link or enter a handle above!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                ),
              ),
            ...spaces.map((sp) {
              final spTokens = AppThemeTokens.of(sp.type);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: spTokens.primary.withOpacity(0.3),
                        ),
                        child: Icon(
                          spTokens.themeIcon,
                          color: spTokens.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sp.partner.displayName,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
                            ),
                            Text(
                              sp.partner.handle,
                              style: const TextStyle(fontSize: 12, color: Colors.white60),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert_rounded, color: Colors.white60),
                        color: const Color(0xFF2C0924),
                        onSelected: (val) async {
                          if (val == 'remove') {
                            await widget.appRepo.removeConnection(sp.id);
                          } else if (val == 'block') {
                            await widget.appRepo.blockUser(sp.partner.id);
                          } else if (val == 'report') {
                            _showReportDialog(sp.partner.id, sp.partner.displayName);
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Remove Connection', style: TextStyle(color: Colors.white)),
                          ),
                          const PopupMenuItem(
                            value: 'report',
                            child: Text('Report User', style: TextStyle(color: Colors.amberAccent)),
                          ),
                          const PopupMenuItem(
                            value: 'block',
                            child: Text('Block User', style: TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggleItem({
    required PairType type,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedType = type);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.3) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : Colors.white12,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? color : Colors.white60, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
