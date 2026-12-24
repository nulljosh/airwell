package com.nulljosh.breathe

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import kotlin.math.PI
import kotlin.math.ceil
import kotlin.math.cos
import kotlin.math.sin

// The colours in web/tokens.css. Light first, dark follows the system.
private val Light = lightColorScheme(
    primary = Color(0xFF0A62D8), onPrimary = Color.White,
    background = Color.White, onBackground = Color(0xFF1D1D1F),
    surface = Color.White, onSurface = Color(0xFF1D1D1F), onSurfaceVariant = Color(0xFF6E6E73),
    secondaryContainer = Color(0xFFE5E5EA), onSecondaryContainer = Color(0xFF1D1D1F),
    outline = Color(0xFFC7C7CC),
)
private val Dark = darkColorScheme(
    primary = Color(0xFF4DA3FF), onPrimary = Color.Black,
    background = Color.Black, onBackground = Color(0xFFF5F5F7),
    surface = Color.Black, onSurface = Color(0xFFF5F5F7), onSurfaceVariant = Color(0xFFAEAEB2),
    secondaryContainer = Color(0xFF3A3A3C), onSecondaryContainer = Color(0xFFF5F5F7),
    outline = Color(0xFF545458),
)

/** The whole app. [insets] keeps it clear of the system bars, [onRunning] lets a phone keep its screen on. */
@Composable
fun App(insets: Modifier = Modifier, onRunning: (Boolean) -> Unit = {}) {
    var pattern by remember { mutableStateOf(Pattern.presets[0]) }
    var minutes by remember { mutableStateOf(3) }
    var running by remember { mutableStateOf(false) }
    var elapsed by remember { mutableStateOf(0.0) }
    var ended by remember { mutableStateOf(false) }
    val total = minutes * 60.0

    LaunchedEffect(running) {
        onRunning(running)
        if (!running) return@LaunchedEffect
        val start = withFrameNanos { it }
        while (elapsed < total) elapsed = withFrameNanos { (it - start) / 1e9 }
        ended = true
        running = false
    }

    MaterialTheme(if (isSystemInDarkTheme()) Dark else Light) {
        Surface(Modifier.fillMaxSize(), color = MaterialTheme.colorScheme.background) {
            Column(
                insets.fillMaxSize().padding(24.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                val tick = if (running) pattern.tick(elapsed) else null
                Text(
                    tick?.phase?.label ?: if (ended) "This breath is enough." else pattern.name,
                    style = MaterialTheme.typography.headlineMedium,
                )
                Text(
                    if (running) "${clock(total - elapsed)} left" else "${pattern.purpose}, ${pattern.summary}",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
                BreathCircle(tick, Modifier.weight(1f).fillMaxWidth())
                if (!running) {
                    Choices(Pattern.presets, pattern, { it.name }) { pattern = it; ended = false }
                    Choices(listOf(1, 3, 5, 10), minutes, { "$it min" }) { minutes = it; ended = false }
                }
                Button(
                    onClick = {
                        elapsed = 0.0
                        ended = false
                        running = !running
                    },
                    modifier = Modifier.widthIn(max = 480.dp).fillMaxWidth().height(48.dp),
                ) { Text(if (running) "End" else "Begin") }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun <T> Choices(all: List<T>, selected: T, label: (T) -> String, choose: (T) -> Unit) {
    FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.CenterHorizontally)) {
        all.forEach { FilterChip(selected = it == selected, onClick = { choose(it) }, label = { Text(label(it)) }) }
    }
}

/** The breathing circle inside its ring. A dot rides the ring, once round per breath. */
@Composable
private fun BreathCircle(tick: Tick?, modifier: Modifier) {
    val colour = MaterialTheme.colorScheme.primary
    Box(modifier, contentAlignment = Alignment.Center) {
        Canvas(Modifier.fillMaxSize()) {
            val ring = minOf(size.minDimension / 2 - 8.dp.toPx(), 200.dp.toPx())
            if (ring <= 0) return@Canvas
            drawCircle(colour.copy(alpha = 0.28f), ring, style = Stroke(4.dp.toPx()))
            val full = ring * 0.88f * (tick?.scale ?: 0.7).toFloat()
            drawCircle(colour.copy(alpha = 0.16f), full)
            drawCircle(colour, full * 0.78f)
            if (tick != null) {
                val angle = tick.turn * 2 * PI - PI / 2
                drawCircle(colour, 7.dp.toPx(), center + Offset((cos(angle) * ring).toFloat(), (sin(angle) * ring).toFloat()))
            }
        }
        if (tick != null && tick.phase != Phase.Rest) {
            Text(
                ceil(tick.remaining).toInt().toString(),
                color = MaterialTheme.colorScheme.onPrimary,
                style = MaterialTheme.typography.headlineMedium,
            )
        }
    }
}

/** "2:05" */
internal fun clock(seconds: Double): String {
    val s = ceil(seconds).toInt().coerceAtLeast(0)
    return "${s / 60}:${(s % 60).toString().padStart(2, '0')}"
}
