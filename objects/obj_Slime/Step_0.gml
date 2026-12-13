/// obj_Slime - Step

// Pausa de impacto (hitstop): todo se congela unos frames
if (global.hitstop > 0) {
    image_speed = 0;
    exit;
}
image_speed = 1;

// ---------------------------------------------------------------
//  Entrada
// ---------------------------------------------------------------
if (frozen) {
    input = input_blank();
} else if (is_cpu) {
    input = ai_input(id);
} else {
    input = input_poll(device);
}

// ---------------------------------------------------------------
//  Temporizadores
// ---------------------------------------------------------------
if (iframes > 0)  iframes -= 1;
if (punch_cd > 0) punch_cd -= 1;
if (shot_cd > 0)  shot_cd -= 1;
flash = max(0, flash - 0.15);
squash_x = lerp(squash_x, 1, 0.18);
squash_y = lerp(squash_y, 1, 0.18);

// ---------------------------------------------------------------
//  Movimiento horizontal
// ---------------------------------------------------------------
var _grav = 0.45 * global.level_data.gravity;
var _spd  = input.sprint ? stats.sprint : stats.walk;
if (slow_timer > 0) {
    slow_timer -= 1;
    _spd *= 0.55;
    if (slow_timer mod 6 == 0) fx_burst(x + random_range(-16, 16), y, global.pt_trail, make_colour_rgb(170, 230, 255), 1);
}

var _move = input.right - input.left;
if (stun > 0) {
    stun -= 1;
    hsp = lerp(hsp, 0, 0.06);
} else {
    var _accel = grounded ? 0.9 : 0.55;
    hsp = approach(hsp, _move * _spd, _accel);
    if (_move != 0) facing = _move;
}

// ---------------------------------------------------------------
//  Salto (con "coyote time", buffer y doble/triple salto)
// ---------------------------------------------------------------
if (grounded) coyote = 6; else coyote -= 1;
if (input.jump) jump_buffer = 7; else jump_buffer -= 1;

if (jump_buffer > 0 && stun <= 0) {
    if (coyote > 0) {
        vsp = -stats.jump;
        coyote = 0;
        jump_buffer = 0;
        jumps_left = stats.jumps - 1;
        squash_x = 0.7;
        squash_y = 1.35;
        fx_dust(x, bbox_bottom, 6);
    } else if (jumps_left > 0) {
        vsp = -stats.jump * 0.9;
        jumps_left -= 1;
        jump_buffer = 0;
        squash_x = 0.75;
        squash_y = 1.3;
        fx_burst(x, bbox_bottom, global.pt_ring, ccolor, 1);
    }
}
// Salto variable: soltar el boton corta el salto
if (vsp < -2 && !input.jump_held) vsp += _grav * 1.2;

vsp = min(vsp + _grav, 13);

// ---------------------------------------------------------------
//  Colisiones
// ---------------------------------------------------------------
unstick();

// Horizontal contra bloques solidos
if (place_meeting(x + hsp, y, obj_PlatformPlaceholder)) {
    var _s = sign(hsp);
    var _i = 0;
    while (!place_meeting(x + _s, y, obj_PlatformPlaceholder) && _i < 32) { x += _s; _i += 1; }
    hsp = 0;
}
x += hsp;

// Vertical contra bloques solidos
var _landed = false;
if (place_meeting(x, y + vsp, obj_PlatformPlaceholder)) {
    var _s2 = sign(vsp);
    var _j = 0;
    while (!place_meeting(x, y + _s2, obj_PlatformPlaceholder) && _j < 32) { y += _s2; _j += 1; }
    if (vsp > 0) _landed = true;
    vsp = 0;
} else if (vsp > 0 && !input.down) {
    // Plataformas de un solo sentido: solo frenan al caer desde arriba
    var _ow = instance_place(x, y + vsp, obj_OneWay);
    if (_ow != noone && bbox_bottom < _ow.bbox_top) {
        y += (_ow.bbox_top - 1) - bbox_bottom;
        var _guard = 0;
        while (!place_meeting(x, y + 1, _ow) && _guard < 4) { y += 1; _guard += 1; }
        vsp = 0;
        _landed = true;
    }
}
y += vsp;

// ?Esta en el suelo?
grounded = place_meeting(x, y + 1, obj_PlatformPlaceholder);
if (!grounded && !input.down) {
    var _ow2 = instance_place(x, y + 1, obj_OneWay);
    if (_ow2 != noone && bbox_bottom < _ow2.bbox_top) grounded = true;
}
if (grounded) jumps_left = stats.jumps - 1;

if (grounded && !was_grounded) {
    squash_x = 1.3;
    squash_y = 0.72;
    fx_dust(x, bbox_bottom, 5);
}
was_grounded = grounded;

// Bordes de la sala
x = clamp(x, 24, room_width - 24);

// Empuje suave entre jugadores (sin quedarse trabados)
with (obj_Slime) {
    if (id == other.id) continue;
    if (place_meeting(x, y, other.id)) {
        var _d = sign(x - other.x);
        if (_d == 0) _d = choose(-1, 1);
        if (!place_meeting(x + _d * 2, y, obj_PlatformPlaceholder)) x += _d * 2;
    }
}

// ---------------------------------------------------------------
//  Peligros: lava y caida al vacio
// ---------------------------------------------------------------
if (place_meeting(x, y, obj_Lava)) {
    if (iframes <= 0) {
        take_damage(20, -sign(x - room_width / 2), 2, "none");
        if (instance_exists(id)) {
            vsp = -14;
            fx_burst(x, bbox_bottom, global.pt_amb_ember, c_white, 20);
        }
    } else {
        vsp = min(vsp, -10);
    }
    if (!instance_exists(id)) exit;
}

if (bbox_top > room_height + 32) {
    iframes = 0;
    take_damage(30, 0, 0, "none");
    if (!instance_exists(id)) exit;
    respawn_from_fall();
}

// ---------------------------------------------------------------
//  Ataques
// ---------------------------------------------------------------
if (stun <= 0) {
    if (input.punch && punch_cd <= 0) {
        punch_cd = stats.punch_cd;
        action_sprite = set.hit;
        action_timer = 16;
        image_index = 0;
        var _hb = instance_create_layer(x + facing * 34 * scale, y, "Instances", obj_Hitbox);
        _hb.owner  = id;
        _hb.dir    = facing;
        _hb.damage = stats.punch_dmg;
        _hb.knock  = (stats.shot_effect == "heavy") ? 9 : 7;
        _hb.image_xscale = 1.5 * scale;
        _hb.image_yscale = 1.4 * scale;
        hsp += facing * 2.5;
        squash_x = 1.25;
        squash_y = 0.85;
        fx_burst(x + facing * 40 * scale, y, global.pt_spark, ccolor, 4);
        sfx(Golpesonido, 0.2);
    } else if (input.shoot && shot_cd <= 0) {
        shot_cd = stats.shot_cd;
        action_sprite = set.shoot;
        action_timer = 12;
        image_index = 0;
        var _pr = instance_create_layer(x + facing * 30 * scale, y - 4, "Instances", obj_Projectile);
        _pr.owner  = id;
        _pr.dir    = facing;
        _pr.spd    = stats.shot_speed;
        _pr.damage = stats.shot_dmg;
        _pr.effect = stats.shot_effect;
        _pr.spr    = set.ball;
        _pr.hue    = hue;
        _pr.colour = ccolor;
        hsp -= facing * 1.5;   // pequeno retroceso
        sfx(LanzamientoAtack, 0.15);
    }
}

// ---------------------------------------------------------------
//  Animacion
// ---------------------------------------------------------------
var _spr = set.idle;
if (action_timer > 0) {
    action_timer -= 1;
    _spr = action_sprite;
} else if (!grounded) {
    _spr = (vsp < 0) ? set.jump_up : set.jump_down;
} else if (abs(hsp) > 0.6) {
    _spr = (input.sprint && abs(hsp) > stats.walk) ? set.sprint : set.run;
}
if (sprite_index != _spr) {
    sprite_index = _spr;
    image_index = 0;
}
