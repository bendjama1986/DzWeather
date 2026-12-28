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
