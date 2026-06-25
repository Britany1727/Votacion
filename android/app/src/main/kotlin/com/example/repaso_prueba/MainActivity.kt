package com.example.repaso_prueba

import android.content.Context
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Build
import android.provider.Settings
import androidx.biometric.BiometricManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    private val CHANNEL_BIOMETRIC = "trep/biometric_status"
    private val CHANNEL_FLASHLIGHT = "trep/flashlight"
    private val CHANNEL_DEVICE_HASH = "trep/device_hash"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Biometric Status Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_BIOMETRIC)
            .setMethodCallHandler { call, result ->
                if (call.method == "getBiometricStatus") {
                    val biometricManager = BiometricManager.from(this)
                    val status = hashMapOf<String, Any?>()

                    status["isAvailable"] = biometricManager.canAuthenticate(
                        BiometricManager.Authenticators.BIOMETRIC_WEAK
                    ) == BiometricManager.BIOMETRIC_SUCCESS

                    status["isEnrolled"] = biometricManager.canAuthenticate(
                        BiometricManager.Authenticators.BIOMETRIC_WEAK
                    ) != BiometricManager.BIOMETRIC_ERROR_NO_ENROLLED

                    val hasFacial = biometricManager.canAuthenticate(
                        BiometricManager.Authenticators.BIOMETRIC_STRONG
                    ) == BiometricManager.BIOMETRIC_SUCCESS

                    status["hasBackup"] = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
                            biometricManager.canAuthenticate(
                                BiometricManager.Authenticators.DEVICE_CREDENTIAL
                            ) == BiometricManager.BIOMETRIC_SUCCESS

                    result.success(status)
                } else {
                    result.notImplemented()
                }
            }

        // Flashlight Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_FLASHLIGHT)
            .setMethodCallHandler { call, result ->
                val cameraManager = getSystemService(Context.CAMERA_SERVICE) as CameraManager
                try {
                    val cameraId = cameraManager.cameraIdList.firstOrNull { id ->
                        val chars = cameraManager.getCameraCharacteristics(id)
                        val facing = chars.get(CameraCharacteristics.LENS_FACING)
                        facing == CameraCharacteristics.LENS_FACING_BACK
                    }

                    if (cameraId == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }

                    when (call.method) {
                        "turnOn" -> {
                            cameraManager.setTorchMode(cameraId, true)
                            result.success(true)
                        }
                        "turnOff" -> {
                            cameraManager.setTorchMode(cameraId, false)
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.success(false)
                }
            }

        // Device Hash Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_DEVICE_HASH)
            .setMethodCallHandler { call, result ->
                if (call.method == "getDeviceHash") {
                    try {
                        val androidId = Settings.Secure.getString(
                            contentResolver,
                            Settings.Secure.ANDROID_ID
                        )
                        val digest = MessageDigest.getInstance("SHA-256")
                        val hash = digest.digest(androidId.toByteArray())
                            .joinToString("") { "%02x".format(it) }
                        result.success(hash)
                    } catch (e: Exception) {
                        result.error("HASH_ERROR", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
