package com.example.onboarding // Double check this matches your AndroidManifest.xml

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class SleepReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        // Null safety check for the intent
        if (intent == null) return
        
        val action = intent.action
        val currentTime = System.currentTimeMillis()
        
        // 1. Target the exact file Flutter's shared_preferences uses
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        
        when (action) {
            Intent.ACTION_SCREEN_OFF -> {
                // Change Log.d to Log.e
             Log.e("SleepTracker", "🌙 Screen Locked: $currentTime")
                // 2. The "flutter." prefix is required for the Dart side to "see" the key
                prefs.edit().putLong("flutter.last_lock_time", currentTime).apply()
            }
            
            Intent.ACTION_USER_PRESENT -> {
                Log.d("SleepTracker", "☀️ Phone Unlocked: $currentTime")
                
                // 3. For testing, we save this immediately without the 20-minute duration check
                // Once testing is done, you can wrap this in a duration logic check
                prefs.edit().putLong("flutter.last_unlock_time", currentTime).apply()
                
                Log.d("SleepTracker", "✅ Unlock time synced to Flutter mailbox")
            }
        }
    }
}