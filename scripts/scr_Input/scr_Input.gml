// =====================================================================
//  scr_Input - Teclados, mandos y bots (CPU)
//
//  TECLADO 1 : A/D mover, W saltar, S bajar, C golpe, V disparo,
//              Shift izq. correr, Espacio empezar
//  TECLADO 2 : Flechas mover/saltar/bajar, Num0 o "." golpe,
//              Ctrl der. o "-" disparo, Shift der. correr, Enter empezar
//  MANDO     : Stick/cruceta mover, A saltar, X golpe, B/Y disparo,
//              gatillos/bumpers correr, Start empezar
// =====================================================================

#macro KEY_PERIOD 190
#macro KEY_SLASH  189   // tecla "-" (en teclado espanol esta donde "/" en el ingles)

function input_blank() {
    return {
        left: false, right: false, down: false,
        jump: false, jump_held: false,
        punch: false, shoot: false, sprint: false,
        nav_left: false, nav_right: false, nav_up: false, nav_down: false,
        confirm: false, back: false, start: false
    };
}

function input_device(_type, _pad) {
    return { type: _type, pad: _pad, prev_x: 0, prev_y: 0 };
}

function input_device_name(_dev) {
    if (is_undefined(_dev)) return "CPU";
    switch (_dev.type) {
        case "kb1": return "TECLADO 1";
        case "kb2": return "TECLADO 2";
        case "pad": return "MANDO " + string(_dev.pad + 1);
    }
    return "?";
}

/// Lee un dispositivo UNA vez por frame y devuelve un struct de entrada.
function input_poll(_dev) {
    var _in = input_blank();
    if (is_undefined(_dev)) return _in;

    switch (_dev.type) {
        case "kb1":
            _in.left      = keyboard_check(ord("A"));
            _in.right     = keyboard_check(ord("D"));
            _in.down      = keyboard_check(ord("S"));
            _in.jump      = keyboard_check_pressed(ord("W"));
            _in.jump_held = keyboard_check(ord("W"));
            _in.punch     = keyboard_check_pressed(ord("C"));
            _in.shoot     = keyboard_check(ord("V"));
            _in.sprint    = keyboard_check(vk_lshift);
            _in.nav_left  = keyboard_check_pressed(ord("A"));
            _in.nav_right = keyboard_check_pressed(ord("D"));
            _in.nav_up    = keyboard_check_pressed(ord("W"));
            _in.nav_down  = keyboard_check_pressed(ord("S"));
            _in.confirm   = keyboard_check_pressed(ord("C"));
            _in.back      = keyboard_check_pressed(ord("V"));
            _in.start     = keyboard_check_pressed(vk_space);
            break;

        case "kb2":
            _in.left      = keyboard_check(vk_left);
            _in.right     = keyboard_check(vk_right);
            _in.down      = keyboard_check(vk_down);
            _in.jump      = keyboard_check_pressed(vk_up);
            _in.jump_held = keyboard_check(vk_up);
            _in.punch     = keyboard_check_pressed(vk_numpad0) || keyboard_check_pressed(KEY_PERIOD);
            _in.shoot     = keyboard_check(vk_rcontrol) || keyboard_check(KEY_SLASH);
            _in.sprint    = keyboard_check(vk_rshift);
            _in.nav_left  = keyboard_check_pressed(vk_left);
            _in.nav_right = keyboard_check_pressed(vk_right);
            _in.nav_up    = keyboard_check_pressed(vk_up);
            _in.nav_down  = keyboard_check_pressed(vk_down);
            _in.confirm   = _in.punch;
            _in.back      = keyboard_check_pressed(vk_rcontrol) || keyboard_check_pressed(KEY_SLASH);
            _in.start     = keyboard_check_pressed(vk_enter);
            break;

        case "pad":
            var _p = _dev.pad;
            if (!gamepad_is_connected(_p)) break;
            var _ax = gamepad_axis_value(_p, gp_axislh);
            var _ay = gamepad_axis_value(_p, gp_axislv);
            var _sx = 0;
            var _sy = 0;
            if (_ax < -0.4 || gamepad_button_check(_p, gp_padl)) _sx = -1;
            if (_ax >  0.4 || gamepad_button_check(_p, gp_padr)) _sx =  1;
            if (_ay < -0.5 || gamepad_button_check(_p, gp_padu)) _sy = -1;
            if (_ay >  0.5 || gamepad_button_check(_p, gp_padd)) _sy =  1;

            _in.left      = (_sx < 0);
            _in.right     = (_sx > 0);
            _in.down      = (_sy > 0);
            _in.jump      = gamepad_button_check_pressed(_p, gp_face1);
            _in.jump_held = gamepad_button_check(_p, gp_face1);
            _in.punch     = gamepad_button_check_pressed(_p, gp_face3);
            _in.shoot     = gamepad_button_check(_p, gp_face2) || gamepad_button_check(_p, gp_face4);
            _in.sprint    = gamepad_button_check(_p, gp_shoulderr) || gamepad_button_check(_p, gp_shoulderrb)
                         || gamepad_button_check(_p, gp_shoulderl) || gamepad_button_check(_p, gp_shoulderlb);
            _in.nav_left  = (_sx < 0 && _dev.prev_x >= 0);
            _in.nav_right = (_sx > 0 && _dev.prev_x <= 0);
            _in.nav_up    = (_sy < 0 && _dev.prev_y >= 0);
            _in.nav_down  = (_sy > 0 && _dev.prev_y <= 0);
            _in.confirm   = gamepad_button_check_pressed(_p, gp_face1) || gamepad_button_check_pressed(_p, gp_face3);
            _in.back      = gamepad_button_check_pressed(_p, gp_face2);
            _in.start     = gamepad_button_check_pressed(_p, gp_start);
            _dev.prev_x = _sx;
            _dev.prev_y = _sy;
            break;
    }
    return _in;
}

/// true si se pulso cualquier tecla, clic o boton de mando
function input_any_pressed() {
    if (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any)) return true;
    for (var _p = 0; _p < 12; _p++) {
        if (!gamepad_is_connected(_p)) continue;
        if (gamepad_button_check_pressed(_p, gp_face1) || gamepad_button_check_pressed(_p, gp_face2)
        ||  gamepad_button_check_pressed(_p, gp_face3) || gamepad_button_check_pressed(_p, gp_face4)
        ||  gamepad_button_check_pressed(_p, gp_start)) return true;
    }
    return false;
}

// ---------------------------------------------------------------------
//  IA sencilla para los bots. Se llama con el id del slime.
// ---------------------------------------------------------------------
function ai_input(_s) {
    var _in = input_blank();
    with (_s) {
        // Elegir objetivo: el enemigo vivo mas cercano
        ai.retarget -= 1;
        if (ai.retarget <= 0 || !instance_exists(ai.target)) {
            ai.retarget = 45 + irandom(45);
            ai.target = noone;
            var _best = 100000;
            with (obj_Slime) {
                if (id == other.id) continue;
                var _d = point_distance(x, y, other.x, other.y);
                if (_d < _best) { _best = _d; other.ai.target = id; }
            }
        }
        var _t = ai.target;
        if (!instance_exists(_t)) return _in;

        var _dx  = _t.x - x;
        var _dy  = _t.y - y;
        var _adx = abs(_dx);
        var _dir = (_dx >= 0) ? 1 : -1;

        // Moverse hacia el objetivo (o girarse si esta cerca)
        if (_adx > 64) {
            if (_dir > 0) _in.right = true; else _in.left = true;
        } else if (_dir != facing) {
            if (_dir > 0) _in.right = true; else _in.left = true;
        }
        _in.sprint = (_adx > 320);

        // Evitar pozos y lava delante
        var _ahead_x = x + _dir * 44;
        var _floor_ahead = collision_line(_ahead_x, bbox_bottom, _ahead_x, room_height, obj_PlatformPlaceholder, false, true) != noone
                        || collision_line(_ahead_x, bbox_bottom, _ahead_x, room_height, obj_OneWay, false, true) != noone;
        var _lava_ahead = collision_line(_ahead_x, bbox_bottom, _ahead_x, bbox_bottom + 140, obj_Lava, false, true) != noone;

        // Saltar: objetivo arriba, pared delante, pozo o lava
        if (grounded) {
            if ((_dy < -60 && random(1) < 0.06)
            ||  place_meeting(x + _dir * 20, y, obj_PlatformPlaceholder)
            ||  !_floor_ahead || _lava_ahead) {
                _in.jump = true;
                ai.hold_jump = 14;
            }
        } else if (vsp > 1 && jumps_left > 0 && (_dy < -70 || bbox_top > room_height - 120) && random(1) < 0.08) {
            _in.jump = true;
            ai.hold_jump = 12;
        }
        if (ai.hold_jump > 0) { ai.hold_jump -= 1; _in.jump_held = true; }

        // Bajar de plataformas si el objetivo esta debajo
        if (grounded && _dy > 90 && random(1) < 0.03) ai.drop = 12;
        if (ai.drop > 0) { ai.drop -= 1; _in.down = true; }

        // Esquivar disparos
        var _p = instance_nearest(x, y, obj_Projectile);
        if (_p != noone && _p.owner != id && grounded && abs(_p.y - y) < 40
        &&  sign(x - _p.x) == _p.dir && abs(_p.x - x) < 140 && random(1) < 0.25) {
            _in.jump = true;
            ai.hold_jump = 10;
        }

        // Atacar
        if (_adx < 72 && abs(_dy) < 44 && random(1) < 0.18) _in.punch = true;
        if (_adx > 110 && abs(_dy) < 34 && _dir == facing && random(1) < 0.05) _in.shoot = true;
    }
    return _in;
}
