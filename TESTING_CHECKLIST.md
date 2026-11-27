# Phase 1 Test Checklist & Verification Guide

This checklist details both automated and manual test procedures for verifying all Phase 1 functionalities of the Love & Friends Android app.

---

## 1. Automated Test Suite

Run the automated test suite from the project root:
```bash
flutter test
```

### Verified Test Cases:
- [x] **Guest Isolation & Zero-Leakage**:
  - `test/guest_isolation_test.dart` -> Confirms Guest Mode populates dummy partner, sample streak, and sample spaces.
  - `test/guest_isolation_test.dart` -> **CRITICAL**: Confirms that signing up or logging into a new real account completely purges all guest state and local caches, ensuring zero leakage of dummy streaks, pairs, or history.
  - `test/guest_isolation_test.dart` -> Verifies write restrictions in Guest Mode trigger `GuestActionRestrictedException`.
- [x] **Streak & 30-Day Tasks Logic**:
  - `test/streak_logic_test.dart` -> Confirms all 30 days of tasks exist for Love space across Questions, Quizzes, Learning Cards, Mini Games, and Activities.
  - `test/streak_logic_test.dart` -> Confirms all 30 days of tasks exist for Friend space with bestie theme.
  - `test/streak_logic_test.dart` -> Confirms `isBothCompleted` requires both partners to complete the activity before the streak increments.
- [x] **Connection Privacy & Theming**:
  - `test/connection_privacy_test.dart` -> Tests Instagram-style handle generation format (`@prefix_123`).
  - `test/connection_privacy_test.dart` -> Tests deep link parsing (`https://love.app/u/<handle>`).
  - `test/connection_privacy_test.dart` -> Tests dynamic theme separation between Love space (`#FF3366`) and Friend space (`#6C5CE7`).

---

## 2. End-to-End Manual Verification Checklist

### Test 1: Real Auth with Email OTP & Cooldown
- [ ] Open the app. Enter an email address and tap **Send Secure OTP**.
- [ ] Verify that a branded email arrives containing the 6-digit code.
- [ ] Verify the 60-second resend cooldown timer is running and the button is disabled until 0s.
- [ ] Enter an invalid code (e.g. `000000`) -> observe clear error state banner.
- [ ] Enter the correct code -> observe successful verification and transition to Onboarding (or Home).

### Test 2: Guest Mode & Isolation Guarantee
- [ ] On the sign-in screen, tap **Continue as Guest (Preview UI)**.
- [ ] Verify that the Guest Banner ("Guest Preview: sample data only") appears at the top.
- [ ] Verify dummy partners ("Alex (Partner)" with 4-day streak, "Jordan (Bestie)" with 8-day streak) are loaded for preview.
- [ ] Tap **Sign Up** from the banner or attempt a write action (send connection request) -> verify the "Sign Up to Save Your Journey" modal appears.
- [ ] Tap **Sign Up with Email OTP** and sign into a fresh account -> verify the account is completely fresh (0 connections, 0 streak, empty history).

### Test 3: First-Time Onboarding Flow
- [ ] Page 1-4: Verify swipeable carousel transitions with 3D orb icons.
- [ ] Choose First Connection Mode: Select **Love Space** or **Friend Space** -> observe 3D Matrix4 perspective tilt on cards and theme preview.
- [ ] Profile Setup:
  - Select an emoji avatar.
  - Type display name -> verify handle automatically generates (e.g. `@alex_481`).
  - Tap regenerate icon -> verify new random handle generates.
  - Tap copy on invite link -> verify `https://love.app/u/<handle>` copied.
- [ ] Notification Pre-Permission:
  - Friendly explanation screen shows benefits (streaks, silent pings, quiet hours).
  - Tap **Enable Notifications** -> verify the system Android 13+ `POST_NOTIFICATIONS` permission dialog triggers.
  - Deny or accept -> verify app handles denial gracefully without crashing.
- [ ] Connect Step: Enter a partner handle or tap **Share Invite Link** (or tap **Skip for now**).

### Test 4: Connections & Strict Privacy
- [ ] User A shares their invite link or gives handle `@userA`.
- [ ] User B goes to **Connections & Requests**, enters `@userA`, picks **Love Space**, and taps **Send Invitation Request**.
- [ ] User A receives notification and sees pending request under **Pending Requests**.
- [ ] User A taps **Accept & Connect**:
  - `accept_connection_request` database RPC creates an isolated pair space.
  - The new space appears in the **Pair Switcher**.
- [ ] Verify RLS Privacy:
  - Query Supabase from an unauthenticated or third-party client: confirm no profile, streak, or activity data is accessible for non-connected users.

### Test 5: Dynamic Theming
- [ ] Open a **Love Space**:
  - Observe romantic theme: floating hearts animation, warm pink/red gradient background, glowing fire streak counter.
- [ ] Switch to a **Friend Space**:
  - Observe theme automatically changes: floating stars animation, cyan/violet gradients, bolt streak counter.

### Test 6: 30-Day Challenge & Streak Auto-Increment
- [ ] Open Day 1 task.
- [ ] User A enters reflection response and taps **Complete Today's Task**.
  - User A's status shows completed, but streak does not increment yet because User B hasn't completed it.
- [ ] User B completes Day 1 task.
  - Database trigger `trg_check_streak_after_task` fires.
  - Current streak increments by 1.
  - Celebration dialog triggers with confetti burst, cheer vibration, and streak banner!

### Test 7: Share Card Generation & Growth Loop
- [ ] From the celebration dialog or completed task screen, tap **Share Streak Story**.
- [ ] Verify the 9:16 story card is generated with:
  - App brand & icon
  - Day number and task title
  - Streak flame badge
  - User's handle & deep link
  - Zero private responses or answers displayed.
- [ ] Tap **Share to Instagram / WhatsApp**:
  - System share sheet launches with the generated PNG image and deep link.

### Test 8: Daily Thought (Mystery Locked State)
- [ ] User A submits a daily thought.
  - User A sees their own thought.
  - Partner's thought is blurred with a lock icon ("Mystery Locked 🔒").
- [ ] User B submits a daily thought.
  - Status banner turns green ("Unlocked! Both submitted today's thoughts").
  - Both thoughts are revealed side-by-side!

### Test 9: Listen Together (Synced Playback)
- [ ] Open **Music** tab.
- [ ] User A taps Play.
  - Audio starts streaming.
  - Realtime event synchronizes User B's device; play button updates to playing in sync.
- [ ] User B scrubs progress bar to 01:15 -> User A's playback seeks to 01:15.
- [ ] Tap reaction emojis (❤️, 🔥, 🎶) -> floating emoji bursts appear in real-time across both screens.

### Test 10: Silent Ping ("Thinking of You")
- [ ] Tap the large heart/star Silent Ping button on the home space.
- [ ] Observe tactile haptic impact.
- [ ] Partner device receives instant vibration and banner ("❤️ Alex sent you a silent heart!").

### Test 11: Settings & Account Deletion
- [ ] In Settings, toggle **Quiet Hours** -> verify Supabase `device_tokens` updates `quiet_hours_enabled`.
- [ ] Toggle **Reduce Motion** -> verify floating particles and tilts disable.
- [ ] Tap **Delete My Account & Data**:
  - Confirmation dialog with warning opens.
  - Confirm deletion: calls `delete_user_account()` RPC which purges profile, tokens, pair spaces, streaks, and auth user.
  - User is immediately signed out and returned to the initial screen.
