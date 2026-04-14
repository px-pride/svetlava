// update — runs every frame. Handles lava pop system, heated hoofs recharge, bury logic.
user_event(14);

// =====================================================================
// === Lava Stack Pop System ===
// =====================================================================
// Tick down pop timers on all players who have ignited stacks from this Svetlava.
with (oPlayer) {
    if (lava_pop_timer > 0 && lava_stack_owner != noone && instance_exists(lava_stack_owner)) {
        lava_pop_timer--;
        if (lava_pop_timer <= 0 && lava_pop_count > 0) {
            // Pop one stack
            lava_stacks = max(0, lava_stacks - 1);
            lava_pop_count = 0;

            // Create set-KB pop hitbox owned by the Svetlava who applied the stacks
            with (lava_stack_owner) {
                create_hitbox(AT_NSPECIAL, 2, other.x, other.y);
                // Hitbox 2 on NSpecial = the pop hitbox (defined in nspecial.gml)
            }

            // VFX
            if (instance_exists(lava_stack_owner)) {
                spawn_hit_fx(x, y, lava_stack_owner.lava_pop_fx);
            }
        }
    }
}

// =====================================================================
// === Heated Hoofs Recharge ===
// =====================================================================
if (!free) {
    hoof_charges = hoof_max_charges; // full reset on landing
}

// =====================================================================
// === Bury System (Domenica pattern) ===
// =====================================================================
with (oPlayer) {
    // Phase 1: pending bury — wait for opponent to touch ground
    if (svetlava_maybe_bury > 0) {
        if (free) {
            svetlava_maybe_bury--;
        } else {
            svetlava_bury_timer = 90; // ~1.5 sec base bury duration
            svetlava_maybe_bury = 0;
        }
    }

    // Phase 2: active bury — hold opponent in ground, allow mash-out
    if (svetlava_bury_timer > 0) {
        svetlava_bury_timer--;

        // End bury: timer expired or got knocked airborne
        if (svetlava_bury_timer <= 0 || free) {
            svetlava_bury_timer = 0;
            visible = true;
            if (free) {
                vsp = -10; // pop out upward if knocked free
            }
        } else {
            // Held in ground
            hsp = 0;
            vsp = 0;
            set_state(PS_HITSTUN_LAND);
            visible = false;
            // Shake effect
            x += (floor(svetlava_bury_timer / 4) % 2 == 0) ? 1 : -1;
        }
    }
}
