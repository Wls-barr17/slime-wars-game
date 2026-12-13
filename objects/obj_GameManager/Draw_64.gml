/// obj_GameManager - Draw GUI
if (needs_init) exit;
var _t = current_time / 1000;
draw_set_font(-1);

switch (state) {
    // ===========================================================
    case "lobby":
        draw_set_alpha(0.72);
        draw_rectangle_colour(0, 0, GAME_W, GAME_H, make_colour_rgb(12, 6, 28), make_colour_rgb(12, 6, 28), make_colour_rgb(40, 16, 60), make_colour_rgb(40, 16, 60), false);
        draw_set_alpha(1);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_outlined(GAME_W / 2, 52 + sin(_t * 2) * 3, "ELIGE TU SLIME", 4, c_white, make_colour_rgb(60, 20, 90), 1);
        draw_text_outlined(GAME_W / 2, 98, "De 2 a 4 jugadores - teclado, mandos o CPU", 1.4, make_colour_rgb(200, 180, 255), c_black, 1);

        for (var i = 0; i < MAX_PLAYERS; i++) {
            var _x1 = 40 + i * 305;
            var _x2 = _x1 + 285;
            var _cx = (_x1 + _x2) / 2;
            var _y1 = 130;
            var _y2 = 600;
            var _pc = global.player_colors[i];
            var _s = global.slots[i];

            if (is_undefined(_s)) {
                draw_panel(_x1, _y1, _x2, _y2, make_colour_rgb(30, 22, 50), 0.8);
                draw_text_outlined(_cx, 180, "P" + string(i + 1), 3, merge_colour(_pc, c_gray, 0.5), c_black, 1);
                var _blink = 0.5 + 0.5 * abs(sin(_t * 3 + i));
                draw_text_outlined(_cx, 300, "PULSA PARA", 1.6, c_white, c_black, _blink);
                draw_text_outlined(_cx, 325, "UNIRTE", 1.6, c_white, c_black, _blink);
                draw_text_outlined(_cx, 400, "Teclado 1:  C", 1.2, c_ltgray, c_black, 1);
                draw_text_outlined(_cx, 425, "Teclado 2:  Num0 / .", 1.2, c_ltgray, c_black, 1);
                draw_text_outlined(_cx, 450, "Mando:  A", 1.2, c_ltgray, c_black, 1);
                draw_text_outlined(_cx, 475, "CPU:  TAB", 1.2, c_ltgray, c_black, 1);
                continue;
            }

            var _ch = global.characters[_s.char_id];
            var _set = variable_struct_get(global.sprite_sets, _ch.sprites);
            draw_panel(_x1, _y1, _x2, _y2, merge_colour(_ch.color, c_black, 0.65), 0.9);
            // Cabecera con el color del jugador
            draw_roundrect_colour_ext(_x1, _y1, _x2, _y1 + 44, 18, 18, _pc, merge_colour(_pc, c_black, 0.3), false);
            draw_text_outlined(_cx, _y1 + 22, "P" + string(i + 1) + "  -  " + input_device_name(_s.device), 1.5, c_white, c_black, 1);

            // Slime grande saltando
            var _bounce = abs(sin(_t * 3 + i)) * 18;
            var _face = (i < 2) ? 1 : -1;
            gpu_set_blendmode(bm_add);
            draw_circle_colour(_cx, 270, 90, merge_colour(_ch.color, c_black, 0.5), c_black, false);
            gpu_set_blendmode(bm_normal);
            fx_draw_tinted(_set.idle, _t * 8, _cx, 270 - _bounce, 2.4 * _face * _set.facing, 2.4, _ch.hue, 0, 1);

            // Flechas para cambiar
            if (!_s.ready && !_s.is_cpu) {
                var _ax = 8 + sin(_t * 6) * 4;
                draw_text_outlined(_x1 + 22 - _ax * 0.3, 270, "<", 3, c_white, c_black, 1);
                draw_text_outlined(_x2 - 22 + _ax * 0.3, 270, ">", 3, c_white, c_black, 1);
            }

            draw_text_outlined(_cx, 370, _ch.name, 3, _ch.color, c_black, 1);
            // Descripcion en dos lineas
            draw_set_colour(c_white);
            draw_text_ext_transformed(_cx, 410, _ch.desc, 14, 180, 1.2, 1.2, 0);

            // Estadisticas
            var _stats = [
                ["VIDA",   _ch.max_hp / 130],
                ["VELOC.", _ch.sprint / 9],
                ["FUERZA", _ch.punch_dmg / 22],
                ["SALTOS", _ch.jumps / 3]
            ];
            for (var k = 0; k < 4; k++) {
                var _sy = 458 + k * 24;
                draw_set_halign(fa_left);
                draw_text_outlined(_x1 + 18, _sy, _stats[k][0], 1.1, c_ltgray, c_black, 1);
                draw_bar(_x1 + 100, _sy - 6, 160, 12, _stats[k][1], _stats[k][1], _ch.color);
                draw_set_halign(fa_center);
            }

            if (_s.ready) {
                var _rs = 1 + abs(sin(_t * 4)) * 0.1;
                draw_text_outlined(_cx, 570, "LISTO!", 2.6 * _rs, make_colour_rgb(120, 255, 140), c_black, 1);
            } else {
                draw_text_outlined(_cx, 570, "Golpe = listo", 1.3, c_white, c_black, 0.6 + 0.4 * abs(sin(_t * 3)));
            }
        }

        var _ready = all_ready();
        var _msg = _ready ? "ENTER / ESPACIO / START para continuar" : "Necesitas al menos 2 jugadores listos";
        draw_text_outlined(GAME_W / 2, 640, _msg, 2, _ready ? make_colour_rgb(255, 230, 120) : c_ltgray, c_black, _ready ? (0.6 + 0.4 * abs(sin(_t * 4))) : 1);
        draw_text_outlined(GAME_W / 2, 685, "TAB anadir CPU  -  RETROCESO quitar CPU  -  Disparo = salir  -  ESC menu", 1.2, c_ltgray, c_black, 1);
        break;

    // ===========================================================
    case "levelselect":
        draw_set_alpha(0.55);
        draw_set_colour(c_black);
        draw_rectangle(0, 0, GAME_W, GAME_H, false);
        draw_set_alpha(1);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_outlined(GAME_W / 2, 60, "ELIGE EL NIVEL", 4, c_white, make_colour_rgb(60, 20, 90), 1);

        for (var n = 0; n < 6; n++) {
            var _col = n mod 3;
            var _row = n div 3;
            var _w = 330;
            var _h = 210;
            var _lx = 115 + _col * (_w + 35);
            var _ly = 120 + _row * (_h + 40);
            var _sel = (n == level_sel);
            var _grow = _sel ? 6 + sin(_t * 6) * 2 : 0;

            draw_panel(_lx - _grow, _ly - _grow, _lx + _w + _grow, _ly + _h + _grow, _sel ? make_colour_rgb(110, 60, 170) : make_colour_rgb(40, 28, 60), 0.95);

            // Mini-mapa del nivel
            var _mx = _lx + 15;
            var _my = _ly + 12;
            var _ms = 300 / GAME_W;
            if (n < LEVEL_COUNT) {
                var L = level_get(n);
                draw_rectangle_colour(_mx, _my, _mx + 300, _my + GAME_H * _ms, L.sky_top, L.sky_top, L.sky_bottom, L.sky_bottom, false);
                draw_set_colour(L.plat_body);
                for (var r = 0; r < array_length(L.solids); r++) {
                    var _b = L.solids[r];
                    draw_rectangle(_mx + _b[0] * _ms, _my + _b[1] * _ms, _mx + (_b[0] + _b[2]) * _ms, _my + min(_b[1] + _b[3], GAME_H) * _ms, false);
                }
                draw_set_colour(L.plat_top);
                for (r = 0; r < array_length(L.oneways); r++) {
                    var _o = L.oneways[r];
                    draw_rectangle(_mx + _o[0] * _ms, _my + _o[1] * _ms, _mx + (_o[0] + _o[2]) * _ms, _my + _o[1] * _ms + 3, false);
                }
                draw_set_colour(make_colour_rgb(255, 120, 20));
                for (r = 0; r < array_length(L.lava); r++) {
                    var _lv = L.lava[r];
                    draw_rectangle(_mx + _lv[0] * _ms, _my + _lv[1] * _ms, _mx + (_lv[0] + _lv[2]) * _ms, _my + min(_lv[1] + _lv[3], GAME_H) * _ms, false);
                }
                draw_set_colour(c_white);
                draw_text_outlined(_lx + _w / 2, _ly + 160, string(n + 1) + ". " + L.name, 1.7, _sel ? c_yellow : c_white, c_black, 1);
                draw_text_outlined(_lx + _w / 2, _ly + 188, L.subtitle, 1.05, c_ltgray, c_black, 1);
            } else {
                // Gira: un trocito de cada nivel
                for (var g = 0; g < LEVEL_COUNT; g++) {
                    var Lg = level_get(g);
                    draw_rectangle_colour(_mx + g * 60, _my, _mx + g * 60 + 60, _my + GAME_H * _ms, Lg.sky_top, Lg.sky_top, Lg.sky_bottom, Lg.sky_bottom, false);
                }
                draw_text_outlined(_lx + _w / 2, _my + 60, "?", 5, c_white, c_black, 0.7 + 0.3 * sin(_t * 4));
                draw_text_outlined(_lx + _w / 2, _ly + 160, "GIRA GALACTICA", 1.7, _sel ? c_yellow : c_white, c_black, 1);
                draw_text_outlined(_lx + _w / 2, _ly + 188, "Los 5 niveles seguidos - gana 3 rondas", 1.05, c_ltgray, c_black, 1);
            }
        }
        draw_text_outlined(GAME_W / 2, 650, "Mover = elegir   -   Golpe / ENTER = jugar   -   Disparo / ESC = volver", 1.5, c_white, c_black, 1);
        break;

    // ===========================================================
    case "countdown":
    case "fight":
    case "roundend":
        draw_hud();
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        if (state == "countdown") {
            // Nombre del nivel y numero de ronda
            var _a = clamp(timer / 20, 0, 1);
            draw_text_outlined(GAME_W / 2, 230, "RONDA " + string(round_num), 2.5, c_white, c_black, _a);
            draw_text_outlined(GAME_W / 2, 270, global.level_data.name, 2, make_colour_rgb(255, 220, 140), c_black, _a);
            var _num = 3 - (timer div 60);
            var _f = (timer mod 60) / 60;
            var _sc = 9 * (1 + (1 - _f) * (1 - _f) * 0.8);
            if (_num > 0) draw_text_outlined(GAME_W / 2, 380, string(_num), _sc, c_white, make_colour_rgb(80, 20, 120), 1 - _f * 0.6);
        }
        if (state == "fight" && timer < 50) {
            var _f2 = timer / 50;
            draw_text_outlined(GAME_W / 2, 360, "PELEA!", 8 + _f2 * 4, make_colour_rgb(255, 230, 80), make_colour_rgb(150, 30, 10), 1 - _f2);
        }
        if (state == "roundend") {
            var _in = clamp(banner_t / 15, 0, 1);
            draw_set_alpha(0.55 * _in);
            draw_set_colour(c_black);
            draw_rectangle(0, 300, GAME_W, 430, false);
            draw_set_alpha(1);
            if (round_winner >= 0) {
                var _ws = global.slots[round_winner];
                var _wc = global.characters[_ws.char_id];
                var _who = (_ws.is_cpu ? "CPU" : "P" + string(round_winner + 1)) + "  " + _wc.name;
                draw_text_outlined(GAME_W / 2 + (1 - _in) * 600, 345, _who + " GANA LA RONDA!", 3.2, global.player_colors[round_winner], c_black, 1);
                draw_text_outlined(GAME_W / 2 - (1 - _in) * 600, 395, "Victorias: " + string(_ws.wins) + " / " + string(rounds_to_win), 1.8, c_white, c_black, 1);
            } else {
                draw_text_outlined(GAME_W / 2, 365, "EMPATE!", 4, c_white, c_black, _in);
            }
        }
        break;
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_colour(c_white);
draw_set_alpha(1);
