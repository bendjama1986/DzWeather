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
