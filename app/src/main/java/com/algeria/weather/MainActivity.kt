package com.algeria.weather

import android.Manifest
import android.annotation.SuppressLint
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.util.Base64
import android.webkit.GeolocationPermissions
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.FileProvider
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.webkit.WebViewAssetLoader
import java.io.File
import kotlin.math.roundToInt

class MainActivity : ComponentActivity() {
    private var origin: String? = null
    private var reply: GeolocationPermissions.Callback? = null
    private lateinit var webView: WebView
    private var topInsetDp: Int = 0
    private var bottomInsetDp: Int = 0

    private val askLocation =
        registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { result ->
            reply?.invoke(origin, result.values.any { it }, false)
            reply = null
        }

    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(Color.TRANSPARENT)
        )

        val assets = WebViewAssetLoader.Builder()
            .addPathHandler("/assets/", WebViewAssetLoader.AssetsPathHandler(this))
            .build()

        webView = WebView(this).apply {
            setBackgroundColor(Color.parseColor("#082228"))
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.setGeolocationEnabled(true)
            settings.mediaPlaybackRequiresUserGesture = false
            webViewClient = object : WebViewClient() {
                override fun shouldInterceptRequest(
                    view: WebView,
                    request: WebResourceRequest
                ): WebResourceResponse? = assets.shouldInterceptRequest(request.url)

                override fun onPageFinished(view: WebView, url: String?) {
                    super.onPageFinished(view, url)
                    pushInsetsToWeb()
                }
            }
            webChromeClient = object : WebChromeClient() {
                override fun onGeolocationPermissionsShowPrompt(
                    o: String,
                    callback: GeolocationPermissions.Callback
                ) {
                    origin = o
                    reply = callback
                    askLocation.launch(
                        arrayOf(
                            Manifest.permission.ACCESS_FINE_LOCATION,
                            Manifest.permission.ACCESS_COARSE_LOCATION
                        )
                    )
                }
            }
            addJavascriptInterface(Bridge(), "Android")
        }

        ViewCompat.setOnApplyWindowInsetsListener(webView) { _, insets ->
            val bars = insets.getInsets(
                WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout()
            )
            val density = resources.displayMetrics.density.coerceAtLeast(1f)
            topInsetDp = (bars.top / density).roundToInt()
            bottomInsetDp = (bars.bottom / density).roundToInt()
            pushInsetsToWeb()
            insets
        }

        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                webView.evaluateJavascript("window.handleAndroidBack && window.handleAndroidBack()") { result ->
                    if (result != "true") {
                        isEnabled = false
                        onBackPressedDispatcher.onBackPressed()
                        isEnabled = true
                    }
                }
            }
        })

        setContentView(webView)
        webView.loadUrl("https://appassets.androidplatform.net/assets/index.html")
    }

    private fun pushInsetsToWeb() {
        if (!::webView.isInitialized) return
        webView.evaluateJavascript(
            "window.setAndroidInsets && window.setAndroidInsets($topInsetDp, $bottomInsetDp);",
            null
        )
    }

    override fun onDestroy() {
        if (::webView.isInitialized) {
            webView.destroy()
        }
        super.onDestroy()
    }

    inner class Bridge {
        @JavascriptInterface
        fun setCity(name: String) {
            val city = cities.firstOrNull { it.name == name } ?: return
            saveCity(applicationContext, city)
            WeatherWidgetProvider.refresh(applicationContext)
        }

        @JavascriptInterface
        fun copyText(text: String) {
            runOnUiThread {
                val cm = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager
                cm.setPrimaryClip(ClipData.newPlainText("DzWeather", text))
                Toast.makeText(this@MainActivity, R.string.copied_toast, Toast.LENGTH_SHORT).show()
            }
        }

        @JavascriptInterface
        fun shareStory(dataUrl: String, cityName: String) {
            val base64 = dataUrl.substringAfter("base64,", "")
            if (base64.isEmpty()) return
            runCatching {
                val bytes = Base64.decode(base64, Base64.DEFAULT)
                val dir = File(cacheDir, "stories").apply { mkdirs() }
                val safeName = cityName.replace(Regex("[^\\p{L}\\p{N}_-]"), "_")
                val outFile = File(dir, "dzweather_${safeName}.png")
                outFile.writeBytes(bytes)
                val uri = FileProvider.getUriForFile(
                    applicationContext,
                    "${applicationContext.packageName}.fileprovider",
                    outFile
                )
                runOnUiThread {
                    val share = Intent(Intent.ACTION_SEND).apply {
                        type = "image/png"
                        putExtra(Intent.EXTRA_STREAM, uri)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    startActivity(Intent.createChooser(share, getString(R.string.share_story_chooser)))
                }
            }
        }
    }
}
