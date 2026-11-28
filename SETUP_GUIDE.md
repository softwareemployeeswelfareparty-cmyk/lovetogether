# Love & Friends App (Phase 1) - Complete Setup Guide

This guide walks you through setting up the backend services (Supabase, Custom SMTP, Firebase Cloud Messaging, Edge Functions) and configuring the Android project for local development and Play Store deployment.

---

## 1. Supabase Backend Setup

### A. Create Project & Run SQL Migrations
1. Log in to [Supabase](https://supabase.com) and create a new project.
2. Open the **SQL Editor** in the Supabase Dashboard.
3. Open and execute [`supabase/schema.sql`](file:///c:/Users/Admin/Downloads/love/supabase/schema.sql). This will:
   - Create all tables: `profiles`, `connection_requests`, `pairs`, `pair_members`, `streaks`, `tasks`, `task_progress`, `thoughts`, `quiz_answers`, `listen_sessions`, `listen_reactions`, `pings`, `device_tokens`, and `blocks`.
   - Enable **Row Level Security (RLS)** on every single table.
   - Install database functions: `is_pair_member()`, `is_user_blocked()`, `accept_connection_request()`, `delete_user_account()`.
   - Install the automatic streak update trigger `trg_check_streak_after_task`.
4. Open and execute [`supabase/seed.sql`](file:///c:/Users/Admin/Downloads/love/supabase/seed.sql). This seeds:
   - 30 distinct daily tasks for Couples (`love`)
   - 30 distinct daily tasks for Besties (`friend`)
   - Seed quiz questions and mini-games ("How well do you know me", "Would you rather", etc.).

### B. Enable Realtime
In the Supabase Dashboard:
1. Go to **Database** -> **Replication**.
2. Enable Realtime for the following tables:
   - `listen_sessions` (synced playback state)
   - `listen_reactions` (real-time reaction bar)
   - `pings` (silent pings: "thinking of you")
   - `connection_requests` (instant request notifications)
   - `task_progress` & `streaks` (streak changes)

---

## 2. Real Email OTP & Custom SMTP Setup

### A. Configure Custom SMTP in Supabase
In the Supabase Dashboard:
1. Navigate to **Project Settings** -> **Authentication** -> **SMTP Settings**.
2. Toggle **Enable Custom SMTP**.
3. Supply your custom SMTP provider credentials (e.g. Resend, SendGrid, Amazon SES, or Postmark):
   - **Sender email**: `noreply@love.app` (or your verified domain email)
   - **Sender name**: `Love & Friends`
   - **Host**: `$SMTP_HOST` (e.g., `smtp.resend.com` or `smtp.sendgrid.net`)
   - **Port**: `465` (SSL) or `587` (TLS)
   - **Username**: `$SMTP_USER`
   - **Password**: `$SMTP_PASSWORD`
4. Under **Auth Providers** -> **Email**:
   - Ensure **Enable Email provider** is ON.
   - Disable **Confirm email** if using OTP login only, or keep **Secure email change** enabled.
   - Set **OTP Expiry** to `600` seconds (10 minutes).

### B. Branded OTP Email Template
In the Supabase Dashboard, go to **Authentication** -> **Email Templates** -> **Magic Link / Confirmation / OTP**. Replace the template HTML with the following branded design:

```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Your Verification Code</title>
  <style>
    body { margin: 0; padding: 0; background-color: #140816; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }
    .container { max-width: 480px; margin: 30px auto; background-color: #240c24; border-radius: 24px; padding: 36px 24px; border: 1px solid rgba(255, 75, 114, 0.3); text-align: center; }
    .logo { width: 64px; height: 64px; background: linear-gradient(135deg, #FF3366, #FF758C); border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; margin-bottom: 20px; color: white; font-size: 28px; line-height: 64px; margin-left: auto; margin-right: auto; }
    h1 { color: #ffffff; font-size: 22px; font-weight: 800; margin: 0 0 12px; }
    p { color: #f9d2e0; font-size: 14px; line-height: 1.5; margin: 0 0 20px; }
    .code-box { background-color: #160617; border: 1.5px dashed #FF3366; border-radius: 16px; padding: 16px 12px; font-size: 28px; font-weight: 800; letter-spacing: 6px; color: #ffffff; margin: 20px auto; font-family: 'Courier New', Courier, monospace; white-space: nowrap; word-break: keep-all; display: block; max-width: 360px; box-sizing: border-box; }
    .footer { font-size: 12px; color: rgba(255, 255, 255, 0.4); margin-top: 28px; }
  </style>
</head>
<body>
  <div class="container">
    <div class="logo">❤️</div>
    <h1>Love &amp; Friends</h1>
    <p>Use the verification code below to access your private pair space:<br><span style="color:#FFB8C6; font-size:13px;">கணக்கை உறுதிப்படுத்த கீழே உள்ள சரிபார்ப்புக் குறியீட்டைப் பயன்படுத்தவும்:</span></p>
    <div class="code-box">{{ .Token }}</div>
    <p style="font-size: 13px; color: #f9d2e0;">⏳ This code will expire in <strong>10 minutes</strong>.<br>If you did not request this, you can safely ignore this email.</p>
    <div class="footer">Love &amp; Friends • Daily Streaks, Tasks &amp; Games</div>
  </div>
</body>
</html>
```

---

## 3. Firebase Cloud Messaging (FCM) Wiring

### A. Android Configuration
1. Open the [Firebase Console](https://console.firebase.google.com).
2. Create or select your Firebase project.
3. Add an Android app with package name: `com.twogether.love`.
4. Download `google-services.json` and place it at:
   ```
   android/app/google-services.json
   ```
5. Note: Clean config points are set up in `android/app/src/main/AndroidManifest.xml` with channel `love_app_high_importance_channel`.

### B. Supabase Edge Function (`send-push`)
The Edge Function code is located at [`supabase/functions/send-push/index.ts`](file:///c:/Users/Admin/Downloads/love/supabase/functions/send-push/index.ts).
To deploy:
```bash
# Install Supabase CLI if not installed
npm install -g supabase

# Link your project
supabase link --project-ref <your-project-id>

# Set secret environment variables
supabase secrets set FCM_SERVER_KEY="<your-firebase-server-key-or-service-account>"
supabase secrets set SUPABASE_SERVICE_ROLE_KEY="<your-service-role-key>"

# Deploy the function
supabase functions deploy send-push
```

### Supported Events & Payloads
The Edge Function handles:
1. `connection_request`: Sent when partner enters user handle.
2. `request_accepted`: Sent when receiver taps Accept.
3. `task_completed`: Sent when partner completes today's task.
4. `streak_at_risk`: Triggered at 8:00 PM if task is pending.
5. `nudge_inactivity`: Triggered after 2 days of inactivity (automatically suppresses during quiet hours 10 PM - 8 AM).
6. `silent_ping`: Instant "Thinking of you" heart or star ping.

---

## 4. Deep Links Setup

### A. Android App Links (`https://love.app/u/<handle>`)
Configured in `AndroidManifest.xml`:
```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https" android:host="love.app" android:pathPrefix="/u" />
</intent-filter>
```
Host your `.well-known/assetlinks.json` on `https://love.app/.well-known/assetlinks.json`:
```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.twogether.love",
    "sha256_cert_fingerprints": [
      "<YOUR_RELEASE_KEYSTORE_SHA256>"
    ]
  }
}]
```

### B. Custom URL Scheme (`loveapp://`)
Configured as fallback scheme for local testing:
```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="loveapp" />
</intent-filter>
```

---

## 5. Running the App

### Pass Credentials at Build Time
You can pass your Supabase credentials securely via `--dart-define`:
```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

### Building Release APK / App Bundle
```bash
# Build Android App Bundle for Google Play Store:
flutter build appbundle --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key

# Build standalone APK for testing on Android device:
flutter build apk --release --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```
