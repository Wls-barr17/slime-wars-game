/// obj_OneWay - Draw
// Plataforma que se atraviesa desde abajo. Su aspecto depende del nivel.
var L = global.level_data;
if (is_undefined(L)) exit;

var _x1 = bbox_left;
var _y1 = bbox_top;
var _x2 = bbox_right;
var _w  = _x2 - _x1;
var _cx = (_x1 + _x2) / 2;

switch (L.theme) {
    case 1: // Sombrero de hongo con tallo
        draw_set_colour(make_colour_rgb(200, 190, 170));
        draw_rectangle(_cx - 10, _y1 + 10, _cx + 10, 608, false);
        draw_set_colour(make_colour_rgb(150, 140, 125));
        draw_rectangle(_cx + 4, _y1 + 10, _cx + 10, 608, false);
        draw_ellipse_colour(_x1 - 6, _y1 - 14, _x2 + 6, _y1 + 22, make_colour_rgb(190, 70, 190), make_colour_rgb(110, 30, 120), false);
        draw_set_colour(make_colour_rgb(255, 210, 255));
        for (var i = 0; i < 4; i++) draw_circle(_x1 + 20 + i * (_w - 40) / 3, _y1 + ((i mod 2) * 6), 4, false);
        break;

    case 2: // Tablones de madera del desierto
        draw_sprite_stretched(spr_DesertFloatingTileset, 0, _x1, _y1 - 2, _w, 30);
        break;

    case 3: // Losa de cristal flotante con brillo
        draw_set_alpha(0.85);
        draw_rectangle_colour(_x1, _y1, _x2, _y1 + 16, make_colour_rgb(180, 230, 255), make_colour_rgb(180, 230, 255), make_colour_rgb(80, 90, 180), make_colour_rgb(80, 90, 180), false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_line(_x1, _y1, _x2, _y1);
        draw_triangle(_x1 + 10, _y1 + 16, _x1 + 30, _y1 + 16, _x1 + 20, _y1 + 34, false);
        draw_triangle(_x2 - 30, _y1 + 16, _x2 - 10, _y1 + 16, _x2 - 20, _y1 + 30, false);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.25 + sin(current_time / 400 + x) * 0.15);
        draw_rectangle_colour(_x1, _y1 - 10, _x2, _y1, c_black, c_black, make_colour_rgb(120, 180, 255), make_colour_rgb(120, 180, 255), false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        break;

    default: // Roca volcanica con grietas brillantes (y nivel por defecto)
        draw_rectangle_colour(_x1, _y1, _x2, _y1 + 16, L.plat_body, L.plat_body, L.plat_dark, L.plat_dark, false);
        draw_set_colour(L.plat_top);
        draw_rectangle(_x1, _y1, _x2, _y1 + 3, false);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.5 + sin(current_time / 250 + x) * 0.3);
        for (var _gx = _x1 + 14; _gx < _x2 - 10; _gx += 34) draw_line_width(_gx, _y1 + 4, _gx + 8, _y1 + 14, 2);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        break;
}
draw_set_colour(c_white);
