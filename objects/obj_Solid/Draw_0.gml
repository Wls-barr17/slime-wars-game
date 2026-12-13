/// obj_Solid - Draw
// Bloque solido dibujado con los colores del nivel.
// En el nivel 1 no se dibuja: ahi se ven los tiles originales de la sala.
var L = global.level_data;
if (is_undefined(L) || L.tiles) exit;

var _x1 = bbox_left;
var _y1 = bbox_top;
var _x2 = bbox_right;
var _y2 = bbox_bottom;

// Cuerpo con degradado
draw_rectangle_colour(_x1, _y1, _x2, _y2, L.plat_body, L.plat_body, L.plat_dark, L.plat_dark, false);

// Textura: piedrecitas pseudoaleatorias estables
draw_set_colour(merge_colour(L.plat_body, c_black, 0.35));
for (var _px = _x1 + 10; _px < _x2 - 6; _px += 23) {
    for (var _py = _y1 + 22; _py < _y2 - 4; _py += 19) {
        var _h = ((_px * 7 + _py * 13) mod 11);
        if (_h < 4) draw_rectangle(_px + _h, _py, _px + _h + 3, _py + 2, false);
    }
}

// Borde superior (cesped / arena / cristal / roca ardiente)
var _top = L.plat_top;
if (L.theme == 4) _top = merge_colour(L.plat_top, c_yellow, 0.3 + sin(current_time / 300 + x) * 0.2);
draw_rectangle_colour(_x1, _y1, _x2, _y1 + 8, _top, _top, merge_colour(_top, L.plat_body, 0.5), merge_colour(_top, L.plat_body, 0.5), false);
draw_set_colour(merge_colour(_top, c_white, 0.4));
draw_line(_x1, _y1, _x2, _y1);
// Flecos colgando del borde
draw_set_colour(_top);
for (var _fx = _x1 + 4; _fx < _x2 - 4; _fx += 12) {
    var _len = 3 + ((_fx * 5) mod 7);
    draw_rectangle(_fx, _y1 + 8, _fx + 3, _y1 + 8 + _len, false);
}
draw_set_colour(c_white);
