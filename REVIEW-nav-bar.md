# The bottom bar: the floating crystal, finished (2026-12-02)

Rudy chose look B ("I like B, plus the names") and asked whether the raised bump could follow the open tab
with a smooth animation. It now does.

## What changed
- **The raised socket follows the open tab.** The round bump that breaks the bar's top edge (its bowl,
  lit ring, glass lens and glow) now belongs to whichever tab is open. Tap another tab and the socket glides
  there: a springy slide with one soft overshoot (0.36 s, the same feel as before), starting just after the
  page is built so a slow page cannot make it stutter. The bar's top edge flows into the bump the whole way
  (one smooth outline, no popping); the socket stretches a little on the way and leaves a short streak of
  light along the bar. On Home it sits under Battle, as before, with a warm touch on its ring and the slow
  breathing ring.
- **Icons rise into the bowl as the socket arrives**, and the old icon settles back down as it leaves (their
  size and height follow the socket, not the tap). The tapped icon still lights up at once, so the finger is
  answered on the same frame.
- **Names under every tab** (Store, Heroes, Battle, Modes, Quests). The open one is lit: cyan, Battle gold,
  with a soft glow. The others are a calm blue-grey that still reads. They sit clear of the icons and the ring.
- **Closed icons in soft full colour** (only a touch calmer and darker), a little smaller than the open one.
- **Red dots** sit on each icon's top-right corner and move with the icon.
- **Phone gesture bar:** the bar now reads the phone's bottom inset and floats above the gesture strip
  instead of using a fixed gap; the pages above still end at the bar's top.
  It asks the phone once and again only when the window changes size (asking every frame is a slow
  call on Android; review fix). With the APK's immersive mode the inset is probably 0; a swipe-up that
  shows the system bars for a moment does not resize the window, so the bar does not jump.
- Still ONE shader quad that never reads the screen (cheap on the phone). The old glass-pill look and its
  screen copy (nav_glass*.gdshader) were removed: nothing used them any more.

## Pictures
captures_review/navfinal_home, _store, _heroes, _modes, _quests, and navfinal_slide_1..6 (Store to Quests).
captures_review/navfinal_bars/ holds the bar alone at twice the size. Made by tools/dev/nav_capture.gd.

## Not checked
- Not seen on a phone: what the S25 really reports for the bottom inset with immersive mode on, at rest
  and after a swipe-up (tested only with a pretend 24-unit strip on the PC),
  frame times, and how the glide feels under a finger.
- No Luna brief was needed: her icons sit well in the bowl as they are.
- Battery saver: the breathing ring is off there (as before); the glide was not captured in that mode.

## Small taste questions for Rudy
- The glide is quick (about a third of a second). Slower, or as is?
- Battle's ring has a slight warm gold touch when open. Keep, or plain cyan like the others?
