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
