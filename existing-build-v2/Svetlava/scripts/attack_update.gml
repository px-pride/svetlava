// attack_update — runs every frame during any attack.

// =====================================================================
// B-Reversals (specials)
// =====================================================================
if (attack == AT_NSPECIAL || attack == AT_FSPECIAL || attack == AT_DSPECIAL || attack == AT_USPECIAL) {
    trigger_b_reverse();
}

// =====================================================================
// Heated Hoofs — charge deduction (FSpecial & USpecial)
// =====================================================================
// Deduct one charge when entering the active window (window 2, frame 1).
// If out of charges, force a fizzle: cut speed, skip hitbox window.
if (attack == AT_FSPECIAL && window == 2 && window_timer == 1) {
    if (hoof_charges > 0) {
        hoof_charges--;
    } else {
        // Fizzle: reduce boost speed, no hitbox
        hsp = spr_dir * 4; // weak push instead of full boost
        window = 3;        // skip to endlag
        window_timer = 0;
    }
}

if (attack == AT_USPECIAL && window == 2 && window_timer == 1) {
    if (hoof_charges > 0) {
        hoof_charges--;
    } else {
        // Fizzle: reduced upward boost, no hitbox
        vsp = -5; // weak rise instead of full boost
        window = 3;
        window_timer = 0;
    }
}

// =====================================================================
// Down Special — turnable lava breath (hold B to sustain, release to end)
// =====================================================================
if (attack == AT_DSPECIAL && window == 2) {
    // Refresh hitbox each loop cycle so it can re-hit
    if (window_timer == 1) {
        attack_end();
    }
    // Release B to end breath and go to endlag
    if (!special_down) {
        window = 3;
        window_timer = 0;
    }
    // Turnable: change direction during breath
    if (joy_pad_idle == false) {
        if (right_down) spr_dir = 1;
        if (left_down)  spr_dir = -1;
    }
}
