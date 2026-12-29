package build.didi.foreman

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.hardware.biometrics.BiometricPrompt
import android.net.Uri
import android.os.Build
import android.os.CancellationSignal
import android.provider.DocumentsContract
import android.security.keystore.KeyPermanentlyInvalidatedException
import android.security.keystore.KeyProperties
import android.security.keystore.KeyProtection
import androidx.annotation.RequiresApi
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.security.PrivateKey
import java.security.Signature

private const val ALIAS = "github-archiver"
private const val CHOOSE_FILE = 657
/** A key file is under 4 KB. */
private const val MOST_CHARS = 20_000

/**
 * The key that archives repositories (lib/platform/github/android_signing_key.dart, ADR 0010). It
 * goes into Android's key store, which signs with it after Didi's fingerprint and gives it back to
 * nobody, this app included.
 */
class GitHubKey(private val activity: Activity) {
    private val store by lazy { KeyStore.getInstance("AndroidKeyStore").apply { load(null) } }
    private var choosing: MethodChannel.Result? = null

    /** The file the key came from, until GitHub accepted the key. */
    private var file: Uri? = null

    fun listen(messenger: BinaryMessenger) {
        MethodChannel(messenger, "build.didi.foreman/github-key").setMethodCallHandler { call, result ->
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
                result.error("old_android", null, null)
            } else {
                answer(call, result)
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.P)
    private fun answer(call: MethodCall, result: MethodChannel.Result) = when (call.method) {
        "isHere" -> result.success(store.containsAlias(ALIAS))
        "choose" -> choose(result)
        "removeFile" -> result.success(removeFile())
        "sign" -> sign(
            call.argument<ByteArray>("content")!!,
            call.argument<String>("reason")!!,
            result,
        )
        "forget" -> {
            store.deleteEntry(ALIAS)
            result.success(null)
        }
        else -> result.notImplemented()
    }

    private fun choose(result: MethodChannel.Result) {
        val picker = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(picker, CHOOSE_FILE)
            choosing?.success(false)
            choosing = result
        } catch (error: ActivityNotFoundException) {
            result.error("no_activity", error.message, null)
        }
    }

    /** Whether the answer was for this class. */
    fun onActivityResult(request: Int, chosen: Uri?): Boolean {
        if (request != CHOOSE_FILE) return false
        val result = choosing ?: return true
        choosing = null
        if (chosen == null) {
            result.success(false)
            return true
        }
        try {
            keep(chosen)
            result.success(true)
        } catch (error: Exception) {
            // The kind of error only: its message could quote the file.
            result.error("not_a_key", error.javaClass.simpleName, null)
        }
        return true
    }

    private fun keep(chosen: Uri) {
        val text = activity.contentResolver.openInputStream(chosen)!!.reader().use { reader ->
            val start = CharArray(MOST_CHARS)
            var read = 0
            while (read < start.size) {
                val more = reader.read(start, read, start.size - read)
                if (more < 0) break
                read += more
            }
            String(start, 0, read)
        }
        val key = readGitHubKey(text)
        store.setEntry(
            ALIAS,
            KeyStore.PrivateKeyEntry(key.private, arrayOf(selfSigned(key))),
            KeyProtection.Builder(KeyProperties.PURPOSE_SIGN)
                .setDigests(KeyProperties.DIGEST_SHA256)
                .setSignaturePaddings(KeyProperties.SIGNATURE_PADDING_RSA_PKCS1)
                // Each signature needs a fingerprint, and a fingerprint added later ends the key.
                .setUserAuthenticationRequired(true)
                .setInvalidatedByBiometricEnrollment(true)
                .build(),
        )
        file = chosen
    }

    /** Whether the file is gone. Not every folder lets an app delete from it. */
    private fun removeFile(): Boolean {
        val from = file ?: return false
        file = null
        return try {
            DocumentsContract.deleteDocument(activity.contentResolver, from)
        } catch (_: Exception) {
            false
        }
    }

    @RequiresApi(Build.VERSION_CODES.P)
    private fun sign(content: ByteArray, reason: String, result: MethodChannel.Result) {
        val signature = Signature.getInstance("SHA256withRSA")
        try {
            val key = store.getKey(ALIAS, null) as PrivateKey?
                ?: return result.error("no_key", null, null)
            signature.initSign(key)
        } catch (_: KeyPermanentlyInvalidatedException) {
            store.deleteEntry(ALIAS)
            return result.error("no_key", null, null)
        }
        val executor = ContextCompat.getMainExecutor(activity)
        BiometricPrompt.Builder(activity)
            .setTitle(reason)
            .setNegativeButton("Cancel", executor) { _, _ -> result.success(null) }
            .build()
            .authenticate(
                BiometricPrompt.CryptoObject(signature),
                CancellationSignal(),
                executor,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(unlocked: BiometricPrompt.AuthenticationResult) {
                        try {
                            val opened = unlocked.cryptoObject!!.signature!!
                            opened.update(content)
                            result.success(opened.sign())
                        } catch (error: Exception) {
                            result.error("failed", error.javaClass.simpleName, null)
                        }
                    }

                    override fun onAuthenticationError(code: Int, words: CharSequence) = when (code) {
                        BiometricPrompt.BIOMETRIC_ERROR_USER_CANCELED,
                        BiometricPrompt.BIOMETRIC_ERROR_CANCELED,
                        -> result.success(null)
                        else -> result.error("fingerprint", words.toString(), null)
                    }
                },
            )
    }
}
