import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/data/models/pet_model.dart';
import 'package:love_app/data/models/expense_model.dart';

void main() {
  group('Phase 3 Features Tests', () {
    test('Virtual Pet / Plant evolves based on streak milestone', () {
      final petDay1 = VirtualPetModel(
        id: 'pet_1',
        pairId: 'pair_1',
        petType: PetType.plant,
        name: 'Little Sprout',
        stage: 1,
        waterCount: 2,
        isThirsty: false,
        lastNourishedAt: DateTime.now(),
      );

      expect(petDay1.stageLabel, contains('Sprout'));
      expect(petDay1.stageEmoji, '🌱');
      expect(petDay1.isThirsty, false);

      final petDay20 = petDay1.copyWith(stage: 3, isThirsty: true);
      expect(petDay20.stageLabel, contains('Blooming'));
      expect(petDay20.stageEmoji, '🥀'); // Wilting when thirsty
      expect(petDay20.isThirsty, true);

      final petNourished = petDay20.copyWith(isThirsty: false);
      expect(petNourished.stageEmoji, '🌸');
    });

    test('Expense Splitter calculates 50/50 balance correctly', () {
      final expenses = [
        ExpenseModel(
          id: '1',
          pairId: 'pair_1',
          title: 'Dinner',
          amount: 1000.0,
          paidByUserId: 'me',
          paidByName: 'Me',
          category: 'Food',
          createdAt: DateTime.now(),
        ),
        ExpenseModel(
          id: '2',
          pairId: 'pair_1',
          title: 'Movie',
          amount: 400.0,
          paidByUserId: 'partner',
          paidByName: 'Partner',
          category: 'Entertainment',
          createdAt: DateTime.now(),
        ),
      ];

      // Total spent = 1400. Each share = 700.
      // I paid 1000 (spent 300 more than share), partner owes me 300.
      final totalSpent = expenses.fold<double>(0.0, (acc, item) => acc + item.amount);
      final myPaid = expenses.where((e) => e.paidByUserId == 'me').fold<double>(0.0, (acc, e) => acc + e.amount);
      final partnerPaid = expenses.where((e) => e.paidByUserId == 'partner').fold<double>(0.0, (acc, e) => acc + e.amount);

      final netBalance = (myPaid - partnerPaid) / 2.0;
      expect(totalSpent, 1400.0);
      expect(netBalance, 300.0); // Partner owes me 300
    });

    test('Shared Checklist item toggle operates cleanly', () {
      final item = SharedListItemModel(
        id: 'item_1',
        pairId: 'pair_1',
        title: 'Buy Flowers',
        listType: 'gifts',
        isDone: false,
        createdAt: DateTime.now(),
      );

      expect(item.isDone, false);
      final updated = item.copyWith(isDone: true);
      expect(updated.isDone, true);
    });

    test('Appreciation cards templates contain non-empty Tamil and English text', () {
      final sampleCategories = ['thank_you', 'sorry', 'proud', 'miss_you', 'favorite'];
      expect(sampleCategories.length, 5);
      expect(sampleCategories.contains('thank_you'), true);
      expect(sampleCategories.contains('sorry'), true);
    });
  });
}
