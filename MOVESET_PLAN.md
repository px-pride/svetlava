# Svetlava Moveset Implementation Plan

> Cross-referenced from: design doc PDF, existing build audit, workshop reference code (ROB, IC, Domenica, Morshu, Toon Link), base cast frame data CSVs.

---

## Table of Contents

1. [Character Stats](#1-character-stats)
2. [Custom Mechanics Architecture](#2-custom-mechanics-architecture)
3. [Normals - Jab & Dash Attack](#3-normals---jab--dash-attack)
4. [Normals - Tilts](#4-normals---tilts)
5. [Normals - Smash Attacks](#5-normals---smash-attacks)
6. [Aerials](#6-aerials)
7. [Specials](#7-specials)
8. [Script Architecture Summary](#8-script-architecture-summary)
9. [Implementation Order](#9-implementation-order)

---

## 1. Character Stats

The existing init.gml stats are reasonable for a mid-weight fire character. Proposed adjustments based on the design doc's "giraffe" identity (tall, slightly heavy, moderate speed):

| Stat | Current | Proposed | Rationale |
|------|---------|----------|-----------|
| `knockback_adj` | 1.0 | **0.95** | Slightly heavy (giraffe). Between Kragg 0.9 and Zetter 1.0 |
| `walk_speed` | 3.25 | 3.25 | Fine, matches Zetter/Forsburn range |
| `dash_speed` | 6.5 | 6.5 | Fine, matches Clairen/Zetter |
| `initial_dash_speed` | 7.0 | 7.0 | Fine |
| `jump_speed` | 11.0 | 11.0 | Fine, good vertical reach for giraffe |
| `air_max_speed` | 4.0 | 4.0 | Average, fine |
| `max_fall` | 10.0 | 10.0 | Fine, standard faller |
| `gravity_speed` | 0.5 | 0.5 | Standard |
| `max_djumps` | 1 | 1 | Standard |
| `char_height` | 52 | **58** | Taller than average (giraffe neck) |
| `prat_land_time` | 10 | **6** | USpecial has no freefall, so this only matters for edge cases |

**No-change needed**: Most stats are already well-calibrated. The main additions are custom mechanic variables (see next section).

### New Variables to Add to init.gml

```gml
// === Lava Stacks ===
// (no variables on self - stacks are tracked on opponents via other_init.gml)

// === Heated Hoofs (shared USpecial/FSpecial fuel) ===
hoof_charges = 3       // current charges, resets on land
hoof_max_charges = 3   // max charges

// === Bury (DSmash) ===
// (tracked on opponents via other_init.gml)

// === VFX ===
lava_pop_fx = hit_fx_create(sprite_get("lava_pop_fx"), 16)
lava_stack_fx = hit_fx_create(sprite_get("lava_stack_fx"), 12)
fire_hfx = hit_fx_create(sprite_get("fire_hfx"), 20)  // already referenced in bair/dair
```

---

## 2. Custom Mechanics Architecture

### 2A. Lava Stacks (Core Mechanic)

**Design spec**: NSpecial projectile applies stacks (max 3). Any hit from Svetlava ignites one stack. Ignited stack pops 6-10 frames later with SET knockback/damage. All stacks clear on Svetlava's death.

**Architecture** (following Morshu lamp oil pattern):

#### `other_init.gml` - Declare stack variables on ALL players
```gml
// Lava stacks
lava_stacks = 0           // 0-3 active stacks on this player
lava_stack_owner = noone  // which Svetlava applied the stacks
lava_pop_timer = 0        // countdown to pop after ignition
lava_pop_count = 0        // how many stacks to pop (queued)

// Bury (DSmash)
svetlava_bury_timer = 0   // frames remaining in bury state
svetlava_maybe_bury = 0   // pending bury (waits for ground contact)
```

#### `hit_player.gml` - Apply stacks & ignite on hit
```gml
// --- APPLY STACKS (NSpecial projectile hit) ---
if (my_hitboxID.attack == AT_NSPECIAL && my_hitboxID.hbox_num == 1) {
    if (hit_player_obj.lava_stacks < 3) {
        hit_player_obj.lava_stacks++
        hit_player_obj.lava_stack_owner = id
        // VFX: show stack applied
        spawn_hit_fx(hit_player_obj.x, hit_player_obj.y, lava_stack_fx)
    }
}

// --- IGNITE STACKS (any non-NSpecial hit) ---
if (my_hitboxID.attack != AT_NSPECIAL) {
    if (hit_player_obj.lava_stacks > 0 && hit_player_obj.lava_stack_owner == id) {
        if (hit_player_obj.lava_pop_timer == 0) {
            hit_player_obj.lava_pop_timer = 8  // 8 frames until pop (middle of 6-10 range)
            hit_player_obj.lava_pop_count = 1  // pop 1 stack per hit
        }
    }
}
```

#### `update.gml` - Tick pop timer & create pop hitbox
```gml
// === Lava Stack Pop System ===
with (oPlayer) {
    if (lava_pop_timer > 0 && lava_stack_owner != noone && instance_exists(lava_stack_owner)) {
        lava_pop_timer--
        if (lava_pop_timer <= 0 && lava_pop_count > 0) {
            // Pop one stack
            lava_stacks = max(0, lava_stacks - 1)
            lava_pop_count = 0
            // Create set-KB pop hitbox owned by Svetlava
            with (lava_stack_owner) {
                var pop_hbox = create_hitbox(AT_NSPECIAL, 2, other.x, other.y)
                // hitbox 2 on NSpecial = the pop hitbox (defined in nspecial.gml)
            }
            // VFX
            if (instance_exists(lava_stack_owner)) {
                spawn_hit_fx(x, y, lava_stack_owner.lava_pop_fx)
            }
        }
    }
}

// === Heated Hoofs Recharge ===
if (!free) {
    hoof_charges = hoof_max_charges  // full reset on landing
}

// === Bury System (Domenica pattern) ===
with (oPlayer) {
    if (svetlava_maybe_bury > 0) {
        if (free) {
            svetlava_maybe_bury--
        } else {
            svetlava_bury_timer = 90  // ~1.5 seconds, comparable to DK side-B SSB4
            svetlava_maybe_bury = 0
        }
    }
    if (svetlava_bury_timer > 0) {
        svetlava_bury_timer--
        // Mash out: reduce timer faster based on button presses (standard RoA pattern)
        // svetlava_bury_timer -= (button mash reduction)
        if (svetlava_bury_timer <= 0 || free) {
            svetlava_bury_timer = 0
            visible = true
            if (free) vsp = -10  // pop out upward if knocked free
        } else {
            hsp = 0
            vsp = 0
            set_state(PS_HITSTUN_LAND)
            visible = false
            x += (floor(svetlava_bury_timer / 4) % 2 == 0 ? 1 : -1)  // shake
        }
    }
}
```

#### `death.gml` - Clear all stacks on Svetlava's death
```gml
with (oPlayer) {
    if (lava_stack_owner == other.id) {
        lava_stacks = 0
        lava_stack_owner = noone
        lava_pop_timer = 0
        lava_pop_count = 0
    }
}
```

### 2B. Heated Hoofs (Shared USpecial/FSpecial Resource)

**Design spec**: 3 uses shared between USpecial and FSpecial. Resets on landing. No freefall.

- `hoof_charges` decremented in `attack_update.gml` when entering USpecial/FSpecial window 2
- If `hoof_charges <= 0`, the move enters a "fizzle" window (reduced distance, no hitbox)
- Recharge happens in `update.gml` (already shown above)
- Visual indicator: `uspecial_cooldown_icon.png` sprite already exists in the build

### 2C. Bury (DSmash)

**Design spec**: DSmash buries like DK side-B from SSB4. Sets up jabs, tilts, smashes.

- Applied in `hit_player.gml` when DSmash hitbox connects
- Tracked via `svetlava_maybe_bury` / `svetlava_bury_timer` on opponents
- Bury logic runs in `update.gml` (already shown above)
- Duration ~90 frames base, reduced by mashing (standard Smash-style bury)

---

## 3. Normals - Jab & Dash Attack

### Jab (3-hit combo)

**Design spec**: Punch (2%), Punch (3%), Mule kick (7%). 45 degree angle.

**Current build**: Single-hit jab - 3 windows, 1 hitbox, 8 damage, 60 degree angle. **Needs full rework to 3-hit.**

**Proposed implementation** (following Zetterburn jab pattern with 3 cancel windows):

| Property | Jab 1 | Jab 2 | Jab 3 |
|----------|-------|-------|-------|
| Windows | 3 (2f startup, 2f active, 10f endlag) | 3 (3f startup, 2f active, 10f endlag) | 3 (4f startup, 3f active, 12f endlag) |
| Damage | 2 | 3 | 7 |
| Angle | 361 (Sakurai) | 361 (Sakurai) | 45 |
| BKB | 4 | 4 | 8 |
| KBS | 0.0 | 0.0 | 0.6 |
| Hitstop | 4 | 5 | 10 |
| Angle Flipper | 6 | 6 | 6 |
| Force Flinch | 1 | 1 | - |

**Implementation note**: RoA workshop doesn't natively support gatling jab chains. The standard pattern is:
- Jab 1 = AT_JAB with cancel into AT_EXTRA_1 on hit (via `attack_update.gml`)
- Jab 2 = AT_EXTRA_1 with cancel into AT_EXTRA_2
- Jab 3 = AT_EXTRA_2

Alternatively, use a single-attack multi-window approach where jab has 9 windows (3 per hit) and window type 9 (looping/waiting) between hits to wait for button press. This is simpler and what most workshop chars do.

**Recommended**: Multi-window single-attack approach:
- Windows 1-3: Jab 1 (startup, active, wait-for-input)
- Windows 4-6: Jab 2 (startup, active, wait-for-input)
- Windows 7-9: Jab 3 (startup, active, endlag)

### Dash Attack

**Design spec**: Not explicitly documented in PDF. Current build has a reasonable dattack already.

**Current build**: 3 windows, 6 damage, 361 angle, HSPEED 8 during active. **Keep as-is.** The existing implementation is functional and not contradicted by the design doc.

---

## 4. Normals - Tilts

### Forward Tilt

**Design spec**: Judo chop, Maypul ftilt speed.

Maypul ftilt reference: startup 8, very fast. Current build has 4f startup which is even faster.

**Current build**: 4 windows, 9 damage, 361 angle, HSPEED 7 in active window. Uses orca SFX.

**Proposed changes**:
- Increase startup from 4f to **6f** (still fast but more in line with Maypul ftilt speed; Maypul's is 8f but she's the fastest character)
- Damage 9 is fine for a judo chop
- 361 (Sakurai angle) is good
- Keep orca SFX (fits a "chop" aesthetic)
- Reduce HSPEED from 7 to **5** (judo chop shouldn't lunge as far as fspecial)

### Up Tilt

**Design spec**: Stomp creating lava plume in front, 60 degree angle.

**Current build**: 3 windows, 2 hitboxes (top 5dmg/90deg, bottom 3dmg/100deg). 4f startup.

**Proposed changes**:
- Change top hitbox angle from 90 to **60** (matches design doc)
- Change bottom hitbox angle from 100 to **75** (complementary)
- Increase top hitbox damage from 5 to **7** (lava plume should be the strong hit)
- Keep 4f startup (stomps are fast)
- Add lava plume VFX (new sprite needed: `utilt_plume`)

### Down Tilt

**Design spec**: Tongue attack, like Etalus ftilt.

Etalus ftilt reference: mid-range poke with good range.

**Current build**: 3 windows, 7 damage, 70 angle, 122x20px hitbox. 4f startup.

**Proposed changes**:
- This is already well-implemented as a long, low poke (122px wide = tongue range)
- Change angle from 70 to **60** (slightly more horizontal to set up tech chases)
- Keep 4f startup, 7 damage
- Consider adding slight hsp to the character during active frames (tongue lash momentum)

---

## 5. Normals - Smash Attacks

### Forward Smash

**Design spec**: Lava fist punch, explosion visual scales with charge but KB does NOT. Like PM Knuckles.

**Current build**: 4 windows, 10 damage, 45 angle, BKB 9, KBS 1.1, burn effect. HSPEED 7 lunge.

**Proposed changes**:
- Current values are solid for a kill move
- **CRITICAL — Charge does NOT increase knockback** (per design doc: "It won't increase knockback. Just a good visual and the longer it's charged the bigger the explosion"). Implementation:
  - In `attack_update.gml`: Override the hitbox damage to a FIXED value regardless of charge level. RoA's charge system normally increases damage (which increases KB). To prevent this, set `hitbox.damage = 12` directly during hitbox creation, ignoring the charge multiplier.
  - Alternatively, use `HG_DAMAGE` with a fixed value and handle charge-scaling VFX separately via `strong_charge` variable to scale explosion sprite size.
- Fixed damage: **12** (kill move; comparable to Zetter fstrong's 10+combustion)
- BKB 9, KBS 1.0 should kill ~80-90% center stage (consistent regardless of charge)
- **Charge-scaled VFX only**: In `attack_update.gml`, scale explosion sprite size based on `strong_charge` (visual reward for charging without power increase)
- Keep HG_EFFECT 1 (burn visual)
- Window 1 (charge): ensure `AG_STRONG_CHARGE_WINDOW = 1` (already set)

### Up Smash

**Design spec**: Lava erupts, neck extends. Frame 7 startup, active through 15. Kills 70% on aerial. Half-Zetter height. Like ROB usmash.

**Current build**: 4 windows, 7 damage, 90 angle, 60x180px ellipse, BKB 8, KBS 1.2.

**Proposed changes** — **Multi-hit rework** (Mii Gunner uair column + ROB usmash explosion):

Per design doc: "The lava will act somewhat like Mii Gunner's up air" (multi-hit flame column) followed by "once she extends her neck, boom! Fire explosion" (final hit).

- **Window layout**:
  - Window 1: 6f startup (charge window, neck shrinks)
  - Window 2: 6f active (lava column rises — multi-hit phase, frames 7-12)
  - Window 3: 3f active (neck extends — explosion finisher, frames 13-15)
  - Window 4: 16f endlag (whifflag)
- **Multi-hit hitboxes (Window 2 — lava column, Mii Gunner uair style)**:
  - HB1-3: Repeating weak hits, HG_HITBOX_GROUP = -1, hit lockout 4
  - X=0, Y=-60, 50x90px (column shape, slightly wider than neck sides per doc)
  - Damage: **2** per hit (3 hits possible = 6% lava damage)
  - Angle: **88** (pulls upward into finisher)
  - BKB: 5, KBS: 0.0 (fixed weak pull, never launches)
  - Hitstop: 3
- **Finisher hitbox (Window 3 — neck explosion, ROB usmash style)**:
  - HB4: X=0, Y=-50, 60x80px
  - Damage: **8** (total with lava hits: ~14%)
  - Angle: **90** (straight up)
  - BKB: 8, KBS: **1.05**
  - Hitstop: 10
  - "Hitbox by her head would be slightly lower" per doc — head hitbox zone sits lower than the lava column
- **Kill calibration**: At 70% aerial with ~14% total: BKB 8 + (1.05 * 0.95 * 70 * 0.12) ≈ 8 + 8.4 = 16.4 KB — kills vertically
- **VFX**: Lava eruption sprite needed (`ustrong_lava_strip`), explosion VFX on finisher

### Down Smash

**Design spec**: DK side-B headbutt, buries opponents. Same frame count as DK SSB4 side-B.

DK side-B SSB4 reference: ~20f startup, bury hitbox, moderate damage.

**Current build**: 4 windows, 11 damage, 290 angle, 160x30px wide sweep, BKB 8, KBS 1.3.

**Proposed changes** - **Major rework needed for bury**:
- **Remove current knockback-based design** — this needs to bury, not launch
- Window layout:
  - Window 1: 8f startup (charge window, head rears back)
  - Window 2: 4f active (headbutt, bury hitbox)
  - Window 3: 4f transition
  - Window 4: 18f endlag
- **Hitbox**:
  - Type 1, X=20, Y=-15, 80x40px (headbutt zone, not 160px wide)
  - Damage: **8**
  - BKB: **5**, KBS: **0.3** (low KB — bury handles the punishment, not raw launch)
  - Angle: **270** (downward, needed for grounded hit)
  - HG_GROUNDEDNESS: **1** (forces grounded state, like DK dspecial reference)
- **Bury trigger** in `hit_player.gml`:
  ```gml
  if (my_hitboxID.attack == AT_DSTRONG && !hit_player_obj.super_armor) {
      hit_player_obj.svetlava_maybe_bury = 20 + hit_player_obj.hitpause
  }
  ```
- The actual bury logic runs in `update.gml` (Section 2C above)

---

## 6. Aerials

### Neutral Air

**Design spec**: Quick, frame 2, active 2-5 (auto-cancel) or 2-8. Small forward distance. Combo tool.

**Current build**: 3 windows, 2 hitboxes, frame 2 startup already, 32f active window, FBK 2, hitstun_mult 0.

**Assessment**: The current nair is already close to spec. The 32f active window is too long though — design says 2-8.

**Proposed changes**:
- Window 2 (active): Reduce from 32f to **7f** (frames 2-8 as per spec)
- Window 3 (endlag): Keep 7f
- Hitbox 1 (front): lifetime **6** (covers frames 2-7), damage **4**, angle 361, BKB 5, KBS 0.4
- Hitbox 2 (body): lifetime **4** (auto-cancel: only active frames 2-5), damage **3**, angle 361, BKB 4, KBS 0.3
- Add slight HSPEED **2** in window 2 (small forward distance per spec)
- Landing lag: **4f** (quick combo tool)
- Auto-cancel: last 5 frames of the aerial auto-cancel into default landing (RoA standard)

### Forward Air

**Design spec**: Yoshi fair SSBM. 45+ frame total, active 15-22. Huge disjointed hitbox. Kills ~30%.

**Current build**: 4 windows, 2 hitboxes (spike tip at -80, launcher at 30). 6f startup.

**Assessment**: Current build is completely wrong for this move. 6f startup ≠ 45+ total, and it has a spike which isn't mentioned in spec.

**Proposed changes** - **Full rework**:
- Window 1: **12f** startup (slow windup, Yoshi-style leg raise)
- Window 2: **3f** (leg at apex, no hitbox yet)
- Window 3: **8f** active (frames 15-22, the stomp comes down)
- Window 4: **22f** endlag (very slow recovery, risk-reward)
- Total: 45f (matches spec)
- **Hitbox**:
  - Single large hitbox (not split): X=15, Y=10, **90x70px** (huge, as specified)
  - Damage: **14**
  - Angle: **270** (meteor/spike, Yoshi fair's defining property)
  - BKB: **8**, KBS: **0.9**
  - Kill calibration: At 30% → BKB 8 + (0.9 * 0.95 * 30 * 0.12) ≈ 8 + 3.1 = 11.1 KB. That's a solid kill off-stage. Adjust KBS up to **1.0** if needed after testing.
  - HG_HITBOX_TYPE: 1 (NOT disjointed in engine terms, but hurtbox sprite should not cover the leg)
- Landing lag: **9f** (heavy, punishable)
- `AG_HAS_LANDING_LAG = 6` (or higher for whiff)

### Back Air

**Design spec**: Slow kick. Kills ~40% off stage. 0 endlag on hit, Corrin motion on hit (auto-spacing forward).

**Current build**: 3 windows, 3 hitboxes (sweet/sour), 14f startup, HSPEED 6.5 in active, fire_hfx on sweet.

**Assessment**: Current build is quite close. 14f startup = slow. HSPEED 6.5 = forward momentum. 3 hitboxes with tipper structure.

**Proposed changes**:
- Keep 14f startup (slow, high risk)
- **On-hit endlag**: "0 endlag on hit" means window 3 should be skippable on hit.
  - In `attack_update.gml`: If bair connects (`has_hit_player`), skip to end of attack / set window timer to end
  - On whiff: full 14f endlag (current window 3)
- **Auto-spacing ON HIT ONLY**: Per design doc, Corrin-style forward motion happens ONLY when the move connects. Remove HSPEED from window 2 entirely. Instead, in `attack_update.gml`, apply `hsp = -6.5 * spr_dir` (forward in bair direction) when `has_hit_player` is true. On whiff, no auto-spacing occurs.
- **Kill calibration at 40% off-stage**: Sweet spot needs roughly BKB 9 + KBS 0.8. Current values (BKB 9, KBS 0.8) already match!
- Keep fire_hfx on sweetspot
- Landing lag: **9f** whiff, **4f** hit (via `attack_update.gml` adjustment)

### Up Air

**Design spec**: Horn attack, disjointed at neck. Frame 3, active 3-11. Arc front-to-back. Auto-cancel frame 6. Like Kragg usmash but in air.

**Current build**: 3 windows, 1 hitbox, 85x74px, 5 damage, 90 angle, frame 3.

**Proposed changes**:
- **Multi-phase hitbox** to represent front-to-back arc:
  - HB1 "Front horn": X=25, Y=-55, 50x50px, active frames 3-6 (front of arc)
  - HB2 "Top horn": X=0, Y=-65, 60x40px, active frames 5-9 (middle of arc)
  - HB3 "Back horn": X=-25, Y=-55, 50x50px, active frames 7-11 (back of arc)
  - All hitboxes: damage 6, angle 80, BKB 6, KBS 0.3 (juggle tool, not a killer)
- Window 1: 2f startup
- Window 2: 9f active (frames 3-11)
- Window 3: 6f endlag
- **Auto-cancel**: The last 5 frames rule handles this naturally — landing in the final frames = 4f default landing. For frame 6 auto-cancel specifically, check in `attack_update.gml`
- **Disjoint**: Handled via hurtbox sprite — `uair_hurt` sprite should NOT cover the neck extension zone
- Landing lag: **4f** hit, **6f** whiff

### Down Air

**Design spec**: Wario dair PM. Frame 6, active 6-10. Moves upward like PM ZSS dair. Half Zetter size. Spike.

**Current build**: 3 windows, 3 hitboxes, 14f startup, VSPEED -6 dive, spike at angle 265, fire_hfx.

**Assessment**: Current build has 14f startup (spec says 6) and dives DOWN (spec says moves UP). Needs significant rework.

**Proposed changes** - **Major rework**:
- Window 1: **5f** startup (VSPEED type 2, VSPEED **3** = moving upward, custom gravity 0.2)
- Window 2: **5f** active (frames 6-10, VSPEED continues upward drift)
- Window 3: **10f** endlag (gravity takes over, she falls)
- **Hitbox**:
  - Single hitbox (half Zetter size ≈ 30x30px): X=0, Y=10, **35x35px**
  - Damage: **10**
  - Angle: **270** (spike)
  - BKB: **7**, KBS: **0.7**
  - Hitstop: 8
- Keep fire_hfx on the spike
- Remove the three-hitbox structure — design calls for a simple single spike hitbox
- Landing lag: **6f**

---

## 7. Specials

### Neutral Special: Lava Spit

**Design spec**: Projectile "loogie". Slides on ground like Zetter fireball. Falls at angle off-stage. Applies lava stacks (max 3). Stack pops 6-10f after being hit with set KB.

**Current build**: 5 windows (3 defined), 1 projectile hitbox, 7 damage, lifetime 70, hspeed 7, vspeed 1, gravity 1. Cooldown 90f.

**Proposed changes**:
- **Projectile hitbox (HB1 - the spit itself)**:
  - Damage: **3** (low, the real damage comes from stack pops)
  - Angle: 0 (horizontal push)
  - BKB: 4, KBS: 0.2 (weak, just to apply the stack)
  - Ground behavior: slides along ground (use `hitbox_update.gml` to set vsp=0 when grounded, maintain hsp)
  - Hitstun multiplier: **0.5** (light hit)
  - Lifetime: **60** frames (long ground slide)
  - Hspeed: 5 (moderate)
  - Gravity: 0 grounded, 0.5 aerial (falls at angle when off stage)

- **Pop hitbox (HB2 - the stack explosion, created by update.gml)**:
  - Damage: **5** (set, never scales)
  - BKB: **6** (set knockback)
  - KBS: **0.0** (zero scaling = always same KB regardless of percent)
  - Angle: **80** (slightly forward-up, combo-able at low%, escape-able at high%)
  - Hitstop: 6

- **Window layout**:
  - Window 1: 8f startup (spit windup)
  - Window 2: 4f active (projectile spawns)
  - Window 3: 12f endlag

- **Cooldown**: 90f (already implemented in hitbox_update.gml). This prevents spamming.

- **Stack application**: Handled in `hit_player.gml` (Section 2A above)

### Side Special: Heated Hoofs (Horizontal)

**Design spec**: Forward fire boost, like PM ROB. No freefall. Shares 3 uses with USpecial.

**Current build**: 3 windows, HSPEED 30 dash, 6 damage, HG_EFFECT 6.

**Assessment**: HSPEED 30 is way too fast (that's faster than any base cast move). The "heated hoofs" concept is a controlled boost, not a teleport.

**Proposed changes**:
- Window 1: **6f** startup (fire charges at hoofs)
- Window 2: **10f** active (horizontal boost)
  - HSPEED type 1, HSPEED **12** (fast but not insane; ROB reference uses similar)
  - VSPEED type 2, VSPEED **0** (maintains altitude in air)
  - Custom gravity **0** (no falling during boost)
- Window 3: **10f** endlag (deceleration, no freefall)
- **Hitbox**:
  - X=15, Y=-30, 50x50px
  - Damage: **5**
  - Angle: **45**
  - BKB: 6, KBS: 0.4
  - Hitstop: 5
- **Charge deduction**: In `attack_update.gml`:
  ```gml
  if (attack == AT_FSPECIAL && window == 2 && window_timer == 1) {
      hoof_charges--
  }
  ```
- **No-charge version**: If `hoof_charges <= 0`, skip to a fizzle window (shorter distance, no hitbox). Handled in `attack_update.gml`.
- SFX: Fire boost sound (keep `sfx_may_arc_cointoss` or replace with custom)

### Up Special: Heated Hoofs (Vertical)

**Design spec**: Upward fire boost, like PM ROB. No freefall. Shares 3 uses with SideSpecial.

**Current build**: 6 windows, 5 hitboxes (4 multi-hit + 1 launcher), custom gravity. Complex multi-phase.

**Assessment**: Current build is a multi-hit rising attack with launcher — quite different from a simple boost. The design doc says "ROB fire boost" which is simpler.

**Proposed changes** - **Significant simplification**:
- Window 1: **8f** startup (crouch + fire charge)
- Window 2: **14f** active (vertical boost, the main travel)
  - VSPEED type 2, VSPEED **-12** (strong upward)
  - HSPEED type 1, HSPEED **0** (vertical only, but allow air drift via air_accel)
  - Custom gravity **0**
- Window 3: **8f** endlag (momentum carries, gravity resumes, NO freefall)
  - AG_WINDOW_TYPE: 1 (normal, not pratfall)
  - Custom gravity **0.3** (gradual return to falling)
- **Hitbox** (one clean hit, not multi-hit):
  - X=0, Y=-40, 55x70px (around her body during ascent)
  - Damage: **7**
  - Angle: **80** (mostly upward)
  - BKB: 7, KBS: 0.5
  - Hitstop: 6
- **Charge deduction**: Same pattern as fspecial in `attack_update.gml`
- **No-charge version**: Fizzle — reduced VSPEED (-5), no hitbox, shorter window
- **Directional influence**: Allow slight horizontal angle input during startup (check joy_pad_idle in window 1 to angle the boost ±15 degrees). Implement via `attack_update.gml` adjusting hsp during window 2.
- Remove the stray `set_window_value(AT_DSPECIAL, 3, ...)` line from this file

### Down Special: Lava Breathe

**Design spec**: IC ice breath but turnable. Single character (compensates with turn ability).

**Current build**: 2 windows, 1 hitbox, frame 1 startup, techable, zetter shine SFX. **This is a counter/shine, NOT a breath attack.**

**Assessment**: Current dspecial is completely wrong for the design. Needs full replacement.

**Proposed changes** - **Complete rewrite**:

Reference: Ice Climbers ice breath (Smash) = continuous hitbox in front, pushes opponents, low damage per tick, lasts ~2-3 seconds.

- Window 1: **6f** startup (mouth opens)
- Window 2: **60f** active (breathing lava, looping animation)
  - AG_WINDOW_TYPE: 9 (looping, can be cancelled by releasing B)
  - AG_WINDOW_ANIM_FRAMES: 4 (breathing loop)
- Window 3: **12f** endlag (mouth closes)
- **Hitbox** (wind/push type):
  - Type 1, continuous multi-hit
  - X=40, Y=-30, 80x50px (cone in front)
  - Damage: **1** per hit
  - Angle: **30** (pushes forward-up)
  - BKB: **3**, KBS: **0.0** (constant push, never launches hard)
  - Hitstop: 1
  - HG_HITBOX_GROUP: **-1** (can re-hit rapidly)
  - Hit lockout: **8** (hits every 8 frames = ~7-8 hits over full duration)
- **Turnable**: In `attack_update.gml`:
  ```gml
  if (attack == AT_DSPECIAL && window == 2) {
      if (joy_pad_idle == false) {
          if (right_down) spr_dir = 1
          if (left_down) spr_dir = -1
      }
  }
  ```
- **Cancel**: Release B to end early (window type 9 handles this with `special_pressed` check)
- SFX: Continuous fire breath loop sound

---

## 8. Script Architecture Summary

### Files that need changes

| File | Status | Work Needed |
|------|--------|-------------|
| `init.gml` | Exists | Add `hoof_charges`, `lava_pop_fx`, `fire_hfx` vars. Remove Sandbert leftovers. Adjust `char_height`, `knockback_adj` |
| `other_init.gml` | Empty | Add `lava_stacks`, `lava_stack_owner`, `lava_pop_timer`, `svetlava_bury_timer`, `svetlava_maybe_bury` |
| `update.gml` | Stub | Add lava pop tick system, heated hoofs recharge, bury system |
| `hit_player.gml` | Empty | Add lava stack apply (NSpecial), ignite (any hit), bury trigger (DSmash) |
| `death.gml` | Empty | Add lava stack clear on death |
| `attack_update.gml` | Minimal | Add: hoof charge deduction, bair on-hit endlag skip, fspecial/uspecial charge checks, dspecial turn, jab chain logic |
| `hitbox_update.gml` | Partial | Update NSpecial projectile ground/air behavior |
| `attacks/jab.gml` | Exists | Rework to 3-hit chain (multi-window) |
| `attacks/ftilt.gml` | Exists | Minor tweaks (startup, hspeed) |
| `attacks/utilt.gml` | Exists | Angle adjustments, damage increase |
| `attacks/dtilt.gml` | Exists | Minor angle tweak |
| `attacks/fstrong.gml` | Exists | Damage increase, charge-scaled VFX |
| `attacks/ustrong.gml` | Exists | Rework windows for frame 7 startup, reduce hitbox size, increase damage |
| `attacks/dstrong.gml` | Exists | **Full rework** for bury mechanic |
| `attacks/nair.gml` | Exists | Reduce active window, adjust hitbox durations |
| `attacks/fair.gml` | Exists | **Full rework** for Yoshi-fair stomp |
| `attacks/bair.gml` | Exists | Minor adjustments, add on-hit cancel |
| `attacks/uair.gml` | Exists | Multi-hitbox arc, adjust values |
| `attacks/dair.gml` | Exists | **Full rework** — upward movement, single spike |
| `attacks/nspecial.gml` | Exists | Rework hitbox values, add pop hitbox (HB2) |
| `attacks/fspecial.gml` | Exists | Rework to heated hoofs horizontal boost |
| `attacks/uspecial.gml` | Exists | **Full rework** to simple boost |
| `attacks/dspecial.gml` | Exists | **Full rework** to lava breath |

### New sprites needed

- `lava_pop_fx` - stack explosion effect
- `lava_stack_fx` - stack applied indicator
- `utilt_plume` - lava plume for utilt
- `ustrong_lava` - lava eruption for usmash
- `dspecial` - lava breath animation (replaces current shine animation)
- `dspecial_hurt` - lava breath hurtbox
- Stack indicator overlay (shows 1-3 glowing marks on affected opponent)

### New sounds needed

- Lava spit fire sound
- Lava stack pop explosion
- Heated hoofs boost
- Lava breath continuous loop
- Bury impact

---

## 9. Implementation Order

Recommended order, building foundations first:

1. **init.gml + other_init.gml** — Add all new variables
2. **update.gml** — Lava pop system, hoofs recharge, bury logic
3. **hit_player.gml** — Stack apply, ignite, bury trigger
4. **death.gml** — Stack clear
5. **attack_update.gml** — Charge system, bair cancel, dspecial turn, jab chain
6. **nspecial.gml** — Lava spit projectile + pop hitbox definition
7. **dstrong.gml** — Bury smash
8. **uspecial.gml + fspecial.gml** — Heated hoofs (both versions)
9. **dspecial.gml** — Lava breathe
10. **jab.gml** — 3-hit chain
11. **fair.gml** — Yoshi fair rework
12. **dair.gml** — Upward spike rework
13. **Remaining attacks** — Tune existing ftilt, utilt, dtilt, fstrong, ustrong, nair, bair, uair
14. **hitbox_update.gml** — NSpecial ground/air behavior
15. **VFX + SFX** — All new visual/sound effects
16. **Testing & balancing**

---

## Appendix: Knockback Kill Reference

For calibrating kill percents, using the formula `KB = BKB + damage * KBS * 0.12 * knockback_adj`:

- Kill from center stage (horizontal) ≈ KB 14-16 needed
- Kill from edge (horizontal) ≈ KB 11-13 needed
- Kill vertically from ground ≈ KB 15-17 needed
- Kill vertically from platform ≈ KB 12-14 needed

At 70% (usmash target): `BKB + 70 * KBS * 0.12 * 0.95`
- With BKB 8, KBS 1.05: `8 + 70 * 1.05 * 0.12 * 0.95 = 8 + 8.4 = 16.4` — kills vertically

At 30% (fair target, off-stage): `BKB + 30 * KBS * 0.12 * 0.95`
- With BKB 8, KBS 1.0: `8 + 30 * 1.0 * 0.12 * 0.95 = 8 + 3.4 = 11.4` — kills from edge

At 40% (bair target, off-stage): `BKB + 40 * KBS * 0.12 * 0.95`
- With BKB 9, KBS 0.8: `9 + 40 * 0.8 * 0.12 * 0.95 = 9 + 3.6 = 12.6` — kills from edge
