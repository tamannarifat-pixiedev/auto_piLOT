package com.aistudio.autopilot.autopilot_flutter

import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Drop-in MainActivity.kt for your Flutter Android Studio project.
 *
 * Setup steps:
 * 1. In android/app/build.gradle(.kts), add:
 *      implementation("androidx.webkit:webkit:1.18.0")
 *      implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
 * 2. Copy LocalProxyBridge.kt from this folder into the same package as MainActivity.kt
 *    (change its `package` line to match your app package).
 * 3. Replace MainActivity.kt with this file (adjust `package` line to match your app).
 * 4. Ensure android:usesCleartextTraffic="true" is set inside <application> in AndroidManifest.xml.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "com.aistudio.autopilot/proxy_bridge"
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "applyUpstreamProxy" -> {
                        val host = call.argument<String>("host")
                        val port = call.argument<Int>("port")
                        val username = call.argument<String>("username").orEmpty()
                        val password = call.argument<String>("password").orEmpty()
                        val protocol = call.argument<String>("protocol") ?: "SOCKS5"

                        val upstream = if (!host.isNullOrBlank() && port != null && port in 1..65535) {
                            ProxySpec(host, port, username, password, protocol)
                        } else null

                        scope.launch {
                            val ok = FlutterLocalProxyBridge.applyUpstreamProxy(upstream)
                            result.success(ok)
                        }
                    }

                    "clearOverride" -> {
                        scope.launch {
                            FlutterLocalProxyBridge.clearOverride()
                            result.success(null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
