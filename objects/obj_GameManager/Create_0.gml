/// obj_GameManager - Create
// Controla toda la partida en Room1:
//   lobby -> levelselect -> countdown -> fight -> roundend -> ... -> Room1End

display_set_gui_size(GAME_W, GAME_H);
fx_room_start();
level_setup_layers();

// Camara (para el temblor de pantalla)
view_enabled = true;
view_visible[0] = true;
view_xport[0] = 0;
view_yport[0] = 0;
view_wport[0] = GAME_W;
view_hport[0] = GAME_H;
cam = camera_create_view(0, 0, GAME_W, GAME_H);
view_camera[0] = cam;

music_play(MusicBatalla);

state = "lobby";
timer = 0;
round_num = 0;
rounds_to_win = 2;
round_winner = -1;
level_sel = global.level_choice;
banner_t = 0;

// Las plataformas se construyen en el primer Step (cuando ya existen
// todas las instancias de la sala, incluidas las plataformas originales)
needs_init = true;

// ---------------------------------------------------------------
//  Jugadores (slots). Cada slot:
//  { device, is_cpu, char_id, ready, wins, alive, inst, hp_trail, just_joined }
// ---------------------------------------------------------------
if (is_undefined(global.slots)) {
    global.slots = array_create(MAX_PLAYERS, undefined);
}

new_slot = function(_device, _is_cpu, _char) {
    return { device: _device, is_cpu: _is_cpu, char_id: _char, ready: _is_cpu,
             wins: 0, alive: false, inst: noone, hp_trail: 1, just_joined: true };
};

slot_count = function() {
    var _n = 0;
    for (var i = 0; i < MAX_PLAYERS; i++) if (!is_undefined(global.slots[i])) _n += 1;
    return _n;
};

free_slot = function() {
    for (var i = 0; i < MAX_PLAYERS; i++) if (is_undefined(global.slots[i])) return i;
    return -1;
};

device_taken = function(_type, _pad) {
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (is_undefined(_s) || is_undefined(_s.device)) continue;
        if (_s.device.type == _type && (_type != "pad" || _s.device.pad == _pad)) return true;
    }
    return false;
};

try_join = function(_type, _pad) {
    if (device_taken(_type, _pad)) return;
    var _i = free_slot();
    if (_i < 0) return;
    global.slots[_i] = new_slot(input_device(_type, _pad), false, _i mod array_length(global.characters));
    sfx(LanzamientoAtack, 0.1);
};

all_ready = function() {
    var _n = 0;
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (is_undefined(_s)) continue;
        if (!_s.ready) return false;
        _n += 1;
    }
    return _n >= 2;
};

/// Lee la entrada de todos los humanos (para menus)
poll_humans = function() {
    var _out = array_create(MAX_PLAYERS, undefined);
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (!is_undefined(_s) && !_s.is_cpu) _out[i] = input_poll(_s.device);
    }
    return _out;
};

clear_arena = function() {
    with (obj_Slime) instance_destroy();
    with (obj_Projectile) instance_destroy();
    with (obj_Hitbox) instance_destroy();
    with (obj_PowerUp) instance_destroy();
};

start_match = function() {
    global.level_choice = level_sel;
    rounds_to_win = (level_sel == LEVEL_TOUR) ? 3 : 2;
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (!is_undefined(_s)) _s.wins = 0;
    }
    round_num = 0;
    start_round();
};

start_round = function() {
    round_num += 1;
    var _lv = (global.level_choice == LEVEL_TOUR) ? ((round_num - 1) mod LEVEL_COUNT) : global.level_choice;
    clear_arena();
    level_build(_lv);
    var _spawns = global.level_data.spawns;
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (is_undefined(_s)) continue;
        var _sp = _spawns[i];
        var _inst = instance_create_layer(_sp[0], _sp[1], "Instances", obj_Slime,
            { slot: i, char_id: _s.char_id, device: _s.device, is_cpu: _s.is_cpu });
        _s.inst = _inst;
        _s.alive = true;
        _s.hp_trail = 1;
    }
    state = "countdown";
    timer = 0;
    banner_t = 0;
};

first_step = function() {
    needs_init = false;
    level_build(0);
    // Revancha directa desde Room1End o desde el menu de pausa
    if (global.rematch && slot_count() >= 2) {
        global.rematch = false;
        level_sel = global.level_choice;
        start_match();
    } else {
        global.rematch = false;
        // Al volver al lobby, nadie esta listo salvo los bots
        for (var i = 0; i < MAX_PLAYERS; i++) {
            var _s = global.slots[i];
            if (!is_undefined(_s)) { _s.ready = _s.is_cpu; _s.just_joined = false; }
        }
    }
};

/// HUD de la pelea: tarjeta por jugador con retrato, vida y victorias
draw_hud = function() {
    var _t = current_time / 1000;
    for (var i = 0; i < MAX_PLAYERS; i++) {
        var _s = global.slots[i];
        if (is_undefined(_s)) continue;
        var _ch  = global.characters[_s.char_id];
        var _set = variable_struct_get(global.sprite_sets, _ch.sprites);
        var _pc  = global.player_colors[i];
        var _x1 = 16 + i * 316;
        var _y1 = 10;
        var _x2 = _x1 + 300;
        var _y2 = _y1 + 70;
        var _dead = !_s.alive;
        var _hp = 0;
        if (instance_exists(_s.inst)) _hp = _s.inst.hp / _s.inst.max_hp;

        draw_panel(_x1, _y1, _x2, _y2, _dead ? make_colour_rgb(40, 40, 40) : merge_colour(_pc, c_black, 0.6), 0.85);

        // Retrato (encogido si esta herido)
        var _shake = (_hp < 0.3 && !_dead) ? sin(_t * 40) * 1.5 : 0;
        var _ps = 0.75 * (0.6 + 0.4 * max(_hp, 0.2));
        fx_draw_tinted(_set.idle, _t * 8, _x1 + 38 + _shake, _y1 + 36, _ps * _set.facing, _ps, _ch.hue, 0, _dead ? 0.35 : 1);

        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        var _tag = (_s.is_cpu ? "CPU" : "P" + string(i + 1)) + " " + _ch.name;
        draw_text_outlined(_x1 + 76, _y1 + 18, _tag, 1.4, _dead ? c_gray : _pc, c_black, 1);

        if (_dead) {
            draw_text_outlined(_x1 + 76, _y1 + 46, "K.O.", 2, make_colour_rgb(255, 80, 80), c_black, 1);
        } else {
            draw_bar(_x1 + 76, _y1 + 38, 150, 14, _hp, _s.hp_trail, _hp > 0.3 ? _ch.color : make_colour_rgb(255, 60, 60));
        }

        // Victorias de ronda
        for (var w = 0; w < rounds_to_win; w++) {
            var _wx = _x1 + 246 + (w mod 3) * 16;
            var _wy = _y1 + 22 + (w div 3) * 16;
            draw_set_colour(c_black);
            draw_circle(_wx, _wy, 7, false);
            draw_set_colour(w < _s.wins ? c_yellow : make_colour_rgb(70, 60, 80));
            draw_circle(_wx, _wy, 5, false);
        }
        draw_set_colour(c_white);
    }

    // Nivel actual abajo
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_outlined(GAME_W / 2, GAME_H - 16, global.level_data.name + "  -  RONDA " + string(round_num), 1.2, c_white, c_black, 0.75);
};
