enum SafeStatusType { leaving, reached, cancelled }

class SafeStatusEvent {
  final String id;
  final String userId;
  final SafeStatusType status;
  final String? note;
  final DateTime createdAt;

  SafeStatusEvent({
    required this.id,
    required this.userId,
    required this.status,
    this.note,
    required this.createdAt,
  });

  factory SafeStatusEvent.fromJson(Map<String, dynamic> json) {
    return SafeStatusEvent(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      status: _parseStatus(json['status'] as String?),
      note: json['note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  static SafeStatusType _parseStatus(String? str) {
    switch (str) {
      case 'reached':
        return SafeStatusType.reached;
      case 'cancelled':
        return SafeStatusType.cancelled;
      default:
        return SafeStatusType.leaving;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'status': status.name,
      if (note != null) 'note': note,
    };
  }
}
