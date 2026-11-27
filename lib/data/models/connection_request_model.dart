import '../../config/theme_tokens.dart';

enum ConnectionStatus { pending, accepted, declined }

class ConnectionRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final PairType type;
  final ConnectionStatus status;
  final String? senderName;
  final String? senderHandle;
  final String? senderAvatar;
  final DateTime createdAt;

  ConnectionRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.type,
    required this.status,
    this.senderName,
    this.senderHandle,
    this.senderAvatar,
    required this.createdAt,
  });

  factory ConnectionRequestModel.fromJson(Map<String, dynamic> json) {
    return ConnectionRequestModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      type: (json['type'] as String?) == 'friend' ? PairType.friend : PairType.love,
      status: _parseStatus(json['status'] as String?),
      senderName: json['profiles']?['display_name'] as String? ?? json['sender_name'] as String?,
      senderHandle: json['profiles']?['handle'] as String? ?? json['sender_handle'] as String?,
      senderAvatar: json['profiles']?['avatar_url'] as String? ?? json['sender_avatar'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  static ConnectionStatus _parseStatus(String? status) {
    switch (status) {
      case 'accepted':
        return ConnectionStatus.accepted;
      case 'declined':
        return ConnectionStatus.declined;
      default:
        return ConnectionStatus.pending;
    }
  }
}
