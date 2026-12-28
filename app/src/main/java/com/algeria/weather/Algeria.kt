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
