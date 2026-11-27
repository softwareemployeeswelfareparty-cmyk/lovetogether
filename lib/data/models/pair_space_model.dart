import '../../config/theme_tokens.dart';
import 'profile_model.dart';

class PairSpaceModel {
  final String id;
  final PairType type;
  final ProfileModel partner;
  final int currentStreak;
  final int bestStreak;
  final bool isAtRisk;
  final DateTime createdAt;

  PairSpaceModel({
    required this.id,
    required this.type,
    required this.partner,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.isAtRisk = false,
    required this.createdAt,
  });

  PairSpaceModel copyWith({
    String? id,
    PairType? type,
    ProfileModel? partner,
    int? currentStreak,
    int? bestStreak,
    bool? isAtRisk,
    DateTime? createdAt,
  }) {
    return PairSpaceModel(
      id: id ?? this.id,
      type: type ?? this.type,
      partner: partner ?? this.partner,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      isAtRisk: isAtRisk ?? this.isAtRisk,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
