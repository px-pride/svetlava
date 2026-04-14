// death — clear all lava stacks owned by this Svetlava.

with (oPlayer) {
    if (lava_stack_owner == other.id) {
        lava_stacks      = 0;
        lava_stack_owner  = noone;
        lava_pop_timer    = 0;
        lava_pop_count    = 0;
    }
}
