// hitbox_update is a script called every frame for each of your character's hitboxes. Always from the prespective of the hitbox.
if attack == AT_NSPECIAL {
	player_id.attack_cooldown[AT_NSPECIAL] = 90
}
if(attack == AT_NSPECIAL && hbox_num == 1 && !free) {
  sprite_index = sprite_get("nspecial_projectile");
};