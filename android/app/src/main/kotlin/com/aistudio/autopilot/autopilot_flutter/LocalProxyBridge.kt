package com.aistudio.autopilot.autopilot_flutter

import android.util.Base64
import androidx.webkit.ProxyConfig
import androidx.webkit.ProxyController
import androidx.webkit.WebViewFeature
import kotlinx.coroutines.suspendCancellableCoroutine
import java.io.BufferedInputStream
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.net.URI
import java.nio.charset.StandardCharsets
import java.util.concurrent.Executors
import javax.net.ssl.SSLSocketFactory
import kotlin.coroutines.resume

data class ProxySpec(
    val host: String,
    val port: Int,
    val username: String = "",
    val password: String = "",
    val protocol: String = "SOCKS5"
)

/**
 * Fail-closed loopback proxy bridge for Flutter Android WebView.
 * Routes all WebView HTTP/HTTPS/WS/WSS traffic through 127.0.0.1:<port> with NO direct fallback.
 * Supports HTTP, HTTPS, and SOCKS5 (with optional username/password auth and remote DNS ATYP=0x03).
 */
object FlutterLocalProxyBridge {
    private val acceptExecutor = Executors.newSingleThreadExecutor()
    private val workerExecutor = Executors.newCachedThreadPool()
    private val overrideExecutor = Executors.newSingleThreadExecutor()
    private val lock = Any()
    private var serverSocket: ServerSocket? = null

    @Volatile
    private var currentUpstream: ProxySpec? = null

    private fun ensureBridgeStarted(): Int {
        synchronized(lock) {
            val existing = serverSocket
            if (existing != null && !existing.isClosed) return existing.localPort
            val server = ServerSocket(0, 64, InetAddress.getByName("127.0.0.1"))
            serverSocket = server
            acceptExecutor.execute {
                while (!server.isClosed) {
                    try {
                        val client = server.accept()
                        workerExecutor.execute { handleClient(client) }
                    } catch (_: IOException) {
                        if (server.isClosed) break
                    } catch (_: Exception) {}
                }
            }
            return server.localPort
        }
    }

    suspend fun applyUpstreamProxy(upstream: ProxySpec?): Boolean {
        val supported = try {
            WebViewFeature.isFeatureSupported(WebViewFeature.PROXY_OVERRIDE)
        } catch (_: Exception) {
            false
        }
        if (!supported) {
            currentUpstream = upstream
            return false
        }
        val port = try {
            ensureBridgeStarted()
        } catch (_: Exception) {
            return false
        }
        currentUpstream = upstream
        return suspendCancellableCoroutine { cont ->
            try {
                val config = ProxyConfig.Builder()
                    // No .addDirect() -> fails closed instead of using phone IP
                    .addProxyRule("http://127.0.0.1:$port")
                    .build()
                ProxyController.getInstance().setProxyOverride(config, overrideExecutor) {
                    if (cont.isActive) cont.resume(true)
                }
            } catch (_: Exception) {
                if (cont.isActive) cont.resume(false)
            }
        }
    }

    suspend fun clearOverride() {
        currentUpstream = null
        val supported = try {
            WebViewFeature.isFeatureSupported(WebViewFeature.PROXY_OVERRIDE)
        } catch (_: Exception) {
            false
        }
        if (!supported) return
        suspendCancellableCoroutine { cont ->
            try {
                ProxyController.getInstance().clearProxyOverride(overrideExecutor) {
                    if (cont.isActive) cont.resume(Unit)
                }
            } catch (_: Exception) {
                if (cont.isActive) cont.resume(Unit)
            }
        }
    }

    private fun handleClient(client: Socket) {
        var upstreamSocket: Socket? = null
        try {
            client.soTimeout = 15_000
            val clientIn = BufferedInputStream(client.getInputStream())
            val clientOut = client.getOutputStream()
            val headerBytes = readHttpHeader(clientIn) ?: return
            val headerText = String(headerBytes, StandardCharsets.ISO_8859_1)
            val parts = headerText.lineSequence().firstOrNull()?.trim().orEmpty().split(" ")
            if (parts.size < 2) return sendError(clientOut, 400, "Bad Request")
            val upstream = currentUpstream ?: return sendError(clientOut, 503, "Proxy Required")
            val method = parts[0].uppercase()
            val target = parts[1]
            upstreamSocket = if (upstream.protocol.contains("SOCKS", ignoreCase = true)) {
                handleSocks5(upstream, method, target, headerText, clientIn, clientOut)
            } else {
                handleHttpProxy(upstream, method, headerText, clientIn, clientOut)
            }
        } catch (_: Exception) {
            try { sendError(client.getOutputStream(), 502, "Upstream Proxy Failed") } catch (_: Exception) {}
        } finally {
            try { upstreamSocket?.close() } catch (_: Exception) {}
            try { client.close() } catch (_: Exception) {}
        }
    }

    private fun openUpstreamSocket(upstream: ProxySpec): Socket {
        val raw = Socket()
        raw.connect(InetSocketAddress(upstream.host.trim(), upstream.port), 10_000)
        raw.soTimeout = 30_000
        return if (upstream.protocol.equals("HTTPS", ignoreCase = true)) {
            (SSLSocketFactory.getDefault() as SSLSocketFactory)
                .createSocket(raw, upstream.host.trim(), upstream.port, true)
                .apply { soTimeout = 30_000 }
        } else raw
    }

    private fun handleHttpProxy(
        upstream: ProxySpec,
        method: String,
        rawHeader: String,
        clientIn: InputStream,
        clientOut: OutputStream
    ): Socket {
        val socket = openUpstreamSocket(upstream)
        val upIn = BufferedInputStream(socket.getInputStream())
        val upOut = socket.getOutputStream()
        upOut.write(injectProxyAuth(rawHeader, upstream).toByteArray(StandardCharsets.ISO_8859_1))
        upOut.flush()
        if (method == "CONNECT") {
            val resp = readHttpHeader(upIn) ?: throw IOException("Empty proxy response")
            clientOut.write(resp)
            clientOut.flush()
            if (String(resp, StandardCharsets.ISO_8859_1).lineSequence().firstOrNull().orEmpty().contains(" 200 ")) {
                relay(clientIn, clientOut, upIn, upOut)
            }
        } else {
            relay(clientIn, clientOut, upIn, upOut)
        }
        return socket
    }

    private fun handleSocks5(
        upstream: ProxySpec,
        method: String,
        target: String,
        rawHeader: String,
        clientIn: InputStream,
        clientOut: OutputStream
    ): Socket {
        val (host, port) = parseHostPort(method, target, rawHeader) ?: throw IOException("Bad target")
        val socket = Socket().apply {
            connect(InetSocketAddress(upstream.host.trim(), upstream.port), 10_000)
            soTimeout = 30_000
        }
        val upIn = BufferedInputStream(socket.getInputStream())
        val upOut = socket.getOutputStream()
        val hasAuth = upstream.username.isNotBlank()
        upOut.write(if (hasAuth) byteArrayOf(5, 2, 0, 2) else byteArrayOf(5, 1, 0))
        upOut.flush()
        val mResp = readExact(upIn, 2)
        if (mResp[1].toInt() and 0xFF == 0x02) {
            val u = upstream.username.toByteArray(StandardCharsets.UTF_8)
            val p = upstream.password.toByteArray(StandardCharsets.UTF_8)
            val auth = ByteArrayOutputStream().apply {
                write(1); write(u.size); write(u); write(p.size); write(p)
            }.toByteArray()
            upOut.write(auth); upOut.flush()
            if (readExact(upIn, 2)[1].toInt() != 0) throw IOException("SOCKS5 auth failed")
        } else if (mResp[1].toInt() != 0) {
            throw IOException("SOCKS5 method rejected")
        }
        val hb = host.toByteArray(StandardCharsets.UTF_8)
        val req = ByteArrayOutputStream().apply {
            write(5); write(1); write(0); write(3); write(hb.size); write(hb)
            write((port shr 8) and 0xFF); write(port and 0xFF)
        }.toByteArray()
        upOut.write(req); upOut.flush()
        val reply = readExact(upIn, 4)
        if (reply[1].toInt() != 0) throw IOException("SOCKS5 connect failed")
        when (reply[3].toInt() and 0xFF) {
            1 -> readExact(upIn, 4)
            4 -> readExact(upIn, 16)
            3 -> readExact(upIn, upIn.read())
        }
        readExact(upIn, 2)
        if (method == "CONNECT") {
            clientOut.write("HTTP/1.1 200 Connection Established\r\n\r\n".toByteArray(StandardCharsets.ISO_8859_1))
            clientOut.flush()
        } else {
            val rewritten = rewriteOrigin(rawHeader)
            upOut.write(rewritten.toByteArray(StandardCharsets.ISO_8859_1))
            upOut.flush()
        }
        relay(clientIn, clientOut, upIn, upOut)
        return socket
    }

    private fun injectProxyAuth(rawHeader: String, upstream: ProxySpec): String {
        if (upstream.username.isBlank()) return rawHeader
        val encoded = Base64.encodeToString("${upstream.username}:${upstream.password}".toByteArray(StandardCharsets.UTF_8), Base64.NO_WRAP)
        val lines = rawHeader.split("\r\n").filterNot { it.isEmpty() || it.startsWith("Proxy-Authorization:", true) }
        val sb = StringBuilder()
        lines.forEachIndexed { idx, line ->
            sb.append(line).append("\r\n")
            if (idx == 0) sb.append("Proxy-Authorization: Basic ").append(encoded).append("\r\n")
        }
        return sb.append("\r\n").toString()
    }

    private fun rewriteOrigin(rawHeader: String): String {
        val lines = rawHeader.split("\r\n").toMutableList()
        if (lines.isEmpty()) return rawHeader
        val parts = lines[0].split(" ")
        if (parts.size >= 3 && parts[1].startsWith("http://", true)) {
            val uri = try { URI(parts[1]) } catch (_: Exception) { null }
            if (uri != null) {
                lines[0] = "${parts[0]} ${uri.rawPath.orEmpty().ifBlank { "/" }}${uri.rawQuery?.let { "?$it" }.orEmpty()} ${parts[2]}"
            }
        }
        return lines.joinToString("\r\n")
    }

    private fun parseHostPort(method: String, target: String, rawHeader: String): Pair<String, Int>? {
        if (method == "CONNECT") {
            val i = target.lastIndexOf(':')
            return if (i <= 0) target to 443 else target.substring(0, i).trim('[', ']') to (target.substring(i + 1).toIntOrNull() ?: 443)
        }
        try {
            val u = URI(target)
            if (!u.host.isNullOrBlank()) return u.host to (if (u.port > 0) u.port else if (u.scheme == "https") 443 else 80)
        } catch (_: Exception) {}
        val h = rawHeader.split("\r\n").firstOrNull { it.startsWith("Host:", true) }?.substringAfter(":")?.trim() ?: return null
        val i = h.lastIndexOf(':')
        return if (i > 0 && !h.endsWith("]")) h.substring(0, i).trim('[', ']') to (h.substring(i + 1).toIntOrNull() ?: 80) else h.trim('[', ']') to 80
    }

    private fun readHttpHeader(input: InputStream): ByteArray? {
        val out = ByteArrayOutputStream(); var s = 0
        while (out.size() < 32_768) {
            val b = input.read(); if (b < 0) return if (out.size() == 0) null else out.toByteArray()
            out.write(b)
            s = when (s) {
                0 -> if (b == '\r'.code) 1 else 0
                1 -> if (b == '\n'.code) 2 else if (b == '\r'.code) 1 else 0
                2 -> if (b == '\r'.code) 3 else 0
                3 -> if (b == '\n'.code) return out.toByteArray() else if (b == '\r'.code) 1 else 0
                else -> 0
            }
        }
        throw IOException("Header too large")
    }

    private fun readExact(input: InputStream, count: Int): ByteArray {
        val buf = ByteArray(count); var off = 0
        while (off < count) {
            val n = input.read(buf, off, count - off)
            if (n < 0) throw IOException("EOF")
            off += n
        }
        return buf
    }

    private fun relay(cIn: InputStream, cOut: OutputStream, uIn: InputStream, uOut: OutputStream) {
        val f = workerExecutor.submit { pipe(cIn, uOut) }
        try { pipe(uIn, cOut) } finally { f.cancel(true) }
    }

    private fun pipe(input: InputStream, output: OutputStream) {
        val buf = ByteArray(16_384)
        try { while (true) { val n = input.read(buf); if (n <= 0) break; output.write(buf, 0, n); output.flush() } } catch (_: Exception) {}
    }

    private fun sendError(out: OutputStream, code: Int, title: String) {
        val body = "<h3>$code $title</h3><p>Blocked by AutoPilot IP Shield.</p>".toByteArray(StandardCharsets.UTF_8)
        out.write("HTTP/1.1 $code $title\r\nContent-Type: text/html\r\nContent-Length: ${body.size}\r\nConnection: close\r\n\r\n".toByteArray(StandardCharsets.ISO_8859_1))
        out.write(body); out.flush()
    }
}
