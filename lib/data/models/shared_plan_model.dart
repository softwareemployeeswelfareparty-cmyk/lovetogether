enum PlanStatus { proposed, accepted, declined, counter }

class SharedPlanModel {
  final String id;
  final String pairId;
  final String createdBy;
  final String title;
  final DateTime planDate;
  final String planTime;
  final String? placeNote;
  final String? leaveByTime;
  final PlanStatus status;
  final String? counterTime;
  final String? reflectionNote;
  final DateTime createdAt;

  SharedPlanModel({
    required this.id,
    required this.pairId,
    required this.createdBy,
    required this.title,
    required this.planDate,
    required this.planTime,
    this.placeNote,
    this.leaveByTime,
    this.status = PlanStatus.proposed,
    this.counterTime,
    this.reflectionNote,
    required this.createdAt,
  });

  factory SharedPlanModel.fromJson(Map<String, dynamic> json) {
    return SharedPlanModel(
      id: json['id'] as String,
      pairId: json['pair_id'] as String,
      createdBy: json['created_by'] as String,
      title: json['title'] as String,
      planDate: json['plan_date'] != null
          ? DateTime.parse(json['plan_date'] as String)
          : DateTime.now(),
      planTime: json['plan_time'] as String? ?? '18:00',
      placeNote: json['place_note'] as String?,
      leaveByTime: json['leave_by_time'] as String?,
      status: _parseStatus(json['status'] as String?),
      counterTime: json['counter_time'] as String?,
      reflectionNote: json['reflection_note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  static PlanStatus _parseStatus(String? str) {
    switch (str) {
      case 'accepted':
        return PlanStatus.accepted;
      case 'declined':
        return PlanStatus.declined;
      case 'counter':
        return PlanStatus.counter;
      default:
        return PlanStatus.proposed;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'pair_id': pairId,
      'created_by': createdBy,
      'title': title,
      'plan_date': planDate.toIso8601String().split('T').first,
      'plan_time': planTime,
      if (placeNote != null) 'place_note': placeNote,
      if (leaveByTime != null) 'leave_by_time': leaveByTime,
      'status': status.name,
      if (counterTime != null) 'counter_time': counterTime,
      if (reflectionNote != null) 'reflection_note': reflectionNote,
    };
  }
}
