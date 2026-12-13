/// obj_Intro - Draw GUI
var _sx = random_range(-shake, shake);
var _sy = random_range(-shake, shake);
var _tt = current_time / 1000;
var _ground = 560;

// Segunda mitad del fundido: ya no se dibuja la intro, se descubre el menu
if (fading && fade >= 0.5) {
    draw_set_alpha(1 - (fade - 0.5) * 2);
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GAME_W, GAME_H, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    exit;
}

// Fondo: degradado espacial + estrellas
draw_rectangle_colour(0, 0, GAME_W, GAME_H, make_colour_rgb(8, 4, 24), make_colour_rgb(8, 4, 24), make_colour_rgb(50, 20, 80), make_colour_rgb(50, 20, 80), false);
draw_set_colour(c_white);
for (var i = 0; i < array_length(stars); i++) {
    var st = stars[i];
    draw_set_alpha(clamp(t / 60, 0, 1) * (0.3 + 0.7 * abs(sin(_tt * 1.3 + st[3]))));
    draw_rectangle(st[0], st[1], st[0] + st[2], st[1] + st[2], false);
}
draw_set_alpha(1);

// Planeta que sube
var _py = lerp(GAME_H + 50, 120, clamp(t / 200, 0, 1));
gpu_set_blendmode(bm_add);
draw_circle_colour(GAME_W / 2 + _sx, _py + 240 + _sy, 330, make_colour_rgb(60, 20, 90), c_black, false);
gpu_set_blendmode(bm_normal);
draw_sprite_ext(Planet, 0, GAME_W / 2 - 240 + _sx, _py + _sy, 3, 3, 0, c_white, 1);

// Suelo
draw_rectangle_colour(0, _ground + 28 + _sy, GAME_W, GAME_H, make_colour_rgb(60, 30, 90), make_colour_rgb(60, 30, 90), make_colour_rgb(20, 10, 30), make_colour_rgb(20, 10, 30), false);
draw_set_colour(make_colour_rgb(170, 90, 220));
draw_rectangle(0, _ground + 28 + _sy, GAME_W, _ground + 34 + _sy, false);
draw_set_colour(c_white);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Textos de la historia
if (t < 230) typewriter("En un planeta muy, muy lejano...", 40, GAME_W / 2, 470, 2.4, c_white);
if (t >= 230 && t < 540) typewriter("...cuatro slimes despertaron con un solo deseo:", 230, GAME_W / 2, 90, 2.2, c_white);
if (t >= 540 && t < 720) {
    var _k = clamp((t - 540) / 20, 0, 1);
    draw_text_outlined(GAME_W / 2 + _sx, 110 + _sy, "SER EL REY DEL PLANETA!", 3 + (1 - _k) * 4, make_colour_rgb(255, 220, 80), make_colour_rgb(120, 20, 20), _k);
}

// Slimes
for (var j = 0; j < 4; j++) {
    var s = slimes[j];
    if (!s.active) continue;
    var _ch = global.characters[s.ch];
    var _set = variable_struct_get(global.sprite_sets, _ch.sprites);
    var _face = (s.x < GAME_W / 2) ? 1 : -1;
    var _spr = s.landed ? _set.idle : (s.vy < 0 ? _set.jump_up : _set.jump_down);
    var _ys = 2 * s.sq;
    var _xs = 2 * (2 - s.sq) * _face * _set.facing;
    // sombra
    draw_set_alpha(0.35);
    draw_set_colour(c_black);
    draw_ellipse(s.x - 40 + _sx, _ground + 22 + _sy, s.x + 40 + _sx, _ground + 34 + _sy, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    fx_draw_tinted(_spr, _tt * 8, s.x + _sx, s.y + _sy + (1 - s.sq) * 58, _xs, _ys, _ch.hue, 0, 1);
    if (t < 540 && s.label > 0) {
        draw_text_outlined(s.x, _ground + 70 - (1 - s.label) * 20, _ch.name, 2, _ch.color, c_black, s.label);
    }
}

// Particulas
for (var p = 0; p < array_length(parts); p++) {
    var q = parts[p];
    draw_set_alpha(clamp(q.life / 30, 0, 1));
    draw_set_colour(q.col);
    draw_rectangle(q.x - q.size / 2, q.y - q.size / 2, q.x + q.size / 2, q.y + q.size / 2, false);
}
draw_set_alpha(1);
draw_set_colour(c_white);

// Logo final: las letras caen una a una
if (t >= 700) {
    var _title = "SLIME WARS";
    var _n = string_length(_title);
    var _scale = 9;
    var _cw = 8 * _scale;
    var _x0 = GAME_W / 2 - (_n - 1) * _cw / 2;
    for (var c = 1; c <= _n; c++) {
        var _lt = t - 700 - c * 6;
        if (_lt < 0) continue;
        var _drop = max(0, 1 - _lt / 18);
        var _bounce = (_lt < 30) ? abs(sin(_lt / 30 * pi * 2)) * (1 - _lt / 30) * 20 : 0;
        var _ly = 200 - _drop * 300 - _bounce + sin(_tt * 3 + c * 0.6) * 5;
        var _col = global.characters[c mod 4].color;
        draw_text_outlined(_x0 + (c - 1) * _cw + _sx, _ly + _sy, string_char_at(_title, c), _scale, _col, make_colour_rgb(30, 10, 50), 1);
    }
    if (t > 790) {
        var _a = clamp((t - 790) / 30, 0, 1);
        draw_text_outlined(GAME_W / 2, 290, "BATALLA DE SLIMES  -  DE 1 A 4 JUGADORES", 2, c_white, c_black, _a);
    }
    if (t > 840) {
        draw_text_outlined(GAME_W / 2, 660, "PULSA CUALQUIER TECLA", 2.2, make_colour_rgb(255, 230, 120), c_black, 0.5 + 0.5 * abs(sin(_tt * 4)));
    }
}

if (t < 700) draw_text_outlined(GAME_W - 120, GAME_H - 24, "Saltar: cualquier tecla", 1.1, c_ltgray, c_black, 0.7);

// Flash blanco del choque y fundido de salida
if (flash > 0) {
    draw_set_alpha(flash);
    draw_set_colour(c_white);
    draw_rectangle(0, 0, GAME_W, GAME_H, false);
}
if (fading) {
    draw_set_alpha(min(fade * 2, 1));
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GAME_W, GAME_H, false);
}
// Fundido de entrada
if (t < 30) {
    draw_set_alpha(1 - t / 30);
    draw_set_colour(c_black);
    draw_rectangle(0, 0, GAME_W, GAME_H, false);
}
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
