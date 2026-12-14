package com.andrerinas.openheadunit.utils

import android.animation.ValueAnimator
import android.app.Application
import android.os.Looper
import android.view.View
import android.widget.FrameLayout
import androidx.appcompat.app.AppCompatActivity
import com.andrerinas.openheadunit.R
import com.andrerinas.openheadunit.connection.ConnectionStage
import com.andrerinas.openheadunit.main.HomePrimaryPolicy
import com.andrerinas.openheadunit.main.HomePrimaryPolicy.Connection
import com.andrerinas.openheadunit.main.HomeThemePolicy
import org.junit.Assert.assertFalse
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowChoreographer
import org.robolectric.util.ReflectionHelpers
import java.time.Duration

/** A connection step that stalls must not keep the home redrawing: its light stops by itself. */
@RunWith(RobolectricTestRunner::class)
@Config(application = Application::class, sdk = [34])
class HomeUiHelperShineTest {

    @Test
    fun `the light rests on a stalled step and returns with the next one`() {
        // Robolectric otherwise runs an animation to its end at once.
        ShadowChoreographer.setPaused(true)
        ShadowChoreographer.setFrameDelay(Duration.ofMillis(16))
        val controller = Robolectric.buildActivity(AppCompatActivity::class.java)
        controller.get().setTheme(R.style.AppTheme)
        val activity = controller.setup().get()
        val root = FrameLayout(activity)
        activity.layoutInflater.inflate(R.layout.fragment_home, root, true)
        activity.setContentView(root)
        val settings = Settings(activity)
        val palette = HomeUiHelper.palette(activity, HomeThemePolicy.Mode.DAY)
        val light = root.findViewById<View>(R.id.home_primary_progress_shine)
        val tile = root.findViewById<View>(R.id.wifi_button)

        fun render(stage: ConnectionStage) {
            val decision = HomePrimaryPolicy.decide(HomePrimaryPolicy.Input(
                chosen = setOf(Connection.WIFI), lastConnection = Connection.WIFI, usbPhoneDetected = false,
                sessionActive = false, reconnectTarget = null, wifiScanning = false, stage = stage,
            ))
            HomeUiHelper.applyBar(activity, root, settings, listOf(Connection.WIFI), palette, decision.tiles, decision.stage)
            HomeUiHelper.applyPrimaryCard(activity, root, settings, decision, null, 0, palette)
        }
        /** Robolectric cuts an endless repeat down to one, which would hide the very thing tested. */
        fun repeatForever() {
            val tileSweep = ReflectionHelpers.getField<Any>(tile.getTag(R.id.home_tile_shine), "sweep")
            for (sweep in listOf(light.getTag(R.id.home_progress_shine), tileSweep)) {
                val animator = ReflectionHelpers.getField<ValueAnimator>(sweep, "animator")
                ReflectionHelpers.setField(animator, "mRepeatCount", ValueAnimator.INFINITE)
            }
        }
        fun pass(ms: Long) = shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(ms))
        /** Whether the bar's light moves, and whether the tile is redrawn, over the next half second. */
        fun moving(): Pair<Boolean, Boolean> {
            val seen = mutableSetOf<Float>()
            val band = mutableSetOf<Float>()
            repeat(10) {
                pass(50)
                seen += light.translationX
                band += ReflectionHelpers.getField<Float>(tile.getTag(R.id.home_tile_shine), "travelled")
            }
            return (seen.size > 1) to (band.size > 1)
        }

        render(ConnectionStage.CREATING_NETWORK)
        repeatForever()
        pass(300)
        assertEquals("both lights run at first", true to true, moving())
        pass(10_000)
        assertEquals("both rest once the step drags on", false to false, moving())
        render(ConnectionStage.CREATING_NETWORK)
        assertEquals("the same step again does not wake them", false to false, moving())
        render(ConnectionStage.WAKING_PHONE)
        pass(300)
        assertEquals("the next step does", true to true, moving())
        HomeUiHelper.stopShines(root)
        assertFalse("nothing is left on the bar", light.getTag(R.id.home_progress_shine) != null)
        controller.pause().stop().destroy()
    }
}
