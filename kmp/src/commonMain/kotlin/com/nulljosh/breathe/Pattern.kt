package com.nulljosh.breathe

import kotlin.math.PI
import kotlin.math.sin

// The same phase math and presets as ios/App/Pattern.swift. Change both together.

enum class Phase(val label: String) {
    Inhale("Breathe in"),
    HoldIn("Hold"),
    Exhale("Breathe out"),
    HoldOut("Hold"),
    Rest("Be still"),   // the open timer, no pattern to follow
}

/** Where a session is inside one breath cycle. */
data class Tick(
    val phase: Phase,
    val remaining: Double,   // seconds left in this phase
    val scale: Double,       // circle size, 0.45 (empty) to 1 (full)
    val turn: Double,        // how far through the whole breath, 0 to 1
)

data class Pattern(
    val name: String,
    val purpose: String,
    val inhale: Double,
    val holdIn: Double,
    val exhale: Double,
    val holdOut: Double,
) {
    /** The phases this pattern uses, zeros left out. */
    private val steps = listOf(
        Phase.Inhale to inhale, Phase.HoldIn to holdIn, Phase.Exhale to exhale, Phase.HoldOut to holdOut,
    ).filter { it.second > 0 }

    val cycle = inhale + holdIn + exhale + holdOut
    val isOpen = steps.isEmpty()

    /** "4 · 7 · 8", zeros left out. */
    val summary: String
        get() = if (isOpen) "Timer only" else steps.joinToString(" · ") { (_, n) ->
            if (n % 1.0 == 0.0) n.toInt().toString() else n.toString()
        }

    fun tick(at: Double): Tick {
        // Open: no phases to count. The circle swells a little every 12 s and the dot goes round once a minute.
        if (isOpen) return Tick(Phase.Rest, 0.0, 0.72 + 0.04 * sin(at * 2 * PI / 12), at / 60 % 1.0)
        var t = at % cycle
        val turn = t / cycle
        for ((phase, length) in steps) {
            if (t < length) return Tick(phase, length - t, scale(phase, t / length), turn)
            t -= length
        }
        return Tick(Phase.Inhale, inhale, LOW, 0.0)
    }

    private fun scale(phase: Phase, p: Double): Double {
        val eased = p * p * (3 - 2 * p)
        return when (phase) {
            Phase.Inhale -> LOW + (1 - LOW) * eased
            Phase.HoldIn -> 1.0
            Phase.Exhale -> 1 - (1 - LOW) * eased
            Phase.HoldOut -> LOW
            Phase.Rest -> 0.72
        }
    }

    companion object {
        const val LOW = 0.45

        val presets = listOf(
            Pattern("Box", "Steady focus", 4.0, 4.0, 4.0, 4.0),
            Pattern("4-7-8", "Wind down for sleep", 4.0, 7.0, 8.0, 0.0),
            Pattern("Relax", "Let go of tension", 4.0, 0.0, 6.0, 0.0),
            Pattern("Coherent", "Even and balanced", 5.5, 0.0, 5.5, 0.0),
            Pattern("Open", "Sit quietly", 0.0, 0.0, 0.0, 0.0),
        )
    }
}
