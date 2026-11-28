-- ========================================================
-- SEED DATA: 30-DAY CHALLENGE (LOVE & FRIEND) + QUIZZES
-- ========================================================

-- LOVE TASKS (Days 1 to 30)
INSERT INTO public.tasks (day_number, type, category, title, description, content_data) VALUES
(1, 'love', 'question', 'The First Spark', 'What was the exact moment or first impression where you felt a genuine spark between us?', '{"prompt": "Describe the moment, what I was wearing or saying, and how you felt inside."}'),
(2, 'love', 'quiz', 'How Well Do You Know My Favorites?', 'Test your memory on my absolute favorites!', '{"questions": [
  {"q": "What is my go-to comfort food when I am exhausted?", "options": ["Pizza & Garlic Bread", "Warm Soup / Ramen", "Chocolate & Ice Cream", "Spicy Street Food"], "correct": 1},
  {"q": "What is my dream getaway destination?", "options": ["Quiet Mountain Cabin", "Tropical Beach Resort", "Historic European City", "Cozy Lakeside Cottage"], "correct": 0},
  {"q": "What song always lifts my mood no matter what?", "options": ["Golden Hour", "Perfect - Ed Sheeran", "As It Was - Harry Styles", "Something Just Like This"], "correct": 0}
]}'),
(3, 'love', 'learning_card', 'The 5 Love Languages', 'Read together and discover your primary love language.', '{"title": "The Art of Loving Intentionally", "body": "1. Words of Affirmation\n2. Quality Time\n3. Receiving Gifts\n4. Acts of Service\n5. Physical Touch.\n\nTakeaway: Understanding how your partner experiences love prevents assuming they receive love the same way you do.", "action": "Share your top two love languages in the thought entry today."}'),
(4, 'love', 'mini_game', 'Would You Rather: Romantic Edition', 'Make quick choices and see if your partner chose the same!', '{"pairs": [
  {"a": "Midnight stargazing picnic", "b": "Morning sunrise hike with coffee"},
  {"a": "Spontaneous weekend road trip", "b": "Planned luxury staycation"},
  {"a": "Cook an elaborate dinner together", "b": "Order takeout and binge a show in blanket fort"}
]}'),
(5, 'love', 'activity', 'The 3-Minute Eye Contact Challenge', 'Put your phones down, sit closely, and look into each other''s eyes for 3 uninterrupted minutes.', '{"instructions": "No speaking for the first 2 minutes. Let yourself smile or laugh softly. Notice the subtle details you often miss during busy days."}'),
(6, 'love', 'question', 'Gratitude Jar', 'What is one little thing I do regularly that you truly appreciate but rarely mention?', '{"prompt": "It could be making coffee, sending a quick check-in text, or how you listen after a long day."}'),
(7, 'love', 'quiz', 'Relationship Milestones Quiz', 'Let us see if our memories match on key milestones!', '{"questions": [
  {"q": "Where did we have our very first meaningful conversation?", "options": ["At a cafe / coffee shop", "Over text / late-night call", "During a long walk / car ride", "At a mutual friend gather"], "correct": 2},
  {"q": "Who said ''I like you'' or broke the ice first?", "options": ["You did", "I did", "It happened mutually", "Still in debate!"], "correct": 1}
]}'),
(8, 'love', 'activity', 'Curate Our Song', 'Pick one song that reminds you of our sweetest memory and add it to our Listen Together queue.', '{"instructions": "Start a Listen Together session and play your song. Send a reaction with why you picked it."}'),
(9, 'love', 'question', 'Our Future Vision', 'If we could wake up tomorrow anywhere in the world with no obligations, how would our ideal day look?', '{"prompt": "Walk through morning to night: the breakfast, the weather, what we explore, and our evening sunset."}'),
(10, 'love', 'learning_card', 'Healthy Conflict & Soft Startups', 'Research shows the first 3 minutes of a discussion predict how it ends.', '{"title": "Soft Startups vs Harsh Criticism", "body": "Instead of: ''You never listen to me when I talk about my day.''\nTry: ''I felt really overwhelmed today and would love to just cuddle and talk for 15 minutes.''", "action": "Practice rephrasing one frustration into an ''I feel... and I need...'' statement."}'),
(11, 'love', 'mini_game', 'Guess My Answer: Couple Edition', 'Can you guess what your partner would say?', '{"questions": [
  {"q": "If I won a free shopping spree, which store would I run to first?", "options": ["Bookstore", "Tech / Gadget store", "Clothing / Shoes", "Home decor / Kitchenware"]},
  {"q": "What is my biggest pet peeve in public?", "options": ["Loud chewers / talkers", "Slow walkers blocking the path", "Rude behavior to waitstaff", "People glued to phones during dinner"]}
]}'),
(12, 'love', 'activity', 'Virtual or In-Person Warm Hug', 'Share a 30-second hug (or a heartfelt audio note if apart) saying three words that describe what you feel right now.', '{"instructions": "Breathe in sync. Feel the warmth and heartbeat. A 20-second hug releases oxytocin."}'),
(13, 'love', 'question', 'Vulnerability Corner', 'What is an insecurity or fear you had before getting close to me, and how has it changed?', '{"prompt": "Safe space: no judgment, just pure listening and acceptance."}'),
(14, 'love', 'quiz', 'Couple Trivia Flashcards', 'Rapid-fire trivia about each other!', '{"questions": [
  {"q": "What is my childhood dream job?", "options": ["Astronaut", "Doctor / Vet", "Artist / Musician", "Teacher / Professor"], "correct": 2},
  {"q": "What time of day do I have peak energy?", "options": ["Early morning", "Mid-afternoon", "Late evening", "Midnight night owl"], "correct": 3}
]}'),
(15, 'love', 'activity', 'Mid-Way Milestone Celebration', 'Day 15 completed! Leave a surprise voice note or handwritten note for your partner to find.', '{"instructions": "Express one way your partner has made you a better human being."}'),
(16, 'love', 'question', 'The Comfort Routine', 'What is your favorite quiet moment we share together?', '{"prompt": "E.g., Sunday morning coffee in silence, holding hands while driving, or laughing over funny videos in bed."}'),
(17, 'love', 'mini_game', 'Emoji Sentence Riddle', 'Describe our love story using only 5 emojis, and let your partner guess the story behind each!', '{"prompt": "Pick your 5 emojis in the thought box or chat."}'),
(18, 'love', 'learning_card', 'The Power of Micro-Moments of Connection', 'Dr. John Gottman calls them ''bids for connection''.', '{"title": "Turning Towards Each Other", "body": "Couples make dozens of small bids each day: pointing out a bird, sighing, or asking a question.\nCouples who stay together turn towards these bids 86% of the time, acknowledging them with attention.", "action": "Catch and acknowledge 3 subtle bids today."}'),
(19, 'love', 'activity', 'Compliment Bomb', 'Send 5 distinct compliments throughout the day: on their mind, humor, kindness, look, and presence.', '{"instructions": "Send them as silent pings or little messages throughout the day."}'),
(20, 'love', 'question', 'Dream Team', 'What is one major goal or bucket list item we should achieve together in the next 12 months?', '{"prompt": "Traveling somewhere new, learning a skill together, or building a creative project."}'),
(21, 'love', 'quiz', 'Who Is More Likely To...?', 'Fun comparisons on daily habits!', '{"questions": [
  {"q": "Who is more likely to accidentally fall asleep 10 minutes into a movie?", "options": ["You", "Me", "Equal chance"], "correct": 0},
  {"q": "Who is more likely to lose their keys or phone in the house?", "options": ["You", "Me", "Equal chance"], "correct": 1},
  {"q": "Who is the better navigator with Google Maps?", "options": ["You", "Me", "GPS recalculating..."], "correct": 0}
]}'),
(22, 'love', 'activity', 'Cook or Snack Share', 'Eat the same snack or make the same beverage, sit together or on video call, and enjoy the taste together.', '{"instructions": "Even simple hot cocoa, tea, or ice cream tastes richer when shared with intention."}'),
(23, 'love', 'question', 'Deepest Inspiration', 'When do you feel most inspired or proud when watching me do what I do?', '{"prompt": "Share a specific time you felt deeply proud of who I am."}'),
(24, 'love', 'mini_game', 'Two Truths & A Wish', 'Tell two true childhood memories and one wish you never told anyone. See if your partner guesses the wish!', '{"prompt": "Submit your answers and compare."}'),
(25, 'love', 'learning_card', 'Repair Attempts', 'Every relationship experiences friction. Mastery lies in the repair attempt.', '{"title": "The Art of the Repair Attempt", "body": "A repair attempt is any statement or action — silly or serious — that prevents negativity from escalating.\nExamples: ''Can I take that back? I am tired.'', a goofy smile, or reaching out for a pinky hold.", "action": "Agree on a secret word or gesture for whenever either of you needs a reset."}'),
(26, 'love', 'question', 'The Book of Us', 'If our relationship was a book or movie title, what would it be named?', '{"prompt": "Give it a title, a genre, and a tagline on the poster."}'),
(27, 'love', 'activity', 'Silent Ping Night', 'Send 3 Silent Heart Pings at unexpected hours today. Feel the gentle vibration and know you are in their mind.', '{"instructions": "Tap the Silent Ping button on the home screen."}'),
(28, 'love', 'quiz', 'Inside Jokes & Memories', 'How well do you remember our funniest moments?', '{"questions": [
  {"q": "What is our all-time most hilarious misunderstanding or fail?", "options": ["Wrong restaurant / order mishap", "Awkward GPS turn / getting lost", "Spilling a drink at the worst time", "An inside joke that makes zero sense to anyone else"], "correct": 3}
]}'),
(29, 'love', 'question', 'Letters to the Future', 'Write a message to our future selves 1 year from today.', '{"prompt": "What do you hope we have learned, where we are, and what we are celebrating?"}'),
(30, 'love', 'activity', 'Grand 30-Day Finale & Love Vow', 'You completed all 30 days! Write your partner a 3-sentence heartfelt vow for the journey ahead.', '{"instructions": "Unlock the 30-Day Master badge and share your celebration card!"}')
ON CONFLICT (day_number, type) DO UPDATE SET
title = EXCLUDED.title, description = EXCLUDED.description, content_data = EXCLUDED.content_data;

-- FRIEND TASKS (Days 1 to 30)
INSERT INTO public.tasks (day_number, type, category, title, description, content_data) VALUES
(1, 'friend', 'question', 'Origin Story', 'What is your favorite memory of how we officially went from acquaintances to besties?', '{"prompt": "Tell the story of how our friendship truly clicked."}'),
(2, 'friend', 'quiz', 'Bestie Knowledge Check', 'Let us see if you know my weird quirks!', '{"questions": [
  {"q": "What is my default reaction when something goes wrong?", "options": ["Make a meme / dark humor", "Stress clean / organize", "Rant for 10 minutes then laugh", "Go completely silent"], "correct": 2},
  {"q": "What snack can I never say no to?", "options": ["Extra cheesy nachos", "Spicy chips", "Sweet baked treats", "Boba / iced latte"], "correct": 1}
]}'),
(3, 'friend', 'learning_card', 'The Science of Adult Friendship', 'Research shows it takes ~200 hours of shared time to become close friends.', '{"title": "Maintaining Lifelong Friendships", "body": "Best friendships thrive on consistency over intensity.\nA 2-minute voice note or random meme keeps the neural loop of friendship alive as life gets busy.", "action": "Send a random funny meme or throwback photo."}'),
(4, 'friend', 'mini_game', 'Would You Rather: Chaos Edition', 'Bestie dilemmas that put your loyalty to the test!', '{"pairs": [
  {"a": "Live together in a chaotic roommate sitcom", "b": "Be neighbors across the street"},
  {"a": "Always have matching embarrassing outfits", "b": "Always have the exact same haircut"},
  {"a": "Win a paid vacation for two anywhere", "b": "Have infinite free takeout food together forever"}
]}'),
(5, 'friend', 'activity', 'The Throwback Photo Exchange', 'Dig up the oldest, most awkward, or funniest photo of you two and share the backstory.', '{"instructions": "Post it in your private thought or chat."}'),
(6, 'friend', 'question', 'Hype Man Energy', 'What is one superpower, talent, or trait you admire most about me?', '{"prompt": "Gas your bestie up! What makes them uniquely awesome?"}'),
(7, 'friend', 'quiz', 'Who Is More Chaotic?', 'Who brings the most wild energy to the friendship?', '{"questions": [
  {"q": "Who is more likely to start drama with customer support over a 2 dollar refund?", "options": ["You", "Me", "Both of us"], "correct": 1},
  {"q": "Who takes longer to reply to texts but is always online?", "options": ["You", "Me", "Guilty as charged"], "correct": 0}
]}'),
(8, 'friend', 'activity', 'Jam Session', 'Start a Listen Together session and blast your ultimate friendship anthem.', '{"instructions": "Play your favorite upbeat track and send dancing emoji reactions."}'),
(9, 'friend', 'question', 'Survival Scenario', 'Zombie apocalypse hits right now: what are our respective roles in the survival squad?', '{"prompt": "Who is the strategist, who gathers supplies, and who gets eaten first?"}'),
(10, 'friend', 'learning_card', 'The Low-Maintenance Friendship Myth', 'Low-maintenance doesn''t mean zero effort.', '{"title": "Showing Up When It Counts", "body": "True besties can go days without talking, but when life hits hard, they drop everything to listen without judgment.", "action": "Ask your bestie: ''How are you REALLY doing this week?''"}'),
(11, 'friend', 'mini_game', 'Guess My Answer: Bestie Edition', 'Pick your answers and see if you read each other''s minds!', '{"questions": [
  {"q": "If I could immediately delete one app from my phone forever:", "options": ["TikTok / Reels", "LinkedIn", "X (Twitter)", "Email / Slack"]},
  {"q": "My ultimate dream hobby if money was no object:", "options": ["Pottery / Woodworking", "Music DJing / Producing", "Piloting planes", "Opening a cozy animal rescue cafe"]}
]}'),
(12, 'friend', 'activity', 'Roast & Toast', 'Give each other one loving roast (gentle burn) followed by a sincere toast to their character.', '{"instructions": "Keep it hilarious and heartwarming."}'),
(13, 'friend', 'question', 'Unfiltered Advice', 'What is the best piece of advice I ever gave you, or vice versa?', '{"prompt": "A time your friend''s words steered you in the right direction."}'),
(14, 'friend', 'quiz', 'Movie & Pop Culture Match', 'Which dynamic duo are we most like?', '{"questions": [
  {"q": "If we were in a comedy movie, which duo are we?", "options": ["Sherlock & Watson", "Joey & Chandler", "Jake Peralta & Charles Boyle", "Deadpool & Wolverine"], "correct": 2}
]}'),
(15, 'friend', 'activity', 'Halfway High-Five', 'Day 15 completed! Send 5 star pings in a row to celebrate reaching halfway.', '{"instructions": "Tap the Silent Ping star button."}'),
(16, 'friend', 'question', 'The Memory Vault', 'What is one inside joke we have that would sound completely unhinged to an outsider?', '{"prompt": "Explain the origin story of the joke."}'),
(17, 'friend', 'mini_game', 'Finish the Lyric / Sentence', 'One friend writes the beginning of a sentence, the other must finish it with the wildest ending!', '{"prompt": "Enter your opening in today''s thought."}'),
(18, 'friend', 'learning_card', 'Active Listening vs Fixing', 'Often friends just need a witness, not a mechanic.', '{"title": "The Comfort Question", "body": "Whenever your friend vents, ask this golden question:\n''Do you want to be heard, do you want to be hugged, or do you want to be helped?''", "action": "Save this phrase for the next time your friend needs to vent."}'),
(19, 'friend', 'activity', 'Food Delivery or Snack Drop', 'Treat your bestie to their favorite drink or snack, or share a recipe link to try together this weekend.', '{"instructions": "A small gesture of care goes a long way."}'),
(20, 'friend', 'question', 'Road Trip Bucket List', 'If we could plan an epic 7-day road trip together, where are we going and what are the rules?', '{"prompt": "The route, the snacks, the DJ rules, and the must-visit stops."}'),
(21, 'friend', 'quiz', 'Bestie Habits & Red Flags', 'Playful quiz on our habits!', '{"questions": [
  {"q": "What is my biggest shopping weakness?", "options": ["Shoes / Sneakers", "Skincare / Perfume", "Gadgets / Gaming", "Good food / Coffee"], "correct": 3},
  {"q": "How long do I need to get ready before leaving?", "options": ["10 minutes flat", "30 minutes normal", "1 hour+", "Still looking for my shoes"], "correct": 1}
]}'),
(22, 'friend', 'activity', 'Voice Note Diary', 'Record a 60-second voice note sharing your high and low of the day, with zero filter.', '{"instructions": "Send it via your preferred messenger or celebrate together."}'),
(23, 'friend', 'question', 'Friendship Anchor', 'In what way has our friendship helped you grow through tough times?', '{"prompt": "Share a time having your friend in your corner changed everything."}'),
(24, 'friend', 'mini_game', 'Secret Nickname Creation', 'Invent a new superhero alias for your bestie based on their most funny personality trait.', '{"prompt": "Enter the name and their superhero powers in the response."}'),
(25, 'friend', 'learning_card', 'Celebrating Wins Without Envy', 'The true test of friendship isn''t misery; it is mutual celebration.', '{"title": "Compersion in Friendship", "body": "Being genuinely happy for your friend''s wins builds an unbreakable bond.\nYour bestie''s win does not diminish your own timeline.", "action": "Celebrate a recent accomplishment of your bestie."}'),
(26, 'friend', 'question', 'Old Age Pact', 'When we are 80 years old, what kind of chaotic grandparents are we going to be?', '{"prompt": "Describe our future retirement home adventures and pranks."}'),
(27, 'friend', 'activity', 'Silent Star Storm', 'Send a barrage of Silent Star pings whenever you need good luck or want to send positive vibes.', '{"instructions": "Use the Silent Star button on the home screen."}'),
(28, 'friend', 'quiz', 'Bestie Truths', 'Final round of friend trivia!', '{"questions": [
  {"q": "What is my biggest fear or phobia?", "options": ["Spiders / Bugs", "Heights / Rollercoasters", "Deep ocean water", "Public speaking"], "correct": 0}
]}'),
(29, 'friend', 'question', 'Bestie Gratitude', 'What are 3 things you love most about having me in your life?', '{"prompt": "Be genuine, honest, and heartfelt."}'),
(30, 'friend', 'activity', 'Grand Friendship Champion Finale', '30-Day streak achieved! Generate and share your Friendship Streak Card to WhatsApp/Instagram.', '{"instructions": "Celebrate your Day 30 victory together!"}')
ON CONFLICT (day_number, type) DO UPDATE SET
title = EXCLUDED.title, description = EXCLUDED.description, content_data = EXCLUDED.content_data;

-- ========================================================
-- SEED DATA: THEMED DATES (Festivals & Special Celebrations)
-- ========================================================
INSERT INTO public.themed_dates (title, month, day, theme_name, accent_color, greeting_text) VALUES
('Pongal Festival', 1, 14, 'pongal', '#FFA726', 'இனிய பொங்கல் நல்வாழ்த்துகள்! Happy Pongal! 🌾✨'),
('Pongal Celebration', 1, 15, 'pongal', '#FF9800', 'பொங்கலோ பொங்கல்! Sweet moments together! 🍯'),
('Mattu Pongal', 1, 16, 'pongal', '#FB8C00', 'மகிழ்ச்சி பொங்கட்டும்! Joyous harvest celebration! 🌞'),
('Valentine''s Day', 2, 14, 'valentine', '#FF3366', 'Happy Valentine''s Day! Celebrating Our Special Love! 💖🌹'),
('Friendship Day', 8, 3, 'friendship_day', '#6C5CE7', 'Happy Friendship Day to the bestie ever! 🌟🥂'),
('Diwali Festival', 11, 1, 'diwali', '#FFD700', 'இனிய தீபாவளி நல்வாழ்த்துகள்! Sparkling Festival of Lights! 🪔✨'),
('New Year Celebration', 1, 1, 'new_year', '#00CEC9', 'Happy New Year! Here is to new streaks and memories! 🎆🥂')
ON CONFLICT (month, day, theme_name) DO UPDATE SET
title = EXCLUDED.title, accent_color = EXCLUDED.accent_color, greeting_text = EXCLUDED.greeting_text;


-- ========================================================
-- SEED DATA: GIFT CATALOG, ENCOURAGEMENTS & AD CONFIG
-- ========================================================

-- Gift Catalog Seed
INSERT INTO public.gift_catalog (name_en, name_ta, gift_type, cost_coins, total_portions, emoji, description_en, description_ta) VALUES
('Artisan Chocolate Box', 'சுவையான சாக்லேட் பெட்டி', 'consumable', 60, 14, '🍫', 'Enjoy 1 piece each day! Sender receives a push notification.', 'தினமும் ஒரு சாக்லேட் துண்டு சுவைக்கலாம். அனுப்பியவருக்கு நோட்டிபிகேஷன் செல்லும்.'),
('Mini Bonsai Tree', 'மினி போன்சாய் செடி', 'growing', 80, 1, '🪴', 'Requires daily watering and love from the recipient.', 'பெறுபவர் தினமும் தண்ணீர் ஊற்றி வளர்க்க வேண்டும்.'),
('Rose Quartz Pendant', 'ரோஸ் குவார்ட்ஸ் டாலர்', 'keepsake', 120, 1, '💎', 'A timeless keepsake stored in your story timeline forever.', 'உங்கள் நினைவுகளின் டைம்லைனில் நிரந்தரமாக சேமிக்கப்படும்.'),
('Midnight Mystery Letter', 'நள்ளிரவு ரகசிய கடிதம்', 'timed', 50, 1, '💌', 'Opens automatically at a chosen special hour.', 'நீங்கள் குறிப்பிடும் குறிப்பிட்ட நேரத்தில் மட்டுமே திறக்கும்.'),
('Warm Woolen Scarf', 'கம்பளி சால்வை', 'keepsake', 75, 1, '🧣', 'Wrap them in comfort even across long distances.', 'தூரத்தில் இருந்தாலும் உங்கள் கதகதப்பை உணர வைக்கும்.'),
('Box of Macarons', 'பிரெஞ்சு மக்காரூன்ஸ்', 'consumable', 50, 7, '🧁', '7 delicious treats to sweeten their week.', 'வாரத்தின் 7 நாட்களும் இனிக்க வைக்கும் சுவை.')
ON CONFLICT DO NOTHING;

-- Encouragements Seed (Bilingual)
INSERT INTO public.encouragements (pair_type, text_en, text_ta, category) VALUES
('love', 'True love is choosing each other even on the days that feel a little heavy. You are each other''s peace.', 'காதல் என்பது கடினமான நாட்களிலும் ஒருவருக்கொருவர் துணையாக நிற்பது. நீங்கள் தான் உங்கள் துணையின் மனஅமைதி.', 'daily'),
('love', 'A soft word and a warm hug can heal hours of exhaustion. Check on your person today.', 'ஒரு கனிவான வார்த்தையும் அரவணைப்பும் பல மணிநேர சோர்வை நீக்கும். உங்கள் அன்பிற்கு குரல் கொடுங்கள்.', 'daily'),
('love', 'Your relationship is a garden. Daily check-ins are the sunshine and water it needs to bloom.', 'உங்கள் காதல் ஒரு பூந்தோட்டம். தினசரி உரையாடலே அது மலர தேவையான நீர் மற்றும் சூரிய ஒளி.', 'daily'),
('friend', 'A true friend knows the song in your heart and sings it back to you when you forget the words.', 'உண்மை நண்பன் உன் இதயத்தின் பாடலை அறிவான்; நீ மறக்கும் போது அதை உனக்கு பாடிக்காட்டுவான்.', 'daily'),
('friend', 'Good friends are like stars: you don''t always see them, but you know they''re always there.', 'நல்ல நண்பர்கள் விண்மீன்கள் போன்றவர்கள்; எப்போதும் பார்க்க முடியாவிட்டாலும் அவர்கள் இருப்பதை நீ அறிவாய்.', 'daily'),
('friend', 'Celebrate every small win today. Even a 10-minute focus session counts towards greatness!', 'இன்று உன் ஒவ்வொரு சிறிய வெற்றியையும் கொண்டாடு. 10 நிமிட முயற்சியும் உன்னை உயர்த்தும்!', 'daily')
ON CONFLICT DO NOTHING;

-- Ad Config Seed
INSERT INTO public.ad_config (ad_type, is_enabled, daily_cap, min_interval_minutes) VALUES
('rewarded', true, 6, 0),
('banner', true, 999, 0),
('native', true, 999, 0),
('interstitial', true, 4, 30),
('app_open', true, 4, 240)
ON CONFLICT (ad_type) DO NOTHING;
