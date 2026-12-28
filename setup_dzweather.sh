#!/usr/bin/env bash
set -e
P=app/src/main/java/com/algeria/weather
mkdir -p .github/workflows $P app/src/main/res/{drawable,layout,xml}

cat << 'EOF' > .github/workflows/build-apk.yml
name: Build DzWeather APK
on:
  push:
    branches: [ "main", "master" ]
  workflow_dispatch:
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - uses: gradle/actions/setup-gradle@v4
        with:
          gradle-version: '8.7'
      - run: gradle assembleDebug --stacktrace
      - uses: actions/upload-artifact@v4
        with:
          name: DzWeather-debug-apk
          path: app/build/outputs/apk/debug/app-debug.apk
EOF

cat << 'EOF' > gradle.properties
android.useAndroidX=true
org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8
EOF

cat << 'EOF' > settings.gradle.kts
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "DzWeather"
include(":app")
EOF

cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

cat << 'EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.algeria.weather"
    compileSdk = 34
    defaultConfig {
        applicationId = "com.algeria.weather"
        minSdk = 26
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }
    buildFeatures { compose = true }
    composeOptions { kotlinCompilerExtensionVersion = "1.5.14" }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
dependencies {
    implementation(platform("androidx.compose:compose-bom:2024.06.00"))
    implementation("androidx.activity:activity-compose:1.9.0")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.compose.animation:animation-core")
    implementation("androidx.compose.material3:material3")
}
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application
        android:allowBackup="true"
        android:label="طقس الجزائر"
        android:supportsRtl="true"
        android:theme="@android:style/Theme.Material.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <receiver android:name=".WeatherWidgetProvider" android:exported="true">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/weather_widget_info" />
        </receiver>
    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/res/drawable/widget_glass_bg.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <corners android:radius="22dp" />
    <gradient android:angle="135" android:startColor="#E6006233" android:endColor="#CC00361C" />
    <stroke android:width="1dp" android:color="#FFD21034" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/layout/widget_weather.xml
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/widget_root"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/widget_glass_bg"
    android:gravity="center"
    android:orientation="vertical"
    android:padding="12dp">
    <TextView android:id="@+id/widget_wilaya" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="جيجل" android:textColor="#FFFFFF" android:textSize="14sp" android:textStyle="bold" />
    <TextView android:id="@+id/widget_temp" android:layout_width="wrap_content" android:layout_height="wrap_content" android:text="--°C" android:textColor="#FFFFFF" android:textSize="28sp" android:textStyle="bold" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/xml/weather_widget_info.xml
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:minWidth="120dp"
    android:minHeight="70dp"
    android:updatePeriodMillis="1800000"
    android:initialLayout="@layout/widget_weather"
    android:resizeMode="horizontal|vertical"
    android:widgetCategory="home_screen" />
EOF

cat << 'EOF' > $P/Weather.kt
package com.algeria.weather

import android.content.Context
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

data class City(val name: String, val lat: Double, val lon: Double)
data class Day(val date: String, val code: Int, val max: Int, val min: Int, val rain: Int)
data class Report(val temp: Int, val feels: Int, val humidity: Int, val wind: Int, val code: Int, val days: List<Day>)

val cities: List<City> = ("أدرار,27.87,-0.29;الشلف,36.17,1.33;الأغواط,33.80,2.87;أم البواقي,35.88,7.11;باتنة,35.56,6.17;" +
    "بجاية,36.75,5.06;بسكرة,34.85,5.73;بشار,31.62,-2.22;البليدة,36.47,2.83;البويرة,36.37,3.90;تمنراست,22.79,5.52;" +
    "تبسة,35.40,8.12;تلمسان,34.88,-1.32;تيارت,35.37,1.32;تيزي وزو,36.71,4.05;الجزائر,36.75,3.06;الجلفة,34.67,3.26;" +
    "جيجل,36.82,5.77;سطيف,36.19,5.41;سعيدة,34.83,0.15;سكيكدة,36.88,6.91;سيدي بلعباس,35.19,-0.63;عنابة,36.90,7.77;" +
    "قالمة,36.46,7.43;قسنطينة,36.37,6.61;المدية,36.26,2.75;مستغانم,35.93,0.09;المسيلة,35.71,4.54;معسكر,35.40,0.14;" +
    "ورقلة,31.95,5.33;وهران,35.70,-0.63;البيض,33.68,1.02;إليزي,26.48,8.47;برج بوعريريج,36.07,4.76;بومرداس,36.77,3.48;" +
    "الطارف,36.77,8.31;تندوف,27.67,-8.15;تيسمسيلت,35.61,1.81;الوادي,33.37,6.86;خنشلة,35.43,7.14;سوق أهراس,36.29,7.95;" +
    "تيبازة,36.59,2.45;ميلة,36.45,6.26;عين الدفلى,36.26,1.97;النعامة,33.27,-0.31;عين تموشنت,35.30,-1.14;" +
    "غرداية,32.49,3.67;غليزان,35.74,0.56;تيميمون,29.26,0.23;برج باجي مختار,21.33,0.95;أولاد جلال,34.43,5.06;" +
    "بني عباس,30.13,-2.17;عين صالح,27.19,2.48;عين قزام,19.57,5.77;تقرت,33.10,6.06;جانت,24.55,9.48;" +
    "المغير,33.95,5.92;المنيعة,30.58,2.88;أفلو,34.11,2.10;بريكة,35.39,5.37;القنطرة,35.22,5.71;بئر العاتر,34.74,8.06;" +
    "العريشة,34.22,-1.26;قصر الشلالة,35.21,2.32;عين وسارة,35.45,2.91;مسعد,34.16,3.50;قصر البخاري,35.89,2.75;" +
    "بوسعادة,35.21,4.18;الأبيض سيدي الشيخ,32.89,0.55")
    .split(";").map { it.split(",").let { p -> City(p[0], p[1].toDouble(), p[2].toDouble()) } }

fun savedCity(c: Context): City {
    val n = c.getSharedPreferences("dz", 0).getString("city", "جيجل")
    return cities.firstOrNull { it.name == n } ?: cities[0]
}
fun saveCity(c: Context, city: City) =
    c.getSharedPreferences("dz", 0).edit().putString("city", city.name).apply()

fun describe(code: Int): Pair<String, String> = when (code) {
    0 -> "☀️" to "صحو"
    1, 2 -> "⛅" to "غائم جزئياً"
    3 -> "☁️" to "غائم"
    45, 48 -> "🌫️" to "ضباب"
    in 51..57 -> "🌦️" to "رذاذ"
    in 61..67, in 80..82 -> "🌧️" to "أمطار"
    in 71..77, 85, 86 -> "❄️" to "ثلوج"
    in 95..99 -> "⛈️" to "عواصف رعدية"
    else -> "🌡️" to "غير معروف"
}

/** Blocking call: run off the main thread. */
fun fetch(city: City): Report {
    val url = "https://api.open-meteo.com/v1/forecast?latitude=${city.lat}&longitude=${city.lon}" +
        "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m" +
        "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max" +
        "&timezone=auto&forecast_days=7"
    val con = URL(url).openConnection() as HttpURLConnection
    con.connectTimeout = 8000
    con.readTimeout = 8000
    val json = try { JSONObject(con.inputStream.bufferedReader().readText()) } finally { con.disconnect() }
    val now = json.getJSONObject("current")
    val d = json.getJSONObject("daily")
    fun int(key: String, i: Int) = Math.round(d.getJSONArray(key).optDouble(i, 0.0)).toInt()
    val days = (0 until d.getJSONArray("time").length()).map { i ->
        Day(d.getJSONArray("time").getString(i), int("weather_code", i), int("temperature_2m_max", i),
            int("temperature_2m_min", i), int("precipitation_probability_max", i))
    }
    fun cur(key: String) = Math.round(now.getDouble(key)).toInt()
    return Report(cur("temperature_2m"), cur("apparent_temperature"), cur("relative_humidity_2m"),
        cur("wind_speed_10m"), cur("weather_code"), days)
}
EOF

cat << 'EOF' > $P/MainActivity.kt
package com.algeria.weather

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.IOException
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale
import org.json.JSONException

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme(colorScheme = darkColorScheme(primary = Color.White, onPrimary = Color(0xFF006233))) {
                CompositionLocalProvider(LocalLayoutDirection provides LayoutDirection.Rtl) { Screen() }
            }
        }
    }

    @Composable
    private fun Screen() {
        var city by remember { mutableStateOf(savedCity(this)) }
        var report by remember { mutableStateOf<Report?>(null) }
        var failed by remember { mutableStateOf(false) }
        var reload by remember { mutableStateOf(0) }
        var picking by remember { mutableStateOf(false) }

        LaunchedEffect(city, reload) {
            report = null
            failed = false
            try {
                report = withContext(Dispatchers.IO) { fetch(city) }
                WeatherWidgetProvider.refresh(applicationContext)
            } catch (e: IOException) { failed = true }
            catch (e: JSONException) { failed = true }
        }

        Column(
            Modifier.fillMaxSize()
                .background(Brush.verticalGradient(listOf(Color(0xFF006233), Color(0xFF00361C))))
                .systemBarsPadding().padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Button(onClick = { picking = true }) { Text("🇩🇿 ${city.name} ▾", fontSize = 18.sp) }
            AboutButton()
            val r = report
            if (r != null) {
                val (icon, label) = describe(r.code)
                Text(icon, fontSize = 64.sp)
                Text("${r.temp}°", fontSize = 72.sp, color = Color.White)
                Text(label, fontSize = 22.sp, color = Color.White)
                Text("المحسوسة ${r.feels}° • الرطوبة ${r.humidity}% • الرياح ${r.wind} كم/س", color = Color.LightGray)
                AlgeriaCard(r)
                Spacer(Modifier.height(8.dp))
                LazyColumn(Modifier.weight(1f)) {
                    items(r.days) { d ->
                        val day = LocalDate.parse(d.date).format(DateTimeFormatter.ofPattern("EEEE", Locale("ar", "DZ")))
                        Card(Modifier.fillMaxWidth().padding(vertical = 4.dp)) {
                            Row(Modifier.padding(14.dp).fillMaxWidth(), Arrangement.SpaceBetween) {
                                Text(day, Modifier.weight(1f))
                                Text("${describe(d.code).first}  💧${d.rain}%", Modifier.weight(1f))
                                Text("${d.max}° / ${d.min}°")
                            }
                        }
                    }
                }
                Text("البيانات: Open-Meteo.com", fontSize = 11.sp, color = Color.LightGray)
                TextButton(onClick = { reload++ }) { Text("تحديث") }
            } else if (failed) {
                Spacer(Modifier.height(80.dp))
                Text("تعذر الاتصال. تحقق من الإنترنت.", color = Color.White)
                Button(onClick = { reload++ }) { Text("إعادة المحاولة") }
            } else {
                Spacer(Modifier.height(80.dp))
                CircularProgressIndicator()
            }
        }

        if (picking) {
            var query by remember { mutableStateOf("") }
            AlertDialog(
                onDismissRequest = { picking = false },
                confirmButton = { TextButton(onClick = { picking = false }) { Text("إغلاق") } },
                title = { Text("اختر الولاية") },
                text = {
                    Column {
                        OutlinedTextField(query, { query = it }, label = { Text("بحث") }, singleLine = true)
                        LazyColumn(Modifier.height(320.dp)) {
                            items(cities.filter { it.name.contains(query.trim()) }) { c ->
                                Text(c.name, Modifier.fillMaxWidth().clickable {
                                    saveCity(this@MainActivity, c)
                                    city = c
                                    picking = false
                                }.padding(12.dp), fontSize = 18.sp)
                            }
                        }
                    }
                }
            )
        }
    }
}
EOF

cat << 'EOF' > $P/WeatherWidgetProvider.kt
package com.algeria.weather

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import kotlin.concurrent.thread

class WeatherWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val pending = goAsync()
        thread {
            try { draw(context, manager, ids) } finally { pending.finish() }
        }
    }

    companion object {
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, WeatherWidgetProvider::class.java))
            if (ids.isNotEmpty()) thread { draw(context, manager, ids) }
        }

        private fun draw(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val city = savedCity(context)
            val temp = runCatching { fetch(city).let { "${describe(it.code).first} ${it.temp}°C" } }
                .getOrDefault("--°C")
            val views = RemoteViews(context.packageName, R.layout.widget_weather)
            views.setTextViewText(R.id.widget_wilaya, city.name)
            views.setTextViewText(R.id.widget_temp, temp)
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            manager.updateAppWidget(ids, views)
        }
    }
}
EOF

cat << 'EOF' > $P/Algeria.kt
package com.algeria.weather

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import java.time.LocalDate
import java.time.MonthDay
import java.time.temporal.ChronoUnit

/** Traditional farming calendar (approximate Gregorian dates). */
fun season(d: LocalDate): String {
    val m = MonthDay.from(d)
    fun within(a: MonthDay, b: MonthDay) = !m.isBefore(a) && !m.isAfter(b)
    return when {
        m >= MonthDay.of(12, 25) || m <= MonthDay.of(1, 13) -> "الليالي البيض ❄️"
        within(MonthDay.of(1, 14), MonthDay.of(2, 2)) -> "الليالي السود 🥶"
        within(MonthDay.of(3, 10), MonthDay.of(3, 17)) -> "الحسوم 🌬️"
        within(MonthDay.of(7, 25), MonthDay.of(9, 2)) -> "السمايم 🔥"
        m.monthValue in 3..5 -> "الربيع 🌼"
        m.monthValue in 6..8 -> "الصيف ☀️"
        m.monthValue in 9..11 -> "الخريف 🍂"
        else -> "الشتاء 🌧️"
    }
}

/** Amazigh year and days until the next Yennayer (12 January). */
fun yennayer(d: LocalDate): String {
    val thisYear = LocalDate.of(d.year, 1, 12)
    val year = d.year + if (d.isBefore(thisYear)) 949 else 950
    val next = if (d.isAfter(thisYear)) thisYear.plusYears(1) else thisYear
    val left = ChronoUnit.DAYS.between(d, next)
    return if (left == 0L) "أسڨاس أمڨاز! 🎉 يناير ${year}"
    else "السنة الأمازيغية $year • باقي على يناير: $left يوم"
}

fun isShehili(r: Report) = r.temp >= 35 && r.humidity <= 25 && r.wind >= 20

fun advice(r: Report): String = when {
    r.code >= 95 -> "رعد وبرق، ابقى في الدار وبعّد على الوديان ⛈️"
    r.code in 71..77 || r.code == 85 || r.code == 86 -> "راه الثلج! دير بالك في الطريق ❄️"
    r.code in 51..67 || r.code in 80..82 -> "ادّي معاك الباراشي، راهي تصب 🌧️"
    isShehili(r) -> "الشهيلي! اشرب الما بزاف وما تخرجش في القايلة 🥵"
    r.temp >= 35 -> "سخانة قوية، ابقى في الظل واشرب الما 💧"
    r.temp <= 8 -> "البرد قارس، البس القشابية 🧥"
    else -> "الجو مليح، وقت قهوة برّا ☕"
}

@Composable
fun AlgeriaCard(r: Report) {
    val today = LocalDate.now()
    Card(
        Modifier.fillMaxWidth().padding(top = 12.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White, contentColor = Color(0xFF006233))
    ) {
        val m = mood(r)
        var tap by remember(m) { mutableStateOf(0) }
        Row(Modifier.clickable { tap++ }.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
        WeatherMan(m, Modifier.width(72.dp).height(108.dp))
        Column(Modifier.weight(1f).padding(start = 8.dp)) {
            val said = listOf(advice(r)) + sayings(m)
            Text(said[tap % said.size], fontSize = 17.sp)
            Text("اضغط عليّ نزيدك نصيحة 👆", fontSize = 11.sp, color = Color.Gray)
            if (isShehili(r)) Text("⚠️ تنبيه الشهيلي: خطر ضربة الشمس", color = Color(0xFFD21034))
            Text("🌾 ${season(today)}", fontSize = 14.sp)
            Text("ⵣ ${yennayer(today)}", fontSize = 14.sp)
        }
        }
    }
}
EOF

cat << 'EOF' > $P/Man.kt
package com.algeria.weather

import androidx.compose.animation.core.*
import androidx.compose.foundation.Canvas
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.scale
import androidx.compose.ui.graphics.drawscope.translate

enum class Mood { STORM, SNOW, RAIN, SHEHILI, HOT, COLD, NICE }

fun mood(r: Report): Mood = when {
    r.code >= 95 -> Mood.STORM
    r.code in 71..77 || r.code == 85 || r.code == 86 -> Mood.SNOW
    r.code in 51..67 || r.code in 80..82 -> Mood.RAIN
    isShehili(r) -> Mood.SHEHILI
    r.temp >= 35 -> Mood.HOT
    r.temp <= 8 -> Mood.COLD
    else -> Mood.NICE
}

private val skin = Color(0xFFE0AC7E)
private val dark = Color(0xFF2B1B12)
private val red = Color(0xFFD21034)
private val wool = Color(0xFF7A5230)
private val blue = Color(0xFF8ECDF5)

private fun DrawScope.line(c: Color, x1: Float, y1: Float, x2: Float, y2: Float, w: Float) =
    drawLine(c, Offset(x1, y1), Offset(x2, y2), w, StrokeCap.Round)

private fun DrawScope.shape(c: Color, vararg p: Float) {
    val path = Path().apply {
        moveTo(p[0], p[1])
        for (i in 2 until p.size step 2) lineTo(p[i], p[i + 1])
        close()
    }
    drawPath(path, c)
}

@Composable
fun WeatherMan(m: Mood, modifier: Modifier) {
    val cold = m == Mood.COLD || m == Mood.SNOW
    val t by rememberInfiniteTransition(label = "man").animateFloat(
        0f, 1f,
        infiniteRepeatable(tween(if (cold) 180 else 900), RepeatMode.Reverse), label = "t"
    )
    Canvas(modifier) {
        scale(size.width / 100f, pivot = Offset.Zero) {
            translate(left = if (cold) t * 2f else 0f, top = if (cold) 0f else t * 2f) { man(m, t) }
        }
    }
}

private fun DrawScope.man(m: Mood, t: Float) {
    val cold = m == Mood.COLD || m == Mood.SNOW
    val hot = m == Mood.HOT || m == Mood.SHEHILI
    val wet = m == Mood.RAIN || m == Mood.STORM
    // legs and shoes
    line(dark, 42f, 110f, 40f, 140f, 9f)
    line(dark, 58f, 110f, 60f, 140f, 9f)
    line(red, 34f, 143f, 42f, 143f, 7f)
    line(red, 58f, 143f, 66f, 143f, 7f)
    // clothes
    val cloth = when {
        cold -> wool
        wet -> Color(0xFFF2C230)
        hot -> Color(0xFFF5F1E6)
        else -> Color(0xFF2E8B57)
    }
    shape(cloth, 36f, 58f, 64f, 58f, if (cold) 78f else 68f, if (cold) 128f else 112f, if (cold) 22f else 32f, if (cold) 128f else 112f)
    if (cold) line(Color(0xFFD9B98C), 50f, 60f, 50f, 126f, 3f)
    // left arm (waves on a nice day)
    if (m == Mood.NICE) line(cloth, 37f, 64f, 16f, 50f - t * 12f, 8f) else line(cloth, 37f, 64f, 26f, 90f, 8f)
    // right arm and what he holds
    when {
        wet -> {
            line(cloth, 63f, 64f, 76f, 78f, 8f)
            line(dark, 76f, 78f, 66f, 14f, 2.5f)
            drawArc(red, 180f, 180f, true, Offset(30f, 0f), Size(70f, 34f))
        }
        hot -> {
            line(cloth, 63f, 64f, 70f, 50f + t * 6f, 8f)
            drawRoundRect(blue, Offset(64f, 38f + t * 6f), Size(10f, 18f), CornerRadius(3f))
        }
        m == Mood.NICE -> {
            line(cloth, 63f, 64f, 78f, 80f, 8f)
            drawRoundRect(Color.White, Offset(73f, 74f), Size(12f, 11f), CornerRadius(2f))
            drawRect(dark, Offset(74f, 75f), Size(10f, 3f))
            line(Color.Gray, 79f, 70f - t * 4f, 79f, 64f - t * 4f, 1.5f)
        }
        else -> line(cloth, 63f, 64f, 52f, 86f, 8f)
    }
    // hood behind the head
    if (cold) drawCircle(wool, 20f, Offset(50f, 40f))
    // head and face
    drawCircle(skin, 15f, Offset(50f, 43f))
    drawCircle(dark, 2f, Offset(44f, 41f))
    drawCircle(dark, 2f, Offset(56f, 41f))
    line(dark, 43f, 49f, 57f, 49f, 3f) // moustache
    when {
        m == Mood.STORM -> drawCircle(dark, 3f, Offset(50f, 54f))
        m == Mood.NICE -> drawArc(dark, 20f, 140f, false, Offset(44f, 47f), Size(12f, 8f), style = Stroke(1.8f))
        else -> line(dark, 46f, 54f, 54f, 54f, 1.8f)
    }
    // headwear
    if (m == Mood.SHEHILI) {
        drawArc(Color.White, 180f, 180f, true, Offset(32f, 22f), Size(36f, 30f))
        line(Color.White, 36f, 52f, 64f, 52f, 9f) // cheche covering the mouth
        line(Color.White, 34f, 36f, 36f, 68f, 6f)
    } else if (!cold) {
        drawArc(red, 180f, 180f, true, Offset(36f, 24f), Size(28f, 22f)) // chechia
        line(dark, 50f, 24f, 62f, 32f, 2f)
    }
    // weather effects
    if (hot) drawCircle(blue, 2.5f, Offset(68f, 34f + t * 12f))
    if (m == Mood.SNOW) for (i in 0..5) drawCircle(Color(0xFF9DC9EA), 2f, Offset(8f + i * 17f, 8f + ((i * 23f + t * 10f) % 30f)))
    if (m == Mood.STORM) shape(Color(0xFFFFC107), 14f, 4f, 4f, 28f, 12f, 28f, 8f, 46f, 24f, 18f, 15f, 18f, 22f, 4f)
}

fun sayings(m: Mood): List<String> = when (m) {
    Mood.STORM -> listOf("يا لطيف، نحّي الشاحن من البريز! ⚡", "ما توقفش تحت الشجر يا خو 🌳")
    Mood.SNOW -> listOf("سخّن روحك وشوف الغاز مليح، خلّي الهوا يدخل 🔥", "سوق بالعقل، الطريق تزلق 🚗")
    Mood.RAIN -> listOf("بعّد على الواد كي يحمل 🌊", "نقص السرعة، الأرض مبلولة 🚗")
    Mood.SHEHILI -> listOf("غطّي راسك وفمك من الغبرة 🧣", "ما تخليش الدراري في الطوموبيل 🚫")
    Mood.HOT -> listOf("اشرب قبل ما تعطش 💧", "دلاعة باردة وقيلولة، هذا هو 🍉")
    Mood.COLD -> listOf("شربة سخونة ترد الروح 🍲", "ما ترقدش والطابونة شاعلة، رد بالك من الغاز ⚠️")
    Mood.NICE -> listOf("صحّا! خرّج الدراري يتنفسو 🌿", "نهار تاع تحويسة 😄")
}
EOF

cat << 'EOF' > $P/About.kt
package com.algeria.weather

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.Column
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.platform.LocalContext

// بيانات المطوّر
const val DEV_NAME = "محمد بن جامع"
const val DEV_EMAIL = "bendjama1986@gmail.com"

@Composable
fun AboutButton() {
    var open by remember { mutableStateOf(false) }
    val context = LocalContext.current
    TextButton(onClick = { open = true }) { Text("ℹ️ حول التطبيق") }
    if (open) AlertDialog(
        onDismissRequest = { open = false },
        confirmButton = { TextButton(onClick = { open = false }) { Text("إغلاق") } },
        title = { Text("طقس الجزائر 🇩🇿") },
        text = {
            Column {
                Text("الإصدار 1.0")
                Text("تطوير: $DEV_NAME")
                TextButton(onClick = {
                    try {
                        context.startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:$DEV_EMAIL")))
                    } catch (e: ActivityNotFoundException) { }
                }) { Text("✉️ $DEV_EMAIL") }
                Text("بيانات الطقس: Open-Meteo.com")
            }
        }
    )
}
EOF

echo "✅ Done. Now: git add . && git commit -m DzWeather && git push"
