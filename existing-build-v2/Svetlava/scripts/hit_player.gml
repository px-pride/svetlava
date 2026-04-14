// hit_player — runs when Svetlava's hitbox connects with an opponent.

// --- APPLY LAVA STACKS (NSpecial projectile) ---
if (my_hitboxID.attack == AT_NSPECIAL && my_hitboxID.hbox_num == 1) {
    if (hit_player_obj.lava_stacks < 3) {
        hit_player_obj.lava_stacks++;
        hit_player_obj.lava_stack_owner = id;
        spawn_hit_fx(hit_player_obj.x, hit_player_obj.y, lava_stack_fx);
    }
}

// --- IGNITE STACKS (any non-NSpecial hit) ---
if (my_hitboxID.attack != AT_NSPECIAL) {
    if (hit_player_obj.lava_stacks > 0
     && hit_player_obj.lava_stack_owner == id
     && hit_player_obj.lava_pop_timer == 0) {
        hit_player_obj.lava_pop_timer = 8;  // 8 frames until pop
        hit_player_obj.lava_pop_count = 1;  // pop 1 stack per ignition
    }
}

// --- BURY TRIGGER (DSmash) ---
if (my_hitboxID.attack == AT_DSTRONG) {
    if (!hit_player_obj.super_armor) {
        hit_player_obj.svetlava_maybe_bury = 20 + hit_player_obj.hitpause;
    }
}
