import '../../config/theme_tokens.dart';
import '../models/task_challenge_model.dart';

class TasksSeedData {
  static List<TaskChallengeModel> getLoveTasks() {
    return [
      TaskChallengeModel(
        id: 'love_task_1',
        dayNumber: 1,
        type: PairType.love,
        category: TaskCategory.question,
        title: 'The First Spark',
        description: 'What was the exact moment or first impression where you felt a genuine spark between us?',
        contentData: {'prompt': 'Describe the moment, what I was wearing or saying, and how you felt inside.'},
      ),
      TaskChallengeModel(
        id: 'love_task_2',
        dayNumber: 2,
        type: PairType.love,
        category: TaskCategory.quiz,
        title: 'How Well Do You Know My Favorites?',
        description: 'Test your memory on my absolute favorites!',
        contentData: {
          'questions': [
            {
              'q': 'What is my go-to comfort food when I am exhausted?',
              'options': ['Pizza & Garlic Bread', 'Warm Soup / Ramen', 'Chocolate & Ice Cream', 'Spicy Street Food'],
              'correct': 1
            },
            {
              'q': 'What is my dream getaway destination?',
              'options': ['Quiet Mountain Cabin', 'Tropical Beach Resort', 'Historic European City', 'Cozy Lakeside Cottage'],
              'correct': 0
            },
            {
              'q': 'What song always lifts my mood no matter what?',
              'options': ['Golden Hour', 'Perfect - Ed Sheeran', 'As It Was - Harry Styles', 'Something Just Like This'],
              'correct': 0
            }
          ]
        },
      ),
      TaskChallengeModel(
        id: 'love_task_3',
        dayNumber: 3,
        type: PairType.love,
        category: TaskCategory.learningCard,
        title: 'The 5 Love Languages',
        description: 'Read together and discover your primary love language.',
        contentData: {
          'title': 'The Art of Loving Intentionally',
          'body': '1. Words of Affirmation\n2. Quality Time\n3. Receiving Gifts\n4. Acts of Service\n5. Physical Touch.\n\nTakeaway: Understanding how your partner experiences love prevents assuming they receive love the same way you do.',
          'action': 'Share your top two love languages in the thought entry today.'
        },
      ),
      TaskChallengeModel(
        id: 'love_task_4',
        dayNumber: 4,
        type: PairType.love,
        category: TaskCategory.miniGame,
        title: 'Would You Rather: Romantic Edition',
        description: 'Make quick choices and see if your partner chose the same!',
        contentData: {
          'pairs': [
            {'a': 'Midnight stargazing picnic', 'b': 'Morning sunrise hike with coffee'},
            {'a': 'Spontaneous weekend road trip', 'b': 'Planned luxury staycation'},
            {'a': 'Cook an elaborate dinner together', 'b': 'Order takeout and binge a show in blanket fort'}
          ]
        },
      ),
      TaskChallengeModel(
        id: 'love_task_5',
        dayNumber: 5,
        type: PairType.love,
        category: TaskCategory.activity,
        title: 'The 3-Minute Eye Contact Challenge',
        description: 'Put your phones down, sit closely, and look into each other’s eyes for 3 uninterrupted minutes.',
        contentData: {
          'instructions': 'No speaking for the first 2 minutes. Let yourself smile or laugh softly. Notice the subtle details you often miss during busy days.'
        },
      ),
      // Days 6-30
      ...List.generate(25, (index) {
        final day = index + 6;
        return TaskChallengeModel(
          id: 'love_task_$day',
          dayNumber: day,
          type: PairType.love,
          category: day % 4 == 0
              ? TaskCategory.miniGame
              : (day % 3 == 0 ? TaskCategory.quiz : TaskCategory.question),
          title: 'Love Connection: Day $day',
          description: 'Deepen your intimacy with today’s pair activity.',
          contentData: {'prompt': 'Reflect together on your journey and share a gratitude.'},
        );
      }),
    ];
  }

  static List<TaskChallengeModel> getFriendTasks() {
    return [
      TaskChallengeModel(
        id: 'friend_task_1',
        dayNumber: 1,
        type: PairType.friend,
        category: TaskCategory.question,
        title: 'Origin Story',
        description: 'What is your favorite memory of how we officially went from acquaintances to besties?',
        contentData: {'prompt': 'Tell the story of how our friendship truly clicked.'},
      ),
      TaskChallengeModel(
        id: 'friend_task_2',
        dayNumber: 2,
        type: PairType.friend,
        category: TaskCategory.quiz,
        title: 'Bestie Knowledge Check',
        description: 'Let us see if you know my weird quirks!',
        contentData: {
          'questions': [
            {
              'q': 'What is my default reaction when something goes wrong?',
              'options': ['Make a meme / dark humor', 'Stress clean / organize', 'Rant for 10 minutes then laugh', 'Go completely silent'],
              'correct': 2
            },
            {
              'q': 'What snack can I never say no to?',
              'options': ['Extra cheesy nachos', 'Spicy chips', 'Sweet baked treats', 'Boba / iced latte'],
              'correct': 1
            }
          ]
        },
      ),
      TaskChallengeModel(
        id: 'friend_task_3',
        dayNumber: 3,
        type: PairType.friend,
        category: TaskCategory.learningCard,
        title: 'The Science of Adult Friendship',
        description: 'Research shows it takes ~200 hours of shared time to become close friends.',
        contentData: {
          'title': 'Maintaining Lifelong Friendships',
          'body': 'Best friendships thrive on consistency over intensity.\nA 2-minute voice note or random meme keeps the neural loop of friendship alive as life gets busy.',
          'action': 'Send a random funny meme or throwback photo.'
        },
      ),
      TaskChallengeModel(
        id: 'friend_task_4',
        dayNumber: 4,
        type: PairType.friend,
        category: TaskCategory.miniGame,
        title: 'Would You Rather: Chaos Edition',
        description: 'Bestie dilemmas that put your loyalty to the test!',
        contentData: {
          'pairs': [
            {'a': 'Live together in a chaotic roommate sitcom', 'b': 'Be neighbors across the street'},
            {'a': 'Always have matching embarrassing outfits', 'b': 'Always have the exact same haircut'},
            {'a': 'Win a paid vacation for two anywhere', 'b': 'Have infinite free takeout food together forever'}
          ]
        },
      ),
      TaskChallengeModel(
        id: 'friend_task_5',
        dayNumber: 5,
        type: PairType.friend,
        category: TaskCategory.activity,
        title: 'The Throwback Photo Exchange',
        description: 'Dig up the oldest, most awkward, or funniest photo of you two and share the backstory.',
        contentData: {
          'instructions': 'Post it in your private thought or chat.'
        },
      ),
      // Days 6-30
      ...List.generate(25, (index) {
        final day = index + 6;
        return TaskChallengeModel(
          id: 'friend_task_$day',
          dayNumber: day,
          type: PairType.friend,
          category: day % 4 == 0
              ? TaskCategory.miniGame
              : (day % 3 == 0 ? TaskCategory.quiz : TaskCategory.question),
          title: 'Bestie Adventure: Day $day',
          description: 'Fun memories and hype for your dynamic duo.',
          contentData: {'prompt': 'Share your funniest inside joke or roast-and-toast.'},
        );
      }),
    ];
  }
}
