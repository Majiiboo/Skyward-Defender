# Luna: SUPPLY PODS and KEYCARDS, in place of the chests and keys (18 pictures)

The prize chests and the keys that open them are painted well, but they look like treasure from a
castle: a strongbox with a lid, a key with teeth. The game is set in space. So the chests become
**supply pods** (the sealed cargo capsules a fleet drops to an outpost) and the keys become
**keycards** (the flat access cards that unlock them).

This brief stands on its own. Everything you need is in this folder.

## What is in this folder

- `OLD_chest_uncommon.webp`, `OLD_chest_epic.webp`, `OLD_chest_legendary.webp`: your three chests
  today, each shown closed and open. They show the three TIERS and their colours, which stay.
  The object itself changes.
- `OLD_key_uncommon.webp`, `OLD_key_epic.webp`, `OLD_key_legendary.webp`: your three keys today.
- `STYLE_your_healing_pod.webp`, `STYLE_your_base_core.webp`: two of your own pictures from the
  game. This is the look to match: clean space-station machinery, smooth panels, glowing light
  lines, a rendered 3D model. The pods should look as if they came from the same factory.

## The three tiers (the colours stay as they are today)

| Tier | Letter in the file names | Light colour | Shell |
|---|---|---|---|
| Uncommon | `u` | teal-green `#3DE0B0` | brushed steel grey |
| Epic | `e` | purple `#A56BFF` | dark charcoal |
| Legendary | `l` | gold `#FFC845` | black with gold trim |

## Rules for all eighteen

- Rendered 3D look. **Plain pure BLACK background.** I cut the black away.
- Seen from in front and a little above, the same angle as your old chests.
- **Nothing cut off and nothing touching the edge of the picture.** Leave a clear black margin all
  round, about a tenth of the picture on each side.
- No text, no numbers, no letters on anything. No floor, no shadow, no smoke.
- Nothing medieval: no wood, no rivets in rows, no hinges, no padlocks, no keyholes, no ornaments.
- `.webp`, with exactly the file names below.

---

## Part 1: three SUPPLY PODS, each as five pictures (15 pictures, each 512 x 512)

**What a supply pod is:** a squat sealed capsule, a little wider than it is tall, like a fat
barrel standing upright with rounded top and bottom. Its shell is in **two halves, a left one and a
right one**, that meet in a straight seam down the middle of the front. On the seam sits a round
**lock disc** about a fifth of the pod's width, with a thin horizontal **card slot** in it and a ring
of light round it. A thin line of light runs down the seam. Under the shell is a low round
**base** on three short stubby feet.

**How it opens (the game moves the pieces, so it is smooth):** the two shell halves slide apart
sideways, one to the left and one to the right. Between them, standing on the base, is a bright
glowing **core**: a ball of light in the tier's colour, held in a small cradle.

So that I can slide the halves myself, each pod comes as FIVE pictures, like your healing pod
came as base, cross and ring. All five on the SAME 512 x 512 canvas, with every piece painted
exactly where it sits when the pod is CLOSED:

| Picture | What it shows |
|---|---|
| `_whole` | The pod sealed and complete. This is the picture shown in the Store, and my guide for putting the pieces together. |
| `_base` | The pod with BOTH shell halves taken away: only the base on its feet, the cradle and the glowing core. |
| `_left` | ONLY the left shell half, where it sits when closed. Nothing else: no base, no core, no right half. It carries the left half of the lock disc. |
| `_right` | ONLY the right shell half, where it sits when closed, with the right half of the lock disc. |
| `_burst` | ONLY LIGHT, no pod at all: a burst of light rays and a few sparkles in the tier's colour, rising and spreading from where the core is, on black. |

The test: if I lay `_left` and `_right` over `_base`, the result must look like `_whole`.

The easiest way to make them: render `_whole` first, then ask for "the same pod with its left
shell half removed", "with its right shell half removed", and so on, at the same angle and size.

The three pods are the same idea at three levels of richness:

### Uncommon: `pod_u_whole.webp`, `pod_u_base.webp`, `pod_u_left.webp`, `pod_u_right.webp`, `pod_u_burst.webp`
A plain field canister. Brushed steel shell with a few scuffs, simple shapes, teal-green light in
the seams and the lock ring. The smallest of the three: it fills about 50% of the picture's width.

### Epic: `pod_e_whole.webp`, `pod_e_base.webp`, `pod_e_left.webp`, `pod_e_right.webp`, `pod_e_burst.webp`
A heavier armoured capsule. Dark charcoal shell halves with an extra raised armour plate on each, purple
light in the seams, and a narrow **window slit** on each half beside the seam, through which the purple core
can be seen glowing even when the pod is closed. It fills about 55% of the picture's width.

### Legendary: `pod_l_whole.webp`, `pod_l_base.webp`, `pod_l_left.webp`, `pod_l_right.webp`, `pod_l_burst.webp`
A vault pod. Glossy black shell halves edged in gold, gold light in the seams, and **two thin gold rings**
floating round its middle, tilted, like the rings of a planet. The rings belong to the `_base`
picture (and show in `_whole`), not to the shell halves. A few small gold specks of light float near it. It fills about 75% of the
picture's width closed (the rings may reach a little further, but must not touch the edge).

---

## Part 2: three KEYCARDS (3 pictures, each 256 x 256)

**What a keycard is:** a flat rectangular card with rounded corners, about the shape of a bank
card but a little thicker, like a slab of dark glass in a thin metal frame. One short end has a
row of small gold contact stripes (the end that goes into the slot). Across the face runs a
**circuit pattern of glowing lines** in the tier's colour, ending in one bright glowing gem-like
dot near the other end. Shown floating, tilted so we see its face and one edge, the contact end
pointing down and to the left.

The same card shape in all three, coloured like its pod:

| File | The card |
|---|---|
| `keycard_u.webp` | Steel frame, teal-green circuit lines and dot. |
| `keycard_e.webp` | Charcoal frame, purple circuit lines and dot, one small notch cut from a corner. |
| `keycard_l.webp` | Black frame edged in gold, gold circuit lines and dot, a faint gold glow round the whole card. |

These are shown very small in the game (about the size of a fingernail), so: thick lines, a big
bright dot, a strong clear outline. Each card fills about 80% of its picture.

---

## Checklist

Eighteen pictures to Rudy as `.webp`, on plain black, with exactly these names:

- [ ] `pod_u_whole.webp`, `pod_u_base.webp`, `pod_u_left.webp`, `pod_u_right.webp`, `pod_u_burst.webp`
      (512 x 512, same canvas, every piece where it sits when the pod is closed)
- [ ] `pod_e_whole.webp`, `pod_e_base.webp`, `pod_e_left.webp`, `pod_e_right.webp`, `pod_e_burst.webp`
- [ ] `pod_l_whole.webp`, `pod_l_base.webp`, `pod_l_left.webp`, `pod_l_right.webp`, `pod_l_burst.webp`
- [ ] `keycard_u.webp`, `keycard_e.webp`, `keycard_l.webp` (256 x 256)

If time is short: the Uncommon pod's five pictures first, so Rudy can say yes to the idea before
the other two are painted.

Thank you!
