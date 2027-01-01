package build.didi.foreman

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Color
import android.view.View
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import org.json.JSONObject

/** The Android side of a drawing's closed frame (lib/platform/drawing/drawing_frame_io.dart). */
class DrawingFrames(private val messenger: BinaryMessenger) :
    PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val channel = MethodChannel(messenger, "$NAME/$viewId")
        return DrawingFrame(context, channel, args as String)
    }

    companion object {
        const val NAME = "build.didi.foreman/drawing"
    }
}

/**
 * A page that a model wrote. It has no address, no network, no files and no touch, and it is told
 * only the theme and the choices. When the page breaks, the app goes on without it.
 */
@SuppressLint("SetJavaScriptEnabled", "ClickableViewAccessibility")
private class DrawingFrame(
    context: Context,
    private val channel: MethodChannel,
    page: String,
) : PlatformView {
    private val frame = FrameLayout(context)
    private var web: WebView? = WebView(context)

    init {
        web?.apply {
            // The page's only script is Foreman's own; its policy stops every other one.
            settings.javaScriptEnabled = true
            settings.blockNetworkLoads = true
            settings.allowFileAccess = false
            settings.allowContentAccess = false
            setBackgroundColor(Color.TRANSPARENT)
            setOnTouchListener { _, _ -> true }
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest) = true

                override fun onPageFinished(view: WebView, url: String?) =
                    channel.invokeMethod("loaded", null)

                // Without this, Android ends the app together with the page.
                override fun onRenderProcessGone(view: WebView, detail: RenderProcessGoneDetail): Boolean {
                    close()
                    channel.invokeMethod("broke", null)
                    return true
                }
            }
            frame.addView(this)
            loadDataWithBaseURL(null, page, "text/html", "utf-8", null)
        }
        channel.setMethodCallHandler { call, result ->
            if (call.method == "show") {
                val shown = JSONObject(call.arguments as Map<*, *>)
                web?.evaluateJavascript("window.postMessage($shown, '*')", null)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }

    override fun getView(): View = frame

    override fun dispose() {
        channel.setMethodCallHandler(null)
        close()
    }

    private fun close() {
        frame.removeAllViews()
        web?.destroy()
        web = null
    }
}
