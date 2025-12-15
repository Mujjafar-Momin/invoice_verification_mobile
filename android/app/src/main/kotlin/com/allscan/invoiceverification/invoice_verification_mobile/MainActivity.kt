package com.allscan.invoiceverification.invoice_verification_mobile

import android.app.Activity
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.widget.Toast
import androidx.core.content.edit
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import orbo_sdk.CameraOrboActivity
import android.net.Uri
import androidx.core.net.toUri

class MainActivity : FlutterActivity() {

    companion object {
        @JvmStatic
        var methodChannel: MethodChannel? = null
    }

    private val CHANNEL = "com.allscan.invoiceverification.invoice_verification_mobile/allscan_sdk"
    private val REQUEST_CODE_ORBO = 1001
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        Log.d("AllScan", "configureFlutterEngine called")

        methodChannel?.setMethodCallHandler(null)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        methodChannel?.setMethodCallHandler { call, result ->
            Log.d("AllScan", "Received call: ${call.method}")

            when (call.method) {
                "startMedicineScan" -> {
                    Log.d("AllScan", "Starting CameraOrboActivity")
                    pendingResult = result
                    val intent = Intent(this, CameraOrboActivity::class.java)
                    startActivityForResult(intent, REQUEST_CODE_ORBO)
                }

                "showProductSheetInCamera" -> {
                    val productJson = call.arguments as String
                    val success = CameraOrboActivity.handleFlutterProductSheet(productJson)
                    if (success) {
                        Log.d(
                            "AllScan",
                            "Forwarded 'showProductSheetInCamera' to CameraOrboActivity"
                        )
                        result.success(null)
                    } else {
                        Log.e(
                            "AllScan",
                            "Failed to forward 'showProductSheetInCamera'. CameraOrboActivity is likely not running."
                        )
                        result.error(
                            "NOT_RUNNING",
                            "Camera activity is not active to show sheet.",
                            null
                        )
                    }
                }

                "closeCameraActivity" -> {
                    runOnUiThread {
                        Log.d("AllScan", "Received closeCameraActivity call from Flutter")

                        val cameraActivity = CameraOrboActivity.currentInstance
                        if (cameraActivity != null && !cameraActivity.isFinishing) {
                            cameraActivity.finish()
                            Log.d("AllScan", "CameraOrboActivity closed successfully")
                            result.success(true)
                        } else {
                            Log.w("AllScan", "CameraOrboActivity not active or already finishing")
                            result.success(false)
                        }
                    }
                }

                "clearAllScanPreferences" -> {
                    Log.d("AllScan", "Received clearAllScanPreferences call from Flutter")
                    clearAllScanPreferences()
                    result.success(true)
                }

                "showToast" -> {
                    val message = call.arguments as? String ?: ""
                    Log.d("AllScan", "Showing toast: $message")

                    Handler(Looper.getMainLooper()).post {
                        Toast.makeText(this, message, Toast.LENGTH_SHORT).show()
                    }

                    result.success(null)
                }

                "saveUpdateQuantityEnabled" -> {
                    val value = call.arguments as? String ?: ""
                    Log.d("AllScan", "saveUpdateQuantityEnabled : $value")
                    saveUpdateQuantityEnabled(value)
                    result.success(true)
                }

                "openBrowser" -> {
                    val value = call.arguments as? String ?: ""
                    Log.d("AllScan", "openBrowser : $value")
                    openBrowser(value)
                    result.success(null)
                }

                else -> {
                    Log.w("AllScan", "Method not implemented: ${call.method}")
                    result.notImplemented()
                }
            }
        }
    }

    private fun saveUpdateQuantityEnabled(type: String) {
        getSharedPreferences("allscan_prefs", MODE_PRIVATE).edit {
            putString("update_quantity_enabled", type)
        }
    }

    private fun openBrowser(url: String?) {
        if (url.isNullOrBlank()) {
            Log.d("AllScan", "openBrowser : URL is null or empty $url")
            return
        }

        val uri = url.toUri()

        val intent = Intent(Intent.ACTION_VIEW, uri)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        val packageManager = applicationContext.packageManager
        if (intent.resolveActivity(packageManager) != null) {
            startActivity(intent)
        } else {
            println("openBrowser: No activity found to handle URL = $url")
        }
    }


    private fun clearAllScanPreferences() {
        try {
            getSharedPreferences("allscan_prefs", MODE_PRIVATE)
                .edit {
                    clear()
                }
        } catch (e: Exception) {
            Log.e("AllScan", "Error clearing AllScan preferences", e)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        Log.d(
            "AllScan",
            "onActivityResult() called, requestCode=$requestCode, resultCode=$resultCode"
        )

        if (requestCode == REQUEST_CODE_ORBO && pendingResult != null) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val expiry = data.getStringExtra("expiry")
                val mfg = data.getStringExtra("mfg")
                val batch = data.getStringExtra("batch")
                val mrp = data.getStringExtra("mrp")
                val imagePath = data.getStringExtra("imagePath")
                val scanStatus = data.getStringExtra("scan_status")
                val packageType = data.getStringExtra("package_type")

                val resultMap = hashMapOf(
                    "expiry" to expiry,
                    "mfg" to mfg,
                    "batch" to batch,
                    "mrp" to mrp,
                    "imagePath" to imagePath,
                    "scan_status" to scanStatus,
                    "package_type" to packageType
                )

                Log.d("AllScan", "Scan result returned: $resultMap")
                pendingResult?.success(resultMap)
            } else {
                Log.w("AllScan", "Scan cancelled or invalid result")
                pendingResult?.error("CANCELLED", "Scan cancelled", null)
            }
            pendingResult = null
        }
    }

    override fun onDestroy() {
        Log.d("AllScan", "onDestroy called")
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        pendingResult = null
        super.onDestroy()
    }
}