package com.postersforb.BB

import android.app.ActivityManager
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class DeviceInfoPlugin(private val context: Context) : MethodCallHandler {
    
    companion object {
        private const val CHANNEL = "device_info"
        
        fun registerWith(flutterEngine: FlutterEngine, context: Context) {
            val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            channel.setMethodCallHandler(DeviceInfoPlugin(context))
        }
    }
    
    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getTotalMemory" -> {
                try {
                    val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val memoryInfo = ActivityManager.MemoryInfo()
                    activityManager.getMemoryInfo(memoryInfo)

                    // Get total memory in bytes
                    val totalMemory = memoryInfo.totalMem
                    result.success(totalMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to get total memory", e.message)
                }
            }
            "getAvailableMemory" -> {
                try {
                    val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val memoryInfo = ActivityManager.MemoryInfo()
                    activityManager.getMemoryInfo(memoryInfo)

                    // Get available memory in bytes
                    val availableMemory = memoryInfo.availMem
                    result.success(availableMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to get available memory", e.message)
                }
            }
            "isLowMemoryDevice" -> {
                try {
                    val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val memoryInfo = ActivityManager.MemoryInfo()
                    activityManager.getMemoryInfo(memoryInfo)

                    // Check if device is in low memory state
                    val isLowMemory = memoryInfo.lowMemory
                    result.success(isLowMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to check low memory state", e.message)
                }
            }
            "getAndroidVersion" -> {
                try {
                    val androidVersion = android.os.Build.VERSION.SDK_INT
                    result.success(androidVersion)
                } catch (e: Exception) {
                    result.error("VERSION_ERROR", "Failed to get Android version", e.message)
                }
            }
            "getDeviceInfo" -> {
                try {
                    val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val memoryInfo = ActivityManager.MemoryInfo()
                    activityManager.getMemoryInfo(memoryInfo)

                    // Get screen dimensions
                    val displayMetrics = context.resources.displayMetrics
                    val screenWidth = displayMetrics.widthPixels
                    val screenHeight = displayMetrics.heightPixels
                    val density = displayMetrics.density
                    val densityDpi = displayMetrics.densityDpi

                    val deviceInfo = mapOf(
                        "totalMemory" to memoryInfo.totalMem,
                        "availableMemory" to memoryInfo.availMem,
                        "isLowMemory" to memoryInfo.lowMemory,
                        "androidVersion" to android.os.Build.VERSION.SDK_INT,
                        "deviceModel" to android.os.Build.MODEL,
                        "deviceManufacturer" to android.os.Build.MANUFACTURER,
                        "isAndroid11OrHigher" to (android.os.Build.VERSION.SDK_INT >= 30),
                        "memoryThreshold" to memoryInfo.threshold,
                        "isLowRamDevice" to if (android.os.Build.VERSION.SDK_INT >= 19) {
                            activityManager.isLowRamDevice
                        } else {
                            memoryInfo.totalMem < 1024 * 1024 * 1024 // Less than 1GB
                        },
                        "screenWidth" to screenWidth,
                        "screenHeight" to screenHeight,
                        "density" to density,
                        "densityDpi" to densityDpi,
                        "aspectRatio" to (screenWidth.toDouble() / screenHeight.toDouble())
                    )
                    result.success(deviceInfo)
                } catch (e: Exception) {
                    result.error("DEVICE_INFO_ERROR", "Failed to get device info", e.message)
                }
            }
            "getScreenDimensions" -> {
                try {
                    val displayMetrics = context.resources.displayMetrics
                    val screenInfo = mapOf(
                        "width" to displayMetrics.widthPixels,
                        "height" to displayMetrics.heightPixels,
                        "density" to displayMetrics.density,
                        "densityDpi" to displayMetrics.densityDpi,
                        "aspectRatio" to (displayMetrics.widthPixels.toDouble() / displayMetrics.heightPixels.toDouble())
                    )
                    result.success(screenInfo)
                } catch (e: Exception) {
                    result.error("SCREEN_ERROR", "Failed to get screen dimensions", e.message)
                }
            }
            "forceGarbageCollection" -> {
                try {
                    // Force garbage collection for memory optimization
                    System.gc()
                    Runtime.getRuntime().gc()

                    // Wait a bit for GC to complete
                    Thread.sleep(100)

                    result.success(true)
                } catch (e: Exception) {
                    result.error("GC_ERROR", "Failed to force garbage collection", e.message)
                }
            }
            else -> {
                result.notImplemented()
            }
        }
    }
}
