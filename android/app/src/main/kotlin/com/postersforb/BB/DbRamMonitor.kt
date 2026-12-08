package com.postersforb.BB

import android.app.ActivityManager
import android.content.Context
import android.os.Debug
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/// DesignBox RAM Monitor Plugin for device memory inspection
class DbRamMonitor: FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "device_memory_info")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getTotalMemory" -> {
                try {
                    val totalMemory = getTotalMemory()
                    result.success(totalMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to get total memory: ${e.message}", null)
                }
            }
            "getAvailableMemory" -> {
                try {
                    val availableMemory = getAvailableMemory()
                    result.success(availableMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to get available memory: ${e.message}", null)
                }
            }
            "getMemoryInfo" -> {
                try {
                    val memoryInfo = getDetailedMemoryInfo()
                    result.success(memoryInfo)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to get memory info: ${e.message}", null)
                }
            }
            "isLowMemoryDevice" -> {
                try {
                    val isLowMemory = isLowMemoryDevice()
                    result.success(isLowMemory)
                } catch (e: Exception) {
                    result.error("MEMORY_ERROR", "Failed to check low memory status: ${e.message}", null)
                }
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun getTotalMemory(): Long {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)

        return if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.JELLY_BEAN) {
            memoryInfo.totalMem
        } else {
            val availableMem = memoryInfo.availMem
            (availableMem * 1.5).toLong()
        }
    }

    private fun getAvailableMemory(): Long {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)
        return memoryInfo.availMem
    }

    private fun getDetailedMemoryInfo(): Map<String, Any> {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memoryInfo = ActivityManager.MemoryInfo()
        activityManager.getMemoryInfo(memoryInfo)

        val totalMemory = getTotalMemory()
        val availableMemory = memoryInfo.availMem
        val usedMemory = totalMemory - availableMemory
        val memoryUsagePercent = if (totalMemory > 0) {
            (usedMemory.toDouble() / totalMemory.toDouble()) * 100.0
        } else {
            0.0
        }

        val runtime = Runtime.getRuntime()
        val maxHeapSize = runtime.maxMemory()
        val totalHeapSize = runtime.totalMemory()
        val freeHeapSize = runtime.freeMemory()
        val usedHeapSize = totalHeapSize - freeHeapSize

        val nativeHeapSize = Debug.getNativeHeapSize()
        val nativeHeapAllocated = Debug.getNativeHeapAllocatedSize()
        val nativeHeapFree = Debug.getNativeHeapFreeSize()

        return mapOf(
            "totalMemory" to totalMemory,
            "availableMemory" to availableMemory,
            "usedMemory" to usedMemory,
            "memoryUsagePercent" to memoryUsagePercent,
            "isLowMemory" to memoryInfo.lowMemory,
            "threshold" to memoryInfo.threshold,
            "maxHeapSize" to maxHeapSize,
            "totalHeapSize" to totalHeapSize,
            "freeHeapSize" to freeHeapSize,
            "usedHeapSize" to usedHeapSize,
            "nativeHeapSize" to nativeHeapSize,
            "nativeHeapAllocated" to nativeHeapAllocated,
            "nativeHeapFree" to nativeHeapFree,
            "sdkVersion" to android.os.Build.VERSION.SDK_INT,
            "deviceModel" to android.os.Build.MODEL,
            "deviceManufacturer" to android.os.Build.MANUFACTURER
        )
    }

    private fun isLowMemoryDevice(): Boolean {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager

        return if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.KITKAT) {
            activityManager.isLowRamDevice
        } else {
            val totalMemory = getTotalMemory()
            totalMemory < 1024 * 1024 * 1024
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
