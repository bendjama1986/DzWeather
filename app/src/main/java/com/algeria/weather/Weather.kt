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
    0 -> "☀️" to "صاحية"
    1, 2 -> "⛅" to "مسحّب شوية"
    3 -> "☁️" to "مغيّم"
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
