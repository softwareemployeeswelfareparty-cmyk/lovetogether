import 'package:flutter_test/flutter_test.dart';
import 'package:love_app/data/models/pet_model.dart';
import 'package:love_app/data/data_sources/dummy_data_source.dart';

void main() {
  group('Virtual Pet & Plant Feature Tests (Item 1)', () {
    test('Pet grows strictly at milestones: Day 7, Day 30, Day 100', () {
      expect(VirtualPetModel.stageFromStreak(1), 1);
      expect(VirtualPetModel.stageFromStreak(6), 1);
      expect(VirtualPetModel.stageFromStreak(7), 2);
      expect(VirtualPetModel.stageFromStreak(29), 2);
      expect(VirtualPetModel.stageFromStreak(30), 3);
      expect(VirtualPetModel.stageFromStreak(99), 3);
      expect(VirtualPetModel.stageFromStreak(100), 4);
      expect(VirtualPetModel.stageFromStreak(150), 4);
    });

    test('Skins unlock via milestone streak days', () {
      final skinsDay1 = VirtualPetModel.availableSkinsForStreak(1);
      expect(skinsDay1, ['default']);

      final skinsDay7 = VirtualPetModel.availableSkinsForStreak(7);
      expect(skinsDay7.contains('golden_glow'), true);

      final skinsDay30 = VirtualPetModel.availableSkinsForStreak(30);
      expect(skinsDay30.contains('sakura_bloom'), true);

      final skinsDay100 = VirtualPetModel.availableSkinsForStreak(100);
      expect(skinsDay100.contains('celestial_aura'), true);
    });

    test('Pet looks sad when streak breaks, but NEVER dies and recovers next day', () async {
      final dataSource = DummyDataSource();
      const pairId = 'pair_test_1';

      // 1. Initial State
      final pet = await dataSource.getPetForPair(pairId);
      expect(pet, isNotNull);
      expect(pet!.isSad, false);

      // 2. Streak breaks -> pet is sad
      await dataSource.syncPetDailyCheckin(
        pairId: pairId,
        bothCheckedIn: false,
        streakDays: 0,
      );
      final sadPet = await dataSource.getPetForPair(pairId);
      expect(sadPet!.isSad, true);
      expect(sadPet.petEmoji, '🥀'); // Sad emoji, not dead

      // 3. Next day: both partners check in -> pet recovers immediately
      await dataSource.syncPetDailyCheckin(
        pairId: pairId,
        bothCheckedIn: true,
        streakDays: 1,
      );
      final recoveredPet = await dataSource.getPetForPair(pairId);
      expect(recoveredPet!.isSad, false);
      expect(recoveredPet.streakDays, 1);
      expect(recoveredPet.petEmoji, isNot('🥀'));
    });

    test('Both partners can rename the shared pet', () async {
      final dataSource = DummyDataSource();
      const pairId = 'pair_test_2';

      final pet = await dataSource.getPetForPair(pairId);
      expect(pet, isNotNull);

      await dataSource.renamePet(
        pairId: pairId,
        petId: pet!.id,
        newName: 'Love Lotus',
      );

      final renamedPet = await dataSource.getPetForPair(pairId);
      expect(renamedPet!.name, 'Love Lotus');
    });

    test('Pet grows only when BOTH check in', () async {
      final dataSource = DummyDataSource();
      const pairId = 'pair_test_3';

      final petBefore = await dataSource.getPetForPair(pairId);
      final streakBefore = petBefore!.streakDays;

      // Only one checked in (bothCheckedIn = false) -> streak does not grow
      await dataSource.syncPetDailyCheckin(
        pairId: pairId,
        bothCheckedIn: false,
        streakDays: streakBefore,
      );
      final petAfterSolo = await dataSource.getPetForPair(pairId);
      expect(petAfterSolo!.bothCheckedInToday, false);

      // Both checked in -> streak grows & pet evolves
      await dataSource.syncPetDailyCheckin(
        pairId: pairId,
        bothCheckedIn: true,
        streakDays: streakBefore + 7,
      );
      final petAfterBoth = await dataSource.getPetForPair(pairId);
      expect(petAfterBoth!.bothCheckedInToday, true);
      expect(petAfterBoth.stage, 2); // Evolved to stage 2 at Day 7
    });
  });
}
