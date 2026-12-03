package com.starhold.nativebridge

import android.os.Build
import android.provider.Settings
import android.view.HapticFeedbackConstants
import android.view.Surface
import android.view.View
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot

/**
 * Starhold's bridge to the phone (MOTION-STANDARD.md section 3.10). GDScript reaches it through native.gd:
 *   Engine.get_singleton("StarholdNative")
 * Every call returns at once; anything that touches a View or the window runs on Android's UI thread.
 *  - setFrameRate(hz): asks the panel for hz while the menus move (0 = no preference: the panel drops by itself)
 *  - haptic(kind): the phone's own touch ticks (View.performHapticFeedback), at the strength set in the phone
 *  - maxRefresh(): the panel's highest rate (120 on an S25 Ultra)
 *  - animatorScale(): Settings > Developer options > Animator duration scale (0 = "Remove animations")
 */
class StarholdNative(godot: Godot) : GodotPlugin(godot) {

    override fun getPluginName(): String = "StarholdNative"

    @Volatile private var wantHz = 0f    // what the game asked for last
    private var appliedHz = -1f          // what the surface was told (UI thread only); -1 = tell it again

    /** true: the bridge is here (native.gd checks it once). */
    @UsedByGodot
    fun ready(): Boolean = true

    @UsedByGodot
    fun setFrameRate(hz: Float) {
        wantHz = if (hz > 0f) hz else 0f
        runOnHostThread { applyFrameRate() }
    }

    @UsedByGodot
    fun maxRefresh(): Float {
        val act = activity ?: return 0f
        return try {
            @Suppress("DEPRECATION")
            val display = if (Build.VERSION.SDK_INT >= 30) act.display else act.windowManager.defaultDisplay
            var best = display?.refreshRate ?: 0f
            display?.supportedModes?.forEach { if (it.refreshRate > best) best = it.refreshRate }
            best
        } catch (e: Exception) {
            0f
        }
    }

    @UsedByGodot
    fun animatorScale(): Float {
        val act = activity ?: return 1f
        return try {
            Settings.Global.getFloat(act.contentResolver, Settings.Global.ANIMATOR_DURATION_SCALE, 1f)
        } catch (e: Exception) {
            1f
        }
    }

    /** kind = an android.view.HapticFeedbackConstants value (native.gd names them). */
    @UsedByGodot
    fun haptic(kind: Int) {
        runOnHostThread {
            val view = renderView() ?: activity?.window?.decorView ?: return@runOnHostThread
            view.performHapticFeedback(forThisPhone(kind))
        }
    }

    // CONFIRM, REJECT and the gesture ticks came in Android 11 (API 30); older phones get the nearest older tick
    private fun forThisPhone(kind: Int): Int {
        if (Build.VERSION.SDK_INT >= 30) return kind
        return when (kind) {
            HapticFeedbackConstants.CONFIRM -> HapticFeedbackConstants.VIRTUAL_KEY
            HapticFeedbackConstants.REJECT -> HapticFeedbackConstants.LONG_PRESS
            HapticFeedbackConstants.GESTURE_START, HapticFeedbackConstants.GESTURE_END -> HapticFeedbackConstants.CLOCK_TICK
            else -> kind
        }
    }

    private fun renderView(): View? = try {
        godot.renderView?.view
    } catch (e: Exception) {
        null
    }

    // UI thread. Android 11+: a vote on the game's own surface (seamless changes only, so the panel never blanks);
    // older phones: the window's preferred display mode.
    private fun applyFrameRate() {
        val hz = wantHz
        if (hz == appliedHz) return
        if (Build.VERSION.SDK_INT >= 30) {
            val surface = (renderView() as? android.view.SurfaceView)?.holder?.surface
            if (surface != null && surface.isValid) {
                try {
                    if (Build.VERSION.SDK_INT >= 31) {
                        surface.setFrameRate(hz, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT, Surface.CHANGE_FRAME_RATE_ONLY_IF_SEAMLESS)
                    } else {
                        surface.setFrameRate(hz, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT)
                    }
                    appliedHz = hz
                    return
                } catch (e: Exception) {
                    // fall through to the window's display mode
                }
            }
        }
        val act = activity ?: return
        try {
            val win = act.window
            val lp = win.attributes
            var mode = 0
            if (hz > 0f) {
                @Suppress("DEPRECATION")
                val display = if (Build.VERSION.SDK_INT >= 30) act.display else act.windowManager.defaultDisplay
                val now = display?.mode
                var best = Float.MAX_VALUE
                display?.supportedModes?.forEach {
                    // the same resolution as now, the rate nearest the one asked for
                    if (now == null || (it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight)) {
                        val d = Math.abs(it.refreshRate - hz)
                        if (d < best) {
                            best = d
                            mode = it.modeId
                        }
                    }
                }
            }
            if (lp.preferredDisplayModeId != mode) {
                lp.preferredDisplayModeId = mode
                win.attributes = lp
            }
            appliedHz = hz
        } catch (e: Exception) {
            // no window yet: tried again on the next request or resume
        }
    }

    // a surface made anew (back from the background) forgets its vote: tell it again
    override fun onMainResume() {
        super.onMainResume()
        runOnHostThread {
            appliedHz = -1f
            applyFrameRate()
        }
    }

    override fun onGLSurfaceChanged(gl: javax.microedition.khronos.opengles.GL10?, width: Int, height: Int) {
        super.onGLSurfaceChanged(gl, width, height)
        runOnHostThread {
            appliedHz = -1f
            applyFrameRate()
        }
    }
}
