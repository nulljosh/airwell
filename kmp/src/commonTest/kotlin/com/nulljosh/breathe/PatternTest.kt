package com.nulljosh.breathe

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

// The same checks as ios/Tests/AirwellTests.swift.
class PatternTest {
    @Test
    fun boxCyclesThroughFourPhases() {
        val box = Pattern.presets[0]
        assertEquals(16.0, box.cycle)
        assertEquals(
            listOf(Phase.Inhale, Phase.HoldIn, Phase.Exhale, Phase.HoldOut, Phase.Inhale),
            listOf(0.0, 4.0, 8.0, 12.0, 16.0).map { box.tick(it).phase },
        )
    }

    @Test
    fun zeroPhasesAreSkipped() {
        val relax = Pattern.presets[2]
        assertEquals(Phase.Exhale, relax.tick(4.0).phase)
        assertEquals("4 · 6", relax.summary)
        assertEquals("5.5 · 5.5", Pattern.presets[3].summary)
    }

    @Test
    fun circleGrowsAndShrinks() {
        val p = Pattern.presets[1]
        assertEquals(Pattern.LOW, p.tick(0.0).scale)
        assertEquals(1.0, p.tick(4.0).scale)
        assertTrue(p.tick(18.999).scale < 0.5)
        assertTrue(p.tick(2.0).scale > Pattern.LOW)
    }

    @Test
    fun openTimerHasNoPattern() {
        val open = Pattern.presets.single { it.isOpen }
        assertEquals("Timer only", open.summary)
        for (i in 0..16) {
            val k = open.tick(i * 7.5)
            assertEquals(Phase.Rest, k.phase)
            assertTrue(k.scale in 0.679..0.761)
            assertTrue(k.turn >= 0 && k.turn < 1)
        }
    }

    @Test
    fun timeLeftReadsAsAClock() {
        assertEquals("3:00", clock(180.0))
        assertEquals("2:05", clock(124.2))
        assertEquals("0:00", clock(-0.01))
    }
}
