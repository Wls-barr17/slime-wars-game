/// obj_GameManager - Step
if (needs_init) first_step();

// Temblor de camara
if (global.shake > 0.3) {
    camera_set_view_pos(cam, random_range(-global.shake, global.shake), random_range(-global.shake, global.shake));
    global.shake *= 0.86;
} else {
    global.shake = 0;
    camera_set_view_pos(cam, 0, 0);
}
if (global.hitstop > 0) global.hitstop -= 1;

timer += 1;
banner_t += 1;

// Barra de vida "rastro" (baja despacio despues del golpe)
for (var i = 0; i < MAX_PLAYERS; i++) {
    var _s = global.slots[i];
    if (is_undefined(_s)) continue;
    var _target = 0;
    if (instance_exists(_s.inst)) _target = _s.inst.hp / _s.inst.max_hp;
    _s.hp_trail = (_s.hp_trail > _target) ? max(_target, _s.hp_trail - 0.006) : _target;
}

switch (state) {
    // ===========================================================
    //  LOBBY: unirse y elegir personaje
    // ===========================================================
    case "lobby":
        // Unirse
        if (keyboard_check_pressed(ord("C"))) try_join("kb1", -1);
        if (keyboard_check_pressed(vk_numpad0) || keyboard_check_pressed(KEY_PERIOD)) try_join("kb2", -1);
        for (var _p = 0; _p < 12; _p++) {
            if (gamepad_is_connected(_p) && (gamepad_button_check_pressed(_p, gp_face1) || gamepad_button_check_pressed(_p, gp_start))) {
                try_join("pad", _p);
            }
        }
        // Anadir / quitar bots
        if (keyboard_check_pressed(vk_tab)) {
            var _f = free_slot();
            if (_f >= 0) {
                global.slots[_f] = new_slot(undefined, true, irandom(array_length(global.characters) - 1));
                sfx(LanzamientoAtack, 0.1);
            }
        }
        if (keyboard_check_pressed(vk_backspace)) {
            for (var j = MAX_PLAYERS - 1; j >= 0; j--) {
                if (!is_undefined(global.slots[j]) && global.slots[j].is_cpu) { global.slots[j] = undefined; break; }
            }
        }

        // Cada jugador elige personaje y se pone listo
        var _ins = poll_humans();
        var _start = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
        for (var k = 0; k < MAX_PLAYERS; k++) {
            var _s2 = global.slots[k];
            if (is_undefined(_s2)) continue;
            if (_s2.is_cpu) continue;
            var _in = _ins[k];
            if (_in.start) _start = true;
            if (_s2.just_joined) { _s2.just_joined = false; continue; }
            var _n = array_length(global.characters);
            if (_s2.ready) {
                if (_in.back) _s2.ready = false;
            } else {
                if (_in.nav_left)  { _s2.char_id = (_s2.char_id + _n - 1) mod _n; sfx(Golpesonido, 0.3); }
                if (_in.nav_right) { _s2.char_id = (_s2.char_id + 1) mod _n;      sfx(Golpesonido, 0.3); }
                if (_in.confirm)   { _s2.ready = true; sfx(LanzamientoAtack, 0); }
                else if (_in.back) { global.slots[k] = undefined; }
            }
        }
        if (_start && all_ready()) {
            state = "levelselect";
            timer = 0;
            sfx(LanzamientoAtack, 0);
        }
        break;

    // ===========================================================
    //  SELECCION DE NIVEL (5 niveles + gira)
    // ===========================================================
    case "levelselect":
        var _ins2 = poll_humans();
        var _go = (timer > 10) && (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space));
        var _back = keyboard_check_pressed(vk_escape);
        for (var m = 0; m < MAX_PLAYERS; m++) {
            var _i2 = _ins2[m];
            if (is_undefined(_i2)) continue;
            if (_i2.nav_left)  { level_sel = (level_sel + 5) mod 6; sfx(Golpesonido, 0.3); }
            if (_i2.nav_right) { level_sel = (level_sel + 1) mod 6; sfx(Golpesonido, 0.3); }
            if (_i2.nav_up || _i2.nav_down) { level_sel = (level_sel + 3) mod 6; sfx(Golpesonido, 0.3); }
            if (timer > 10 && (_i2.confirm || _i2.start)) _go = true;
            if (_i2.back) _back = true;
        }
        // Vista previa del nivel seleccionado detras del menu
        var _preview = (level_sel == LEVEL_TOUR) ? 0 : level_sel;
        if (_preview != global.level_id) level_build(_preview);

        if (_back) {
            state = "lobby";
            for (var q = 0; q < MAX_PLAYERS; q++) {
                var _s3 = global.slots[q];
                if (!is_undefined(_s3)) _s3.ready = _s3.is_cpu;
            }
        } else if (_go) {
            sfx(LanzamientoAtack, 0);
            start_match();
        }
        break;

    // ===========================================================
    //  CUENTA ATRAS 3-2-1-PELEA
    // ===========================================================
    case "countdown":
        with (obj_Slime) frozen = true;
        if (timer mod 60 == 1 && timer < 180) sfx(Golpesonido, 0);
        if (timer >= 180) {
            state = "fight";
            timer = 0;
            with (obj_Slime) frozen = false;
            sfx(LanzamientoAtack, 0);
            fx_shake(6);
        }
        break;

    // ===========================================================
    //  PELEA
    // ===========================================================
    case "fight":
        var _alive = 0;
        var _last = -1;
        for (var a = 0; a < MAX_PLAYERS; a++) {
            var _s4 = global.slots[a];
            if (!is_undefined(_s4) && _s4.alive) { _alive += 1; _last = a; }
        }
        if (_alive <= 1) {
            round_winner = _last;
            if (_last >= 0) global.slots[_last].wins += 1;
            state = "roundend";
            timer = 0;
            banner_t = 0;
            with (obj_Slime) frozen = true;
        }
        break;

    // ===========================================================
    //  FIN DE RONDA
    // ===========================================================
    case "roundend":
        if (timer == 1 && round_winner >= 0 && instance_exists(global.slots[round_winner].inst)) {
            var _w = global.slots[round_winner].inst;
            fx_burst(_w.x, _w.y, global.pt_star, global.player_colors[round_winner], 20);
        }
        if (timer >= 170) {
            if (round_winner >= 0 && global.slots[round_winner].wins >= rounds_to_win) {
                global.match_winner = round_winner;
                clear_arena();
                room_goto(Room1End);
            } else {
                start_round();
            }
        }
        break;
}
