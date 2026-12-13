/// obj_Projectile - Draw
// Halo brillante + bola con el color del personaje
gpu_set_blendmode(bm_add);
draw_set_alpha(0.55);
draw_circle_colour(x, y, 18, colour, c_black, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
fx_draw_tinted(spr, current_time / 60, x, y, 1.4 * dir, 1.4, hue, 0, 1);
