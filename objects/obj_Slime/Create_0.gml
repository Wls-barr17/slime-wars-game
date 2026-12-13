/// obj_Slime - Create
// Variables que llegan desde obj_GameManager al crear la instancia:
//   slot (0-3), char_id (0-3), device (struct o undefined), is_cpu (bool)

stats = global.characters[char_id];
set   = variable_struct_get(global.sprite_sets, stats.sprites);
hue   = stats.hue;
pcolor = global.player_colors[slot];
ccolor = stats.color;

max_hp  = stats.max_hp;
hp      = max_hp;

hsp = 0;
vsp = 0;
facing = (x < room_width / 2) ? 1 : -1;
grounded = false;
was_grounded = false;
jumps_left = 0;
coyote = 0;
jump_buffer = 0;

punch_cd = 0;
shot_cd = 0;
action_timer = 0;
action_sprite = -1;

stun = 0;
iframes = 60;          // pequena invulnerabilidad al aparecer
flash = 0;
slow_timer = 0;
squash_x = 1;
squash_y = 1;
last_hitbox = noone;

frozen = true;         // el GameManager lo libera al decir "PELEA!"
input = input_blank();
ai = { target: noone, retarget: 0, hold_jump: 0, drop: 0 };

// Mascara fija: cambiar de animacion no cambia la colision
mask_index   = spr_RedSlimeIdle;
sprite_index = set.idle;
image_speed  = 1;

/// Tamano segun la vida: el slime encoge al recibir dano
scale = 1;
update_scale = function() {
    scale = 0.4 + 0.6 * clamp(hp / 100, 0, 1.4);
    image_xscale = scale;
    image_yscale = scale;
};
update_scale();

/// Recibir dano. Devuelve true si el golpe entro.
take_damage = function(_amount, _dir, _knock, _effect) {
    if (iframes > 0 || hp <= 0) return false;
    hp -= _amount;
    iframes = 36;
    flash   = 1;
    stun    = 14;
    hsp = _dir * _knock / stats.weight;
    vsp = -(3 + _knock * 0.35) / stats.weight;
    squash_x = 1.35;
    squash_y = 0.7;
    if (_effect == "slow") slow_timer = 100;

    fx_hit(x, y, ccolor);
    fx_shake(3 + _amount * 0.25);
    global.hitstop = 4;
    sfx(Golpesonido, 0.15);

    if (hp <= 0) {
        knock_out();
    } else {
        update_scale();
        unstick();
    }
    return true;
};

/// K.O.: explosion de slime y fuera de la ronda
knock_out = function() {
    hp = 0;
    var _sl = global.slots[slot];
    if (!is_undefined(_sl)) {
        _sl.alive = false;
        _sl.inst  = noone;
    }
    fx_burst(x, y, global.pt_splat, ccolor, 40);
    fx_burst(x, y, global.pt_spark, c_white, 25);
    fx_burst(x, y, global.pt_ring, ccolor, 3);
    fx_shake(14);
    global.hitstop = 14;
    sfx(sonidoPerdida, 0.05);
    instance_destroy();
};

/// Si crecio dentro de una pared, empujarlo fuera
unstick = function() {
    if (!place_meeting(x, y, obj_PlatformPlaceholder)) return;
    for (var _i = 1; _i <= 48; _i++) {
        if (!place_meeting(x, y - _i, obj_PlatformPlaceholder)) { y -= _i; return; }
        if (!place_meeting(x - _i, y, obj_PlatformPlaceholder)) { x -= _i; return; }
        if (!place_meeting(x + _i, y, obj_PlatformPlaceholder)) { x += _i; return; }
    }
};

/// Volver a aparecer tras caer al vacio
respawn_from_fall = function() {
    var _sp = global.level_data.spawns[irandom(array_length(global.level_data.spawns) - 1)];
    x = _sp[0];
    y = -40;
    hsp = 0;
    vsp = 0;
    iframes = 90;
};

unstick();
