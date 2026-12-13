/// obj_Results - Draw GUI
var _tt = current_time / 1000;
draw_set_alpha(0.6);
draw_rectangle_colour(0, 0, GAME_W, 600, make_colour_rgb(10, 5, 25), make_colour_rgb(10, 5, 25), make_colour_rgb(30, 10, 50), make_colour_rgb(30, 10, 50), false);
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Cartel animado "WINNER!"
var _pop = min(1, t / 20);
draw_sprite_ext(spr_GameOver, (t / 6) mod sprite_get_number(spr_GameOver), GAME_W / 2, 120, 1.8 * _pop, 1.8 * _pop, sin(_tt * 2) * 3, c_white, 1);

if (valid) {
    var _s   = global.slots[winner];
    var _ch  = global.characters[_s.char_id];
    var _set = variable_struct_get(global.sprite_sets, _ch.sprites);
    var _pc  = global.player_colors[winner];

    // Rayos de luz detras del campeon
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.25);
    for (var r = 0; r < 12; r++) {
        var _a = r * 30 + _tt * 20;
        draw_triangle_colour(GAME_W / 2, 360,
            GAME_W / 2 + lengthdir_x(500, _a - 6), 360 + lengthdir_y(500, _a - 6),
            GAME_W / 2 + lengthdir_x(500, _a + 6), 360 + lengthdir_y(500, _a + 6),
            _ch.color, c_black, c_black, false);
    }
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);

    // Campeon saltando con corona
    var _b = abs(sin(_tt * 3)) * 30;
    var _sq = 1 + (1 - abs(sin(_tt * 3))) * 0.15;
    fx_draw_tinted(_set.idle, _tt * 8, GAME_W / 2, 380 - _b, 3.2 * _set.facing * _sq, 3.2 / _sq, _ch.hue, 0, 1);
    var _cy = 380 - _b - 120;
    draw_set_colour(make_colour_rgb(255, 210, 40));
    draw_rectangle(GAME_W / 2 - 34, _cy, GAME_W / 2 + 34, _cy + 16, false);
    draw_triangle(GAME_W / 2 - 34, _cy, GAME_W / 2 - 34, _cy - 26, GAME_W / 2 - 12, _cy, false);
    draw_triangle(GAME_W / 2 - 14, _cy, GAME_W / 2, _cy - 34, GAME_W / 2 + 14, _cy, false);
    draw_triangle(GAME_W / 2 + 12, _cy, GAME_W / 2 + 34, _cy - 26, GAME_W / 2 + 34, _cy, false);
    draw_set_colour(c_red);
    draw_circle(GAME_W / 2, _cy + 8, 4, false);
    draw_set_colour(c_white);

    var _who = (_s.is_cpu ? "CPU" : "P" + string(winner + 1)) + "  " + _ch.name;
    draw_text_outlined(GAME_W / 2, 490, _who + " ES EL REY DEL PLANETA!", 3, _pc, c_black, min(1, t / 30));

    // Marcador final
    var _count = 0;
    for (var i = 0; i < MAX_PLAYERS; i++) if (!is_undefined(global.slots[i])) _count += 1;
    var _x = GAME_W / 2 - (_count - 1) * 140;
    for (var j = 0; j < MAX_PLAYERS; j++) {
        var _o = global.slots[j];
        if (is_undefined(_o)) continue;
        var _oc = global.characters[_o.char_id];
        var _label = (_o.is_cpu ? "CPU" : "P" + string(j + 1)) + " " + _oc.name + ": " + string(_o.wins);
        draw_text_outlined(_x, 550, _label, 1.5, global.player_colors[j], c_black, 1);
        _x += 280;
    }
} else {
    draw_text_outlined(GAME_W / 2, 380, "FIN DE LA PARTIDA", 4, c_white, c_black, 1);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
