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
 *  - setFrameRate(hz): asks the panel for hz while the menus move (0 = no preference: the panel drops by itself);
 *    Android 11+ only (a vote on the game's surface): older phones get no request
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

    // UI thread. Android 11+ only: a vote on the game's own surface (seamless changes only, so the panel never
    // blanks). No window display-mode fallback (review 2026-12-03): preferredDisplayModeId outranks the surface
    // vote and stayed pinned (120 Hz, or the fight cap) after a return from the background; on older phones it
    // switched the display mode (a window relayout, maybe a blank) at every park and wake. Phones before
    // Android 11 are almost all 60 Hz: they get no request at all.
    private fun applyFrameRate() {
        if (Build.VERSION.SDK_INT < 30) return
        val hz = wantHz
        if (hz == appliedHz) return
        val surface = (renderView() as? android.view.SurfaceView)?.holder?.surface
        // not made yet (onMainResume runs before the surface is back): onGLSurfaceChanged tells it
        if (surface == null || !surface.isValid) return
        try {
            if (Build.VERSION.SDK_INT >= 31) {
                surface.setFrameRate(hz, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT, Surface.CHANGE_FRAME_RATE_ONLY_IF_SEAMLESS)
            } else {
                surface.setFrameRate(hz, Surface.FRAME_RATE_COMPATIBILITY_DEFAULT)
            }
            appliedHz = hz
        } catch (e: Exception) {
            return
        }
        // a window preference (an older build of this plugin set one) would outrank the vote: clear it
        try {
            val win = activity?.window ?: return
            val lp = win.attributes
            if (lp.preferredDisplayModeId != 0) {
                lp.preferredDisplayModeId = 0
                win.attributes = lp
            }
        } catch (e: Exception) {
            // no window: nothing left over to clear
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
