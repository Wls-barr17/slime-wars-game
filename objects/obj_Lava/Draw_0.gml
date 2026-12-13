/// obj_Lava - Draw
// Animated lava with waves and glow
var _x1 = bbox_left;
var _y1 = bbox_top;
var _x2 = bbox_right;
var _y2 = bbox_bottom;
var _t = current_time / 1000;

draw_rectangle_colour(_x1, _y1 + 6, _x2, _y2, make_colour_rgb(255, 120, 20), make_colour_rgb(255, 120, 20), make_colour_rgb(150, 20, 0), make_colour_rgb(150, 20, 0), false);
draw_set_colour(make_colour_rgb(255, 200, 60));
for (var _x = _x1; _x < _x2; _x += 8) {
    var _wy = _y1 + 4 + sin(_t * 3 + _x * 0.05) * 4;
    draw_rectangle(_x, _wy, _x + 8, _y1 + 12, false);
}
gpu_set_blendmode(bm_add);
draw_set_alpha(0.35 + sin(_t * 4) * 0.1);
draw_rectangle_colour(_x1, _y1 - 50, _x2, _y1 + 10, c_black, c_black, make_colour_rgb(255, 90, 0), make_colour_rgb(255, 90, 0), false);
draw_set_alpha(1);
gpu_set_blendmode(bm_normal);
draw_set_colour(c_white);

// Bubbles
if (random(1) < 0.08) fx_burst(random_range(_x1, _x2), _y1 + 6, global.pt_amb_ember, c_white, 2);
