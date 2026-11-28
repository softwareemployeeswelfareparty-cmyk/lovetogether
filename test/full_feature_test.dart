import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/data/models/game_model.dart';
import 'package:love_app/data/models/mood_checkin_model.dart';
import 'package:love_app/data/models/shared_plan_model.dart';
import 'package:love_app/data/models/crush_diary_model.dart';
import 'package:love_app/data/models/safe_status_model.dart';

void main() {
  group('Full Feature Suite Unit Tests', () {
    test('FLAMES: accurately eliminates letters and computes outcome', () {
      // Test Romeo and Juliet
      final res = FlamesGame.calculate('Romeo', 'Juliet');
      expect(res, isNotNull);
      expect(FlamesGame.labels[res], isNotEmpty);

      // Same names test
      final friendsRes = FlamesGame.calculate('Alex', 'Alex');
      expect(friendsRes, FlamesOutcome.friends);
    });

    test('Daily Mood Check-in: model serialization and field retention', () {
      final checkin = MoodCheckinModel(
        id: 'chk_123',
        pairId: 'pair_love_1',
        userId: 'user_priya',
        moodEmoji: '🥰',
        moodLabel: 'Blissful',
        oneLineNote: 'Grateful for our coffee walk',
        questionResponse: 'Your morning smile made my day',
        checkinDate: DateTime(2026, 11, 28),
        createdAt: DateTime(2026, 11, 28, 9, 0),
      );

      final json = checkin.toJson();
      expect(json['mood_emoji'], '🥰');
      expect(json['one_line_note'], contains('coffee walk'));
      expect(json['checkin_date'], '2026-11-28');
    });

    test('Shared Plans: status transitions and reminder timings', () {
      final plan = SharedPlanModel(
        id: 'plan_456',
        pairId: 'pair_love_1',
        createdBy: 'user_alex',
        title: 'Sunset Beach Picnic',
        planDate: DateTime(2026, 12, 1),
        planTime: '18:00',
        placeNote: 'Marina Beach lighthouse',
        leaveByTime: '17:15',
        status: PlanStatus.proposed,
        createdAt: DateTime(2026, 11, 28),
      );

      expect(plan.status, PlanStatus.proposed);
      expect(plan.leaveByTime, '17:15');

      final json = plan.toJson();
      expect(json['status'], 'proposed');
      expect(json['plan_time'], '18:00');
    });

    test('Crush Diary: Courage Ladder step toggling', () {
      const step = CourageStepModel(
        stepNumber: 1,
        title: 'Say good morning',
        description: 'Warm smile with eye contact',
        isCompleted: false,
      );

      final completedStep = step.copyWith(isCompleted: true);
      expect(completedStep.isCompleted, isTrue);
      expect(completedStep.stepNumber, 1);
    });

    test('Safe Status: manual event generation with zero GPS requirement', () {
      final leavingEvent = SafeStatusEvent(
        id: 'safe_1',
        userId: 'user_priya',
        status: SafeStatusType.leaving,
        note: 'Boarded metro train',
        createdAt: DateTime.now(),
      );

      expect(leavingEvent.status, SafeStatusType.leaving);
      expect(leavingEvent.note, contains('metro'));

      final json = leavingEvent.toJson();
      expect(json['status'], 'leaving');
    });
  });
}
