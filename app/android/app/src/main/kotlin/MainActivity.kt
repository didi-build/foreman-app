package build.didi.foreman

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val gitHubKey = GitHubKey(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        UpdateInstaller(this).listen(messenger)
        Passkeys(this).listen(messenger)
        gitHubKey.listen(messenger)
        flutterEngine.platformViewsController.registry
            .registerViewFactory(DrawingFrames.NAME, DrawingFrames(messenger))
    }

    @Deprecated("Flutter's activity has no newer way to get an answer.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (gitHubKey.onActivityResult(requestCode, data?.data)) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}
