/// obj_PowerUp - Draw
var _y = y + (landed ? dsin(bob) * 4 - 6 : 0);
var _alpha = (life < 180 && (life div 6) mod 2 == 0) ? 0.3 : 1;   // parpadea antes de desaparecer
gpu_set_blendmode(bm_add);
draw_set_alpha(0.5 * _alpha);
draw_circle_colour(x, _y, 26 + dsin(bob * 2) * 4, make_colour_rgb(40, 160, 200), c_black, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
draw_sprite_ext(sprite_index, current_time / 120, x, _y, 1.3, 1.3, dsin(bob) * 8, c_white, _alpha);
