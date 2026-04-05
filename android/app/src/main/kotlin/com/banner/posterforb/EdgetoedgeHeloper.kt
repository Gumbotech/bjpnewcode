package com.postersforb.BB

import android.app.Activity
import android.os.Build
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat

/**
 * Helper class to handle edge-to-edge display in a backward compatible way
 */
class EdgeToEdgeHelper {
    companion object {
        /**
         * Enable edge-to-edge display for the given activity
         */
        fun enableEdgeToEdge(activity: Activity) {
            // Make the content appear under the system bars
            WindowCompat.setDecorFitsSystemWindows(activity.window, false)
            
            // Get the controller
            val controller = WindowCompat.getInsetsController(activity.window, activity.window.decorView)
            
            // Configure the behavior of the system bars
            controller.systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        }
    }
}
