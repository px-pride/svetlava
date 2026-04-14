// other_init — declare mechanic variables on ALL players (runs once per opponent).

// === Lava Stacks ===
lava_stacks      = 0;       // 0-3 active stacks on this player
lava_stack_owner = noone;   // which Svetlava applied the stacks
lava_pop_timer   = 0;       // countdown to pop after ignition
lava_pop_count   = 0;       // how many stacks queued to pop

// === Bury (DSmash) ===
svetlava_bury_timer = 0;    // frames remaining buried
svetlava_maybe_bury = 0;    // pending bury (waits for ground contact)
