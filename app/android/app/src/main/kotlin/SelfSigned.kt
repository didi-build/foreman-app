package build.didi.foreman

import java.security.KeyFactory
import java.security.Signature
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate
import java.security.interfaces.RSAPrivateCrtKey
import java.security.spec.PKCS8EncodedKeySpec
import java.security.spec.RSAPublicKeySpec
import java.util.Base64

private const val INTEGER = 0x02
private const val BIT_STRING = 0x03
private const val OCTET_STRING = 0x04
private const val UTC_TIME = 0x17
private const val SEQUENCE = 0x30

/** One value in DER, the format of keys and certificates. */
private fun der(type: Int, vararg parts: ByteArray): ByteArray {
    val content = parts.fold(ByteArray(0), ByteArray::plus)
    val size = content.size
    val length = when {
        size < 0x80 -> byteArrayOf(size.toByte())
        size < 0x100 -> byteArrayOf(0x81.toByte(), size.toByte())
        else -> byteArrayOf(0x82.toByte(), (size shr 8).toByte(), size.toByte())
    }
    return byteArrayOf(type.toByte()) + length + content
}

private fun bytes(hex: String) = hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

private val rsa = bytes("300d06092a864886f70d0101010500")
private val sha256WithRsa = bytes("300d06092a864886f70d01010b0500")
private const val KIND = "RSA PRIVATE KEY"
private val pem = Regex("-----BEGIN $KIND-----([A-Za-z0-9+/=\\s]+)-----END $KIND-----")

/** The private key in a file as GitHub makes it (PKCS#1). Throws when the file is something else. */
fun readGitHubKey(file: String): RSAPrivateCrtKey {
    val text = requireNotNull(pem.find(file)) { "not a key file from GitHub" }.groupValues[1]
    val key = Base64.getMimeDecoder().decode(text)
    // Java reads PKCS#8 only, which is the same key with its kind in front.
    val pkcs8 = der(SEQUENCE, der(INTEGER, byteArrayOf(0)), rsa, der(OCTET_STRING, key))
    return KeyFactory.getInstance("RSA").generatePrivate(PKCS8EncodedKeySpec(pkcs8)) as RSAPrivateCrtKey
}

/**
 * A certificate for [key], signed by itself. Android's key store takes a private key only together
 * with one. Nobody checks it, so its name is empty and its dates mean nothing.
 */
fun selfSigned(key: RSAPrivateCrtKey): X509Certificate {
    val publicKey = KeyFactory.getInstance("RSA")
        .generatePublic(RSAPublicKeySpec(key.modulus, key.publicExponent))
    val noName = der(SEQUENCE)
    val always = der(
        SEQUENCE,
        der(UTC_TIME, "200101000000Z".toByteArray()),
        der(UTC_TIME, "491231235959Z".toByteArray()),
    )
    val content = der(
        SEQUENCE,
        der(INTEGER, byteArrayOf(1)),
        sha256WithRsa,
        noName,
        always,
        noName,
        publicKey.encoded,
    )
    val signature = Signature.getInstance("SHA256withRSA").run {
        initSign(key)
        update(content)
        sign()
    }
    val certificate = der(
        SEQUENCE,
        content,
        sha256WithRsa,
        der(BIT_STRING, byteArrayOf(0), signature),
    )
    return CertificateFactory.getInstance("X.509")
        .generateCertificate(certificate.inputStream()) as X509Certificate
}
