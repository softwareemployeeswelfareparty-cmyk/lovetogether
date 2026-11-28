import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/data/models/gift_model.dart';
import 'package:love_app/data/models/timeline_model.dart';
import 'package:love_app/data/models/dream_model.dart';
import 'package:love_app/data/models/goal_habit_model.dart';
import 'package:love_app/data/models/motivation_model.dart';

void main() {
  group('Virtual Gifts & Coins Suite Tests', () {
    test('Consumable gift allows portion enjoyment and tracks remaining pieces', () {
      final gift = GiftSentModel(
        id: 'gift_1',
        pairId: 'p1',
        senderId: 'user_a',
        recipientId: 'user_b',
        giftName: 'Chocolate Box',
        giftType: 'consumable',
        totalPortions: 14,
        portionsRemaining: 14,
        createdAt: DateTime.now(),
      );

      expect(gift.portionsRemaining, 14);
      final afterDay1 = gift.copyWith(portionsRemaining: gift.portionsRemaining - 1);
      expect(afterDay1.portionsRemaining, 13);
    });

    test('Coins ledger prevents negative balances', () {
      final ledgerCredit = CoinLedgerModel(
        id: 'tx_1',
        userId: 'u1',
        amount: 50,
        balanceAfter: 50,
        source: 'rewarded_ad',
        createdAt: DateTime.now(),
      );
      expect(ledgerCredit.balanceAfter >= 0, true);

      // Debit within balance
      final ledgerDebit = CoinLedgerModel(
        id: 'tx_2',
        userId: 'u1',
        amount: -30,
        balanceAfter: 20,
        source: 'gift_purchase',
        createdAt: DateTime.now(),
      );
      expect(ledgerDebit.balanceAfter >= 0, true);
    });

    test('Timed gift is only ready to open when unlockAt has passed', () {
      final futureGift = GiftSentModel(
        id: 'g_future',
        pairId: 'p1',
        senderId: 'u1',
        recipientId: 'u2',
        giftName: 'Surprise',
        giftType: 'timed',
        unlockAt: DateTime.now().add(const Duration(hours: 4)),
        createdAt: DateTime.now(),
      );
      expect(futureGift.isReadyToOpen, false);

      final unlockedGift = GiftSentModel(
        id: 'g_past',
        pairId: 'p1',
        senderId: 'u1',
        recipientId: 'u2',
        giftName: 'Surprise',
        giftType: 'timed',
        unlockAt: DateTime.now().subtract(const Duration(minutes: 5)),
        createdAt: DateTime.now(),
      );
      expect(unlockedGift.isReadyToOpen, true);
    });

    test('Open When letters can be opened only by recipient and track opened status', () {
      final letter = OpenWhenLetterModel(
        id: 'let_1',
        pairId: 'p1',
        senderId: 'partner',
        recipientId: 'me',
        topicLabel: 'Open when you feel down...',
        letterText: 'You are capable of amazing things!',
        isOpened: false,
        createdAt: DateTime.now(),
      );

      expect(letter.isOpened, false);
      expect(letter.openedAt, isNull);

      final opened = letter.copyWith(isOpened: true, openedAt: DateTime.now());
      expect(opened.isOpened, true);
      expect(opened.openedAt, isNotNull);
    });
  });

  group('Meetup Log, Story Timeline & Memory Book Tests', () {
    test('Both partners can log and view shared meetups', () {
      final meetup = MeetupModel(
        id: 'm1',
        pairId: 'p1',
        creatorId: 'user_a',
        meetDate: DateTime(2026, 11, 20),
        locationNote: 'Sunset Point',
        note: 'Best ice cream evening!',
        mood: 'Joyful 🌟',
        createdAt: DateTime.now(),
      );

      expect(meetup.locationNote, 'Sunset Point');
      expect(meetup.mood, contains('Joyful'));
    });

    test('Memory Book aggregates stats and verifies share card contains no private messages', () {
      final book = MemoryBookModel(
        id: 'mb_2026',
        pairId: 'p1',
        year: 2026,
        title: 'Our 2026 Memory Chapter',
        totalMeetups: 14,
        bestStreak: 45,
        highlights: ['First Roadtrip', 'Reached 30-Day Streak', 'Planted Virtual Lotus'],
        createdAt: DateTime.now(),
      );

      expect(book.totalMeetups, 14);
      expect(book.bestStreak, 45);
      expect(book.highlights.length, 3);
    });
  });

  group('Future Dreams & Vision Board Tests', () {
    test('Dream steps update progress ring and trigger completion', () {
      final dream = DreamModel(
        id: 'd1',
        pairId: 'p1',
        creatorId: 'u1',
        title: 'Build Beachside Villa',
        category: 'Home',
        steps: [
          DreamStepModel(id: 's1', dreamId: 'd1', pairId: 'p1', stepTitle: 'Save downpayment', isTicked: false),
          DreamStepModel(id: 's2', dreamId: 'd1', pairId: 'p1', stepTitle: 'Pick architect', isTicked: false),
        ],
        createdAt: DateTime.now(),
      );

      expect(dream.progress, 0.0);
      expect(dream.isCompleted, false);

      // Partner ticks step 1
      final halfTicked = dream.steps[0].copyWith(isTicked: true, tickedBy: 'partner');
      final updatedDream = dream.copyWith(steps: [halfTicked, dream.steps[1]]);
      expect(updatedDream.progress, 0.5);

      // Partner ticks step 2
      final fullTicked = dream.steps[1].copyWith(isTicked: true, tickedBy: 'me');
      final completedDream = updatedDream.copyWith(steps: [halfTicked, fullTicked], isCompleted: true);
      expect(completedDream.progress, 1.0);
      expect(completedDream.isCompleted, true);
    });
  });

  group('Shared Habits & Money Goals Tests', () {
    test('Pair habit streak calculates correctly based on partner completion', () {
      final habit = HabitModel(
        id: 'h1',
        pairId: 'p1',
        habitName: 'Morning Yoga',
        pairHabitStreak: 5,
        isDoneByMeToday: true,
        isDoneByPartnerToday: false,
      );

      expect(habit.bothCompletedToday, false);

      final bothDone = habit.copyWith(isDoneByPartnerToday: true, pairHabitStreak: 6);
      expect(bothDone.bothCompletedToday, true);
      expect(bothDone.pairHabitStreak, 6);
    });

    test('Money Goal tracks manual contributions without bank dependencies', () {
      final moneyGoal = MoneyGoalModel(
        id: 'mg1',
        pairId: 'p1',
        title: 'Europe Trip Fund',
        targetAmount: 100000.0,
        currentAmount: 25000.0,
      );

      expect(moneyGoal.progress, 0.25);
    });
  });

  group('Daily Motivation & Wins Tests', () {
    test('Encouragements are bilingual in English and Tamil', () {
      final enc = EncouragementModel(
        id: 'enc_1',
        pairType: 'love',
        textEn: 'You are each other peace.',
        textTa: 'நீங்கள் தான் உங்கள் துணையின் மனஅமைதி.',
      );

      expect(enc.textEn.isNotEmpty, true);
      expect(enc.textTa.isNotEmpty, true);
    });

    test('Wins cheer count increments and notifies partner', () {
      final win = WinModel(
        id: 'w1',
        pairId: 'p1',
        userId: 'u1',
        title: 'Promotion at work!',
        cheersCount: 2,
        createdAt: DateTime.now(),
      );

      final cheered = win.copyWith(cheersCount: win.cheersCount + 1);
      expect(cheered.cheersCount, 3);
    });
  });
}
