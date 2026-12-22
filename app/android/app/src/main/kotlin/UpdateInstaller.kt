package build.didi.foreman

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/** The Android side of the app's own updates (lib/platform/updates/android_updates.dart). */
class UpdateInstaller(private val activity: Activity) {
    fun listen(messenger: BinaryMessenger) {
        MethodChannel(messenger, "build.didi.foreman/updates").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "installedBuild" -> result.success(installedBuild())
                    "signer" -> result.success(signer())
                    "updatesFolder" -> result.success(updatesFolder().path)
                    "openInstaller" -> {
                        openInstaller(File(call.arguments as String))
                        result.success(null)
                    }
                    "openLink" -> {
                        activity.startActivity(
                            Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)),
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: ActivityNotFoundException) {
                result.error("no_activity", error.message, null)
            }
        }
    }

    private fun installedBuild(): Long {
        val info = packageInfo(0)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            @Suppress("DEPRECATION")
            info.versionCode.toLong()
        }
    }

    /** The SHA-256 of the certificate this app is signed with, as `apksigner` prints it. */
    private fun signer(): String {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo(PackageManager.GET_SIGNING_CERTIFICATES).signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageInfo(PackageManager.GET_SIGNATURES).signatures
        }
        val certificate = signatures!!.first().toByteArray()
        return MessageDigest.getInstance("SHA-256").digest(certificate)
            .joinToString("") { "%02x".format(it) }
    }

    /** Shared with Android's installer, and nothing else is (res/xml/shared_files.xml). */
    private fun updatesFolder() = File(activity.cacheDir, "updates").apply { mkdirs() }

    /** Android asks Didi to confirm, and the first time to allow installs from this app. */
    private fun openInstaller(apk: File) {
        val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.files", apk)
        activity.startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
        )
    }

    private fun packageInfo(flags: Int): PackageInfo =
        activity.packageManager.getPackageInfo(activity.packageName, flags)
}
