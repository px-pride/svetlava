// load is a script that mainly is used for making the sprite offsets align properly in game.
// Y offset = feet_y - 2 (where feet_y = bottom of visible content from trim).
// Reference: idle feet at y=140, offset y=138.

sprite_change_offset("idle", 64, 138);       // feet 140, h164
sprite_change_offset("hurt", 32, 62);
sprite_change_offset("crouch", 64, 138);     // feet 140, h140
sprite_change_offset("walk", 64, 138);       // feet 140, h140
sprite_change_offset("walkturn", 64, 130);   // feet 132, h142
sprite_change_offset("dash", 64, 138);       // feet 140, h164
sprite_change_offset("dashstart", 64, 110);  // feet 112, h136
sprite_change_offset("dashstop", 64, 110);   // feet 112, h136
sprite_change_offset("dashturn", 64, 110);   // feet 112, h136

sprite_change_offset("jumpstart", 33, 120);  // feet 122, h136
sprite_change_offset("jump", 64, 126);       // feet 128, h140
sprite_change_offset("doublejump", 64, 130); // feet 132, h140
sprite_change_offset("walljump", 64, 146);   // feet 148, h192
sprite_change_offset("pratfall", 64, 154);   // feet 156, h192
sprite_change_offset("land", 36, 120);       // feet 122, h136
sprite_change_offset("landinglag", 64, 146); // feet 148, h192

sprite_change_offset("parry", 64, 94);       // feet 96, h120
sprite_change_offset("roll_forward", 64, 94);    // feet 96, h120
sprite_change_offset("roll_backward", 64, 94);   // feet 96, h120
sprite_change_offset("airdodge", 64, 164);           // feet 166, h192
sprite_change_offset("airdodge_back", 64, 144);      // feet 146, h192
sprite_change_offset("airdodge_down", 64, 164);      // feet 166, h192
sprite_change_offset("airdodge_downback", 64, 144);  // feet 146, h192
sprite_change_offset("airdodge_downforward", 64, 144); // feet 146, h192
sprite_change_offset("airdodge_forward", 64, 144);   // feet 146, h192
sprite_change_offset("airdodge_up", 64, 148);        // feet 150, h192
sprite_change_offset("airdodge_upback", 64, 144);    // feet 146, h192
sprite_change_offset("airdodge_upforward", 64, 144); // feet 146, h192
sprite_change_offset("waveland", 64, 126);   // feet 128, h192
sprite_change_offset("tech", 64, 110);       // feet 112, h128

sprite_change_offset("jab", 77, 104);        // feet 106, h128
sprite_change_offset("dattack", 64, 110);    // feet 112, h136
sprite_change_offset("ftilt", 62, 126);      // feet 128, h152
sprite_change_offset("dtilt", 64, 94);       // feet 96, h96
sprite_change_offset("utilt", 64, 126);      // feet 128, h152
sprite_change_offset("nair", 64, 136);       // feet 138, h160
sprite_change_offset("fair", 64, 156);       // feet 158, h160
sprite_change_offset("bair", 64, 138);       // feet 140, h160
sprite_change_offset("uair", 64, 144);       // feet 146, h160
sprite_change_offset("dair", 64, 156);       // feet 158, h160
sprite_change_offset("fstrong", 64, 104);    // feet 106, h128
sprite_change_offset("ustrong", 85, 230);    // feet 232, h256
sprite_change_offset("dstrong", 64, 102);    // feet 104, h128
sprite_change_offset("nspecial", 64, 158);   // feet 160, h184
sprite_change_offset("fspecial", 64, 111);   // feet 113, h140
sprite_change_offset("uspecial", 64, 126);   // feet 128, h140
sprite_change_offset("dspecial", 64, 158);   // feet 160, h160
sprite_change_offset("taunt", 95, 198);      // feet 200, h200
sprite_change_offset("phone_open", 64, 94);  // feet 96, h96

sprite_change_offset("plat", 94, 16);

sprite_change_offset("nspecial_projectile_air", 33, 28);
sprite_change_offset("nspecial_projectile", 4, 24);
