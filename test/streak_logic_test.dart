import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/config/theme_tokens.dart';
import 'package:love_app/data/models/task_challenge_model.dart';
import 'package:love_app/data/seed/tasks_seed_data.dart';

void main() {
  group('Streak & 30-Day Tasks Logic Tests', () {
    test('Love tasks seed has exactly 30 distinct tasks spanning all categories', () {
      final tasks = TasksSeedData.getLoveTasks();
      expect(tasks.length, 30);

      // Verify all day numbers from 1 to 30 exist uniquely
      final days = tasks.map((t) => t.dayNumber).toSet();
      expect(days.length, 30);
      for (int i = 1; i <= 30; i++) {
        expect(days.contains(i), isTrue);
      }

      // Verify category varieties
      final categories = tasks.map((t) => t.category).toSet();
      expect(categories.contains(TaskCategory.question), isTrue);
      expect(categories.contains(TaskCategory.quiz), isTrue);
      expect(categories.contains(TaskCategory.learningCard), isTrue);
      expect(categories.contains(TaskCategory.miniGame), isTrue);
      expect(categories.contains(TaskCategory.activity), isTrue);
    });

    test('Friend tasks seed has exactly 30 distinct tasks with friend theme', () {
      final tasks = TasksSeedData.getFriendTasks();
      expect(tasks.length, 30);

      final days = tasks.map((t) => t.dayNumber).toSet();
      expect(days.length, 30);

      // Ensure types are strictly friend
      for (final t in tasks) {
        expect(t.type, PairType.friend);
      }
    });

    test('Task isBothCompleted requires both isCompletedByMe and isCompletedByPartner', () {
      final task = TaskChallengeModel(
        id: 't1',
        dayNumber: 1,
        type: PairType.love,
        category: TaskCategory.question,
        title: 'Title',
        description: 'Desc',
        contentData: {},
        isCompletedByMe: true,
        isCompletedByPartner: false,
      );

      expect(task.isBothCompleted, isFalse);

      final bothDone = task.copyWith(isCompletedByPartner: true);
      expect(bothDone.isBothCompleted, isTrue);
    });
  });
}
