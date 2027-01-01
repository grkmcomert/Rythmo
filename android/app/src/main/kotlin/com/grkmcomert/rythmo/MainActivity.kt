package com.grkmcomert.rythmo

import android.content.Intent
import android.os.Process
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Shorebird güncellemesi yalnız yeni süreçte devreye girer: RestartActivity eskisini kapatıp uygulamayı açar.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rythmo/restart").setMethodCallHandler { call, result ->
            if (call.method == "restart") {
                startActivity(Intent(this, RestartActivity::class.java).putExtra(RestartActivity.PID, Process.myPid()))
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
