import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/theme_tokens.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/glass_card.dart';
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
  bool _isLove = true;
  bool _isSending = false;

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    final handle = _handleController.text.trim();
    if (handle.isEmpty) return;

    if (widget.appRepo.isGuest) {
      GuestBanner.showSignUpPrompt(context, onSignUp: () {
        Navigator.of(context).popUntil((r) => r.isFirst);
      });
      return;
    }

    setState(() => _isSending = true);
    HapticFeedback.lightImpact();

    try {
      await widget.appRepo.sendConnectionRequest(targetHandle: handle, isLove: _isLove);
      _handleController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request sent to $handle!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _shareMyLink() {
    final handle = widget.appRepo.currentUserProfile?.handle ?? '@user';
    final link = IdGenerator.buildInviteLink(handle);
    Share.share('Connect with me on Love app: $link');
  }

  @override
  Widget build(BuildContext context) {
    const tokens = AppThemeTokens.love;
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

                  // Connection Mode Toggle: Love vs Friend
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isLove = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _isLove ? const Color(0xFFFF3366).withOpacity(0.3) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _isLove ? const Color(0xFFFF3366) : Colors.white12,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.favorite_rounded, color: Color(0xFFFF3366), size: 18),
                                SizedBox(width: 6),
                                Text('Love Space', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _isLove = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !_isLove ? const Color(0xFF6C5CE7).withOpacity(0.3) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: !_isLove ? const Color(0xFF6C5CE7) : Colors.white12,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.auto_awesome_rounded, color: Color(0xFF6C5CE7), size: 18),
                                SizedBox(width: 6),
                                Text('Friend Space', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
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
                      backgroundColor: _isLove ? const Color(0xFFFF3366) : const Color(0xFF6C5CE7),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSending
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white))
                        : const Text('Send Invitation Request', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Pending Received Requests Section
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
                    color: requests.isNotEmpty ? Colors.redAccent : Colors.white12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${requests.length}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (requests.isEmpty) ...[
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No pending requests right now.',
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                  ),
                ),
              ),
            ] else ...[
              ...requests.map((req) {
                final isLoveReq = req.type == PairType.love;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isLoveReq ? const Color(0xFFFF3366).withOpacity(0.3) : const Color(0xFF6C5CE7).withOpacity(0.3),
                              ),
                              child: Icon(
                                isLoveReq ? Icons.favorite_rounded : Icons.auto_awesome_rounded,
                                color: isLoveReq ? const Color(0xFFFF3366) : const Color(0xFF6C5CE7),
                                size: 20,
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
                                color: isLoveReq ? const Color(0xFFFF3366).withOpacity(0.2) : const Color(0xFF6C5CE7).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isLoveReq ? 'LOVE REQUEST' : 'FRIEND REQUEST',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isLoveReq ? const Color(0xFFFF758C) : const Color(0xFF00CEC9),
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
                                onPressed: () async {
                                  HapticFeedback.lightImpact();
                                  await widget.appRepo.acceptConnectionRequest(req.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isLoveReq ? const Color(0xFFFF3366) : const Color(0xFF6C5CE7),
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
            ],
            const SizedBox(height: 28),

            // Active Connections Section (with Block & Remove)
            const Text(
              'Active Connections',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 12),
            ...spaces.map((sp) {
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
                          color: sp.type == PairType.love ? const Color(0xFFFF3366).withOpacity(0.3) : const Color(0xFF6C5CE7).withOpacity(0.3),
                        ),
                        child: Icon(
                          sp.type == PairType.love ? Icons.favorite_rounded : Icons.auto_awesome_rounded,
                          color: sp.type == PairType.love ? const Color(0xFFFF3366) : const Color(0xFF6C5CE7),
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
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Remove Connection', style: TextStyle(color: Colors.white)),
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
}
