import '../models/game_model.dart';

class GamesSeedData {
  static const List<TruthDarePrompt> prompts = [
    // --- LOVE MODE (TRUTH) ---
    TruthDarePrompt(
      textEn: 'What was your very first impression when you saw me for the first time?',
      textTa: 'என்னை முதல்முறை பார்த்தபோது உங்கள் மனதில் தோன்றிய முதல் எண்ணம் என்ன?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'What is one silly habit of mine that secretly makes you smile?',
      textTa: 'எனது எந்த வேடிக்கையான பழக்கம் உங்களை ரகசியமாக சிரிக்க வைக்கிறது?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'What is the sweetest memory we have created together so far?',
      textTa: 'இதுவரை நாம் சேர்ந்து உருவாக்கியதிலேயே மிகவும் இனிமையான நினைவு எது?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'When did you first realize you had real feelings for me?',
      textTa: 'என் மீது உண்மையான காதல் இருக்கிறது என்பதை எப்போது முதன்முதலில் உணர்ந்தீர்கள்?',
      isTruth: true,
      spiceLevel: 'medium',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'What is your favorite feature or quality about me?',
      textTa: 'என்னில் உங்களுக்கு மிகவும் பிடித்த குணம் அல்லது அழகு எது?',
      isTruth: true,
      spiceLevel: 'medium',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'What is a romantic fantasy or trip you dream of experiencing with me?',
      textTa: 'என்னுடன் நீங்கள் அனுபவிக்க விரும்பும் கனவு காதல் பயணம் எது?',
      isTruth: true,
      spiceLevel: 'bold',
      mode: 'love',
    ),

    // --- LOVE MODE (DARE) ---
    TruthDarePrompt(
      textEn: 'Hold my hands, look into my eyes without blinking for 60 seconds.',
      textTa: 'என் கைகளைப் பிடித்துக்கொண்டு, 60 விநாடிகள் இமைக்காமல் என் கண்களைப் பாருங்கள்.',
      isTruth: false,
      spiceLevel: 'soft',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'Sing our favorite romantic chorus to me right now with full heart.',
      textTa: 'நமக்கு பிடித்த காதல் பாடலின் சரணத்தை இப்போது மனதாரப் பாடுங்கள்.',
      isTruth: false,
      spiceLevel: 'soft',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'Send me a 15-second voice note describing 3 things you adore about me.',
      textTa: 'என்னிடம் நீங்கள் விரும்பும் 3 விஷயங்களை 15 விநாடி குரல் பதிவாக அனுப்புங்கள்.',
      isTruth: false,
      spiceLevel: 'medium',
      mode: 'love',
    ),
    TruthDarePrompt(
      textEn: 'Give me the warmest, tightest 30-second hug without letting go.',
      textTa: '30 விநாடிகள் விடாமல் இறுக்கமான அன்பான அணைப்பு கொடுங்கள்.',
      isTruth: false,
      spiceLevel: 'medium',
      mode: 'love',
    ),

    // --- FRIEND MODE (TRUTH) ---
    TruthDarePrompt(
      textEn: 'What is the most embarrassing moment we shared that we still laugh about?',
      textTa: 'நாம் ஒன்றாக செய்ததிலேயே நினைத்து நினைத்து சிரிக்கும் தர்மசங்கடமான விஷயம் எது?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'friend',
    ),
    TruthDarePrompt(
      textEn: 'If we were stuck in a zombie apocalypse, which one of us survives longer?',
      textTa: 'ஒரு ஜாம்பி ஆபத்தில் சிக்கினால், நம்மில் யார் அதிக நாள் உயிர் பிழைப்பார்?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'friend',
    ),
    TruthDarePrompt(
      textEn: 'What is one thing you would never let me do alone?',
      textTa: 'என்னை ஒருபோதும் தனியாக செய்ய விடாத ஒரு விஷயம் எது?',
      isTruth: true,
      spiceLevel: 'medium',
      mode: 'friend',
    ),
    TruthDarePrompt(
      textEn: 'What is my weirdest shopping habit or food obsession?',
      textTa: 'எனது விசித்திரமான ஷாப்பிங் பழக்கம் அல்லது பிடித்த உணவு எது?',
      isTruth: true,
      spiceLevel: 'medium',
      mode: 'friend',
    ),

    // --- FRIEND MODE (DARE) ---
    TruthDarePrompt(
      textEn: 'Show me the last 3 funniest memes saved in your gallery right now.',
      textTa: 'உங்கள் கேலரியில் உள்ள கடைசி 3 வேடிக்கையான மீம்ஸ்களை காட்டுங்கள்.',
      isTruth: false,
      spiceLevel: 'soft',
      mode: 'friend',
    ),
    TruthDarePrompt(
      textEn: 'Send a dramatic apology voice note for something you didn’t even do.',
      textTa: 'நீங்கள் செய்யாத ஒரு தவறுக்காக நாடகத்தனமாக மன்னிப்பு கேட்டு ஆடியோ அனுப்புங்கள்.',
      isTruth: false,
      spiceLevel: 'medium',
      mode: 'friend',
    ),

    // --- CRUSH MODE (TRUTH & DARE) ---
    TruthDarePrompt(
      textEn: 'What song currently reminds you of your secret crush?',
      textTa: 'உங்கள் கிரஷை நினைவூட்டும் தற்போதைய பாடல் எது?',
      isTruth: true,
      spiceLevel: 'soft',
      mode: 'crush',
    ),
    TruthDarePrompt(
      textEn: 'If you had 10 seconds of pure courage, what would you say to them?',
      textTa: 'உங்களுக்கு 10 விநாடிகள் துணிச்சல் கிடைத்தால், அவர்களிடம் என்ன சொல்வீர்கள்?',
      isTruth: true,
      spiceLevel: 'medium',
      mode: 'crush',
    ),
    TruthDarePrompt(
      textEn: 'Write a 2-line secret poetry or quote in your draft box.',
      textTa: 'உங்கள் டிராஃப்ட் பாக்ஸில் 2 வரி ரகசிய கவிதை அல்லது வரிகளை எழுதுங்கள்.',
      isTruth: false,
      spiceLevel: 'soft',
      mode: 'crush',
    ),
  ];

  static const List<Map<String, String>> conversationStarters = [
    {
      'cat': 'Deep',
      'q_en': 'What is a life lesson you learned the hard way that shaped who you are today?',
      'q_ta': 'நீங்கள் கஷ்டப்பட்டு கற்றுக்கொண்ட, உங்கள் வாழ்க்கையை மாற்றிய பாடம் எது?',
    },
    {
      'cat': 'Fun',
      'q_en': 'If you could instantly become a world-class master at any skill, what would you choose?',
      'q_ta': 'எந்த ஒரு திறமையிலும் நொடியில் உலகத்தரம் வாய்ந்த மேதையாக மாற முடிந்தால், எதை தேர்ந்தெடுப்பீர்கள்?',
    },
    {
      'cat': 'Light',
      'q_en': 'What is your ultimate midnight comfort food craving?',
      'q_ta': 'நள்ளிரவில் உங்களுக்கு சாப்பிடத் தோன்றும் உச்சபட்ச உணவு எது?',
    },
    {
      'cat': 'Deep',
      'q_en': 'When was the last time you felt truly peaceful and without worry?',
      'q_ta': 'கடைசியாக எந்த கவலையும் இல்லாமல் நீங்கள் எப்போது முழு மன அமைதியை உணர்ந்தீர்கள்?',
    },
  ];
}
