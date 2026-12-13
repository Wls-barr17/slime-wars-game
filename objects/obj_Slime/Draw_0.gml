/// obj_Slime - Draw

// Sombra en el suelo que tenemos debajo
var _gy = -1;
for (var _d = 0; _d < 260; _d += 6) {
    if (place_meeting(x, y + _d, obj_PlatformPlaceholder) || place_meeting(x, y + _d, obj_OneWay)) {
        _gy = bbox_bottom + _d;
        break;
    }
}
if (_gy >= 0) {
    var _k = 1 - (_gy - bbox_bottom) / 260;
    var _w = 26 * scale * _k;
    draw_set_alpha(0.35 * _k);
    draw_set_colour(c_black);
    draw_ellipse(x - _w, _gy - 5 * _k, x + _w, _gy + 3 * _k, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

// Brillo del color del jugador detras del slime
gpu_set_blendmode(bm_add);
draw_set_alpha(0.25);
draw_circle_colour(x, y, 40 * scale, merge_colour(pcolor, c_black, 0.4), c_black, false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);

// Parpadeo de invulnerabilidad
var _alpha = 1;
if (iframes > 0 && (iframes div 4) mod 2 == 0) _alpha = 0.45;

// Squash & stretch: se aplasta hacia el suelo
var _xs = scale * squash_x * facing * set.facing;
var _ys = scale * squash_y;
var _yoff = (1 - squash_y) * 29 * scale;
fx_draw_tinted(sprite_index, image_index, x, y + _yoff, _xs, _ys, hue, flash, _alpha);

// Escarcha encima si esta ralentizado
if (slow_timer > 0) {
    draw_sprite_ext(sprite_index, image_index, x, y + _yoff, _xs, _ys, 0, make_colour_rgb(150, 220, 255), 0.4);
}

// Etiqueta del jugador con flecha
var _tag = is_cpu ? "CPU" : ("P" + string(slot + 1));
var _ty = bbox_top - 26 + sin(current_time / 200) * 2;
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_outlined(x, _ty, _tag, 1.4, pcolor, c_black, 1);
draw_set_colour(pcolor);
draw_triangle(x - 6, _ty + 12, x + 6, _ty + 12, x, _ty + 19, false);
draw_set_colour(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
