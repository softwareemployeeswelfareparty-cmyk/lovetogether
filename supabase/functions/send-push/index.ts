// ========================================================
// SUPABASE EDGE FUNCTION: send-push
// Handles FCM Push Notifications for Pair Events & Nudges
// ========================================================

import { serve } from "https://deno.land/std@0.177.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const FCM_SERVER_KEY = Deno.env.get("FCM_SERVER_KEY") ?? "";

interface PushPayload {
  recipient_user_id: string;
  title: string;
  body: string;
  pair_id?: string;
  event_type: "connection_request" | "request_accepted" | "task_completed" | "streak_at_risk" | "nudge_inactivity" | "silent_ping";
  deep_link?: string;
  custom_data?: Record<string, string>;
}

serve(async (req: Request) => {
  // CORS headers
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST, OPTIONS",
        "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      },
    });
  }

  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);
    const payload: PushPayload = await req.json();

    const { recipient_user_id, title, body, pair_id, event_type, deep_link, custom_data } = payload;

    if (!recipient_user_id) {
      return new Response(JSON.stringify({ error: "Missing recipient_user_id" }), { status: 400 });
    }

    // 1. Fetch user device tokens and notification preferences
    const { data: devices, error: devError } = await supabase
      .from("device_tokens")
      .select("fcm_token, notifications_enabled, quiet_hours_enabled, quiet_hours_start, quiet_hours_end")
      .eq("user_id", recipient_user_id);

    if (devError || !devices || devices.length === 0) {
      return new Response(JSON.stringify({ message: "No active device tokens found for user" }), { status: 200 });
    }

    // Check quiet hours if it's a nudge or ping
    const currentHourUtc = new Date().getUTCHours(); // In a real setup, calculate user local time or offset
    const activeTokens: string[] = [];

    for (const dev of devices) {
      if (!dev.notifications_enabled) continue;

      if (event_type === "nudge_inactivity" && dev.quiet_hours_enabled) {
        // e.g. 22:00 to 08:00
        const start = dev.quiet_hours_start ?? 22;
        const end = dev.quiet_hours_end ?? 8;
        const inQuietHours = start > end 
          ? (currentHourUtc >= start || currentHourUtc < end)
          : (currentHourUtc >= start && currentHourUtc < end);

        if (inQuietHours) {
          console.log(`Skipping nudge for user ${recipient_user_id} due to quiet hours`);
          continue;
        }
      }

      activeTokens.push(dev.fcm_token);
    }

    if (activeTokens.length === 0) {
      return new Response(JSON.stringify({ message: "Notifications skipped due to preferences or quiet hours" }), { status: 200 });
    }

    // 2. Dispatch FCM Message
    const fcmResults = [];
    for (const token of activeTokens) {
      const fcmMessage = {
        to: token,
        priority: "high",
        notification: {
          title,
          body,
          sound: "default",
          android_channel_id: "love_app_high_importance_channel",
        },
        data: {
          click_action: "FLUTTER_NOTIFICATION_CLICK",
          pair_id: pair_id ?? "",
          event_type,
          deep_link: deep_link ?? `app.link/pair/${pair_id ?? ""}`,
          ...(custom_data ?? {}),
        },
      };

      const res = await fetch("https://fcm.googleapis.com/fcm/send", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `key=${FCM_SERVER_KEY}`,
        },
        body: JSON.stringify(fcmMessage),
      });

      const resJson = await res.json();
      fcmResults.push({ token, status: res.status, result: resJson });
    }

    return new Response(JSON.stringify({ success: true, delivered: fcmResults.length, results: fcmResults }), {
      headers: { "Content-Type": "application/json" },
      status: 200,
    });
  } catch (err: any) {
    return new Response(JSON.stringify({ error: err.message }), { status: 500 });
  }
});
