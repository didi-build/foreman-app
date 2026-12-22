package build.didi.foreman

import android.app.Activity
import android.os.Build
import androidx.core.content.ContextCompat
import androidx.credentials.CreateCredentialResponse
import androidx.credentials.CreatePublicKeyCredentialRequest
import androidx.credentials.CreatePublicKeyCredentialResponse
import androidx.credentials.CredentialManager
import androidx.credentials.CredentialManagerCallback
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import androidx.credentials.GetPublicKeyCredentialOption
import androidx.credentials.PublicKeyCredential
import androidx.credentials.exceptions.CreateCredentialCancellationException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.NoCredentialException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** The Android side of passkeys (lib/platform/passkeys/android_passkeys.dart). */
class Passkeys(private val activity: Activity) {
    private val manager by lazy { CredentialManager.create(activity) }

    fun listen(messenger: BinaryMessenger) {
        MethodChannel(messenger, "build.didi.foreman/passkeys").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "name" -> result.success(Build.MODEL)
                    "create" -> create(call.arguments as String, result)
                    "use" -> use(call.arguments as String, result)
                    else -> result.notImplemented()
                }
            } catch (error: IllegalArgumentException) {
                // Foreman's options are not what the library expects.
                result.error("options", error.message, null)
            }
        }
    }

    private fun create(options: String, result: MethodChannel.Result) {
        manager.createCredentialAsync(
            activity,
            CreatePublicKeyCredentialRequest(options),
            null,
            ContextCompat.getMainExecutor(activity),
            object : CredentialManagerCallback<CreateCredentialResponse, CreateCredentialException> {
                override fun onResult(response: CreateCredentialResponse) {
                    val made = response as CreatePublicKeyCredentialResponse
                    result.success(made.registrationResponseJson)
                }

                override fun onError(error: CreateCredentialException) = when (error) {
                    is CreateCredentialCancellationException -> result.success(null)
                    else -> result.error("failed", error.type, null)
                }
            },
        )
    }

    private fun use(options: String, result: MethodChannel.Result) {
        manager.getCredentialAsync(
            activity,
            GetCredentialRequest(listOf(GetPublicKeyCredentialOption(options))),
            null,
            ContextCompat.getMainExecutor(activity),
            object : CredentialManagerCallback<GetCredentialResponse, GetCredentialException> {
                override fun onResult(response: GetCredentialResponse) {
                    val used = response.credential as PublicKeyCredential
                    result.success(used.authenticationResponseJson)
                }

                override fun onError(error: GetCredentialException) = when (error) {
                    is GetCredentialCancellationException -> result.success(null)
                    is NoCredentialException -> result.error("none", error.type, null)
                    else -> result.error("failed", error.type, null)
                }
            },
        )
    }
}
