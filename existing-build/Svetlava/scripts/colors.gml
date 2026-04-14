// colors is script that controls your color palettes.
// RoA Color GML Helper: https://cl-9a.github.io/RoAColorsGmlHelper/




// Optional Muno Color Method, if you prefer:
/*
Muno's easy color system TM.

TLDR instructions at the bottom of this comment block, but you should read the
whole thing so you know what this does.


 
This allows you to easily use RGB hex codes to define your colors. You can get
these quickly by changing the eyedropper in Aseprite (etc) to use RGB color,
then the hex will show in the color area at the corner of the screen. By doing
this, you can quickly swap between Aseprite eyedropper and GMEdit to code in
palettes you've drawn, which greatly reduces tedium.
 
(By default, GML uses Blue, Green, Red instead of Red, Green, Blue for hex
colors. This template allows you to use RGB instead of BGR. You're welcome!)
 
The system is optimized for the color setup style seen in Liz and adopted by me
for chars like Coda, where each shade is its OWN individual color (as opposed to
normal Rivals, where shades of the same color are grouped together). This allows
for better artistic control over the shades for alt costumes, notably fixing
issues with hue shifting.
 
The limitation is that only 8 separate colors can be registered in Rivals's
system. There's limited real estate, and having each shade separately uses more
of it. In light of this, the template ALSO supports ranges - just define them
using set_color_profile_slot_range(), like normal (example below). By default,
all 3 numbers of the range (H, S, V) are set to 1 by rangeSet().

Using this system shouldn't affect any other color-related code, such as code
to change colors mid-match. It's just a different front-end for the normal
color system.
 
Obviously, this is example is for Sandbert's colors. For the alt costumes, I
edited the shading color (except for the grey alt), to demonstrate the added
control that the separate-shade method gives you. I think the shaded color
only actually appears in the CSS artwork, results screen, and so on. See if you
can notice the hue-shifting and saturation-shifting added.



If you prefer the traditional RoA system for whatever reason, you're free to
replace this whole file without breaking any kind of MunoPhone functionality.



TLDR HOW TO
- Replace the hex values and labels in the rangeSet() section with your own
  character's colors, in RGB hex format.
- If needed, change the ranges in the set_color_profile_slot_range() section,
  exactly like normal colors.gml.
- For each alt, include the colorSet()s and the a++. (just copy and paste)
 

 
 
 
// DEFAULT COLOR

// Fire
set_color_profile_slot( 0, 0, 255, 233, 0 );
set_color_profile_slot_range( 0, 56, 1, 34 );

// Body
set_color_profile_slot( 0, 1, 154, 142, 51 );
set_color_profile_slot_range( 1, 22, 34, 48 );

// Sash & Belt
set_color_profile_slot( 0, 2, 110, 35, 24 );
set_color_profile_slot_range( 2, 95, 31, 58 );


// ALTERNATE COLORS
set_num_palettes( 6 );

// Blue
set_color_profile_slot( 1, 0, 169, 255, 218 ); //Fire
set_color_profile_slot( 1, 1, 75, 95, 192 ); //Body
set_color_profile_slot( 1, 2, 17, 74, 136 ); //Sash & Belt

// Red
set_color_profile_slot( 2, 0, 0, 255, 0 ); //Fire
set_color_profile_slot( 2, 1, 0, 255, 0 ); //Body
set_color_profile_slot( 2, 2, 0, 255, 0 ); //Sash & Belt

// Green
set_color_profile_slot( 3, 0, 0, 255, 0 ); //Fire
set_color_profile_slot( 3, 1, 0, 255, 0 ); //Body
set_color_profile_slot( 3, 2, 0, 255, 0 ); //Sash & Belt

// Grey
set_color_profile_slot( 4, 0, 0, 255, 0 ); //Fire
set_color_profile_slot( 4, 1, 0, 255, 0 ); //Body
set_color_profile_slot( 4, 2, 0, 255, 0 ); //Sash & Belt

// Yellow
set_color_profile_slot( 5, 0, 0, 255, 0 ); //Fire
set_color_profile_slot( 5, 1, 0, 255, 0 ); //Body
set_color_profile_slot( 5, 2, 0, 255, 0 ); //Sash & Belt
 
set_num_palettes(a); // automatically sets the number for you
 
*/
 
#define rangeSet(sha, col) // Auto-sets ranges to 1. Translates GML's asinine BGR hex colors to RGB.
 
set_color_profile_slot(0, sha, color_get_blue(col), color_get_green(col), color_get_red(col));
set_color_profile_slot_range(sha, 1, 1, 1);
 
 
 
#define colorSet(alt, sha, col) // Streamlines color setup. Translates BRG --> RGB.
 
set_color_profile_slot(alt, sha, color_get_blue(col), color_get_green(col), color_get_red(col));