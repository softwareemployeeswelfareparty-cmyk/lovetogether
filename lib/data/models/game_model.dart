enum FlamesOutcome {
  friends,
  love,
  affection,
  marriage,
  enemies,
  siblings,
}

class FlamesGame {
  static const Map<FlamesOutcome, String> labels = {
    FlamesOutcome.friends: 'Friends (நண்பர்கள்) 🌟',
    FlamesOutcome.love: 'Love (காதல்) ❤️',
    FlamesOutcome.affection: 'Affection (பாசம்) 🌸',
    FlamesOutcome.marriage: 'Marriage (திருமணம்) 💍',
    FlamesOutcome.enemies: 'Enemies (எதிரிகள்) ⚡',
    FlamesOutcome.siblings: 'Siblings (உடன்பிறப்பு) 🤝',
  };

  static FlamesOutcome calculate(String name1, String name2) {
    String n1 = name1.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    String n2 = name2.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');

    if (n1.isEmpty || n2.isEmpty) return FlamesOutcome.friends;

    List<String> list1 = n1.split('');
    List<String> list2 = n2.split('');

    for (int i = 0; i < list1.length; i++) {
      int index = list2.indexOf(list1[i]);
      if (index != -1) {
        list1[i] = '';
        list2[index] = '';
      }
    }

    int remaining = list1.where((c) => c.isNotEmpty).length +
        list2.where((c) => c.isNotEmpty).length;

    if (remaining == 0) return FlamesOutcome.friends;

    List<FlamesOutcome> flames = [
      FlamesOutcome.friends,
      FlamesOutcome.love,
      FlamesOutcome.affection,
      FlamesOutcome.marriage,
      FlamesOutcome.enemies,
      FlamesOutcome.siblings,
    ];

    int index = 0;
    while (flames.length > 1) {
      index = (index + remaining - 1) % flames.length;
      flames.removeAt(index);
    }

    return flames.first;
  }
}

class TruthDarePrompt {
  final String textEn;
  final String textTa;
  final bool isTruth;
  final String spiceLevel; // 'soft', 'medium', 'bold'
  final String mode; // 'love', 'friend', 'crush'

  const TruthDarePrompt({
    required this.textEn,
    required this.textTa,
    required this.isTruth,
    required this.spiceLevel,
    required this.mode,
  });
}
