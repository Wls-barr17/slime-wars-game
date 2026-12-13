// =====================================================================
//  scr_Fx - Efectos visuales y sonido
//  Particulas, temblor de camara, flash de golpe, texto con contorno,
//  dibujo de slimes con cambio de color (shader) y musica.
// =====================================================================

/// Inicializa shader y tipos de particulas (se puede llamar varias veces)
function fx_init() {
    if (global.fx_ready) return;
    global.fx_ready = true;

    global.shader_ok = shader_is_compiled(sh_SlimeColor);
    if (global.shader_ok) {
        global.u_hue   = shader_get_uniform(sh_SlimeColor, "u_hue");
        global.u_flash = shader_get_uniform(sh_SlimeColor, "u_flash");
    }

    // Chispas de golpe (aditivas)
    global.pt_spark = part_type_create();
    part_type_shape(global.pt_spark, pt_shape_spark);
    part_type_size(global.pt_spark, 0.15, 0.4, -0.01, 0);
    part_type_speed(global.pt_spark, 3, 8, -0.25, 0);
    part_type_direction(global.pt_spark, 0, 360, 0, 0);
    part_type_life(global.pt_spark, 12, 24);
    part_type_alpha2(global.pt_spark, 1, 0);
    part_type_blend(global.pt_spark, true);

    // Gotas de slime con gravedad
    global.pt_splat = part_type_create();
    part_type_shape(global.pt_splat, pt_shape_disk);
    part_type_size(global.pt_splat, 0.08, 0.22, -0.002, 0);
    part_type_speed(global.pt_splat, 2, 6, -0.05, 0);
    part_type_direction(global.pt_splat, 20, 160, 0, 0);
    part_type_gravity(global.pt_splat, 0.25, 270);
    part_type_life(global.pt_splat, 25, 45);
    part_type_alpha3(global.pt_splat, 1, 1, 0);

    // Polvo al saltar / aterrizar
    global.pt_dust = part_type_create();
    part_type_shape(global.pt_dust, pt_shape_smoke);
    part_type_size(global.pt_dust, 0.12, 0.25, 0.006, 0);
    part_type_speed(global.pt_dust, 0.5, 2, -0.04, 0);
    part_type_direction(global.pt_dust, 0, 180, 0, 0);
    part_type_colour1(global.pt_dust, make_colour_rgb(220, 210, 230));
    part_type_life(global.pt_dust, 18, 30);
    part_type_alpha2(global.pt_dust, 0.6, 0);

    // Anillo del doble salto
    global.pt_ring = part_type_create();
    part_type_shape(global.pt_ring, pt_shape_ring);
    part_type_size(global.pt_ring, 0.2, 0.2, 0.05, 0);
    part_type_life(global.pt_ring, 14, 14);
    part_type_alpha2(global.pt_ring, 0.9, 0);
    part_type_blend(global.pt_ring, true);

    // Estrellas al recoger power-ups
    global.pt_star = part_type_create();
    part_type_shape(global.pt_star, pt_shape_star);
    part_type_size(global.pt_star, 0.15, 0.3, -0.006, 0);
    part_type_speed(global.pt_star, 1.5, 4, -0.08, 0);
    part_type_direction(global.pt_star, 0, 360, 0, 0);
    part_type_orientation(global.pt_star, 0, 360, 6, 0, false);
    part_type_life(global.pt_star, 25, 40);
    part_type_alpha2(global.pt_star, 1, 0);
    part_type_blend(global.pt_star, true);

    // Estela de proyectiles
    global.pt_trail = part_type_create();
    part_type_shape(global.pt_trail, pt_shape_disk);
    part_type_size(global.pt_trail, 0.06, 0.12, -0.005, 0);
    part_type_life(global.pt_trail, 10, 16);
    part_type_alpha2(global.pt_trail, 0.8, 0);
    part_type_blend(global.pt_trail, true);

    // Confeti (pantalla de victoria)
    global.pt_confetti = part_type_create();
    part_type_shape(global.pt_confetti, pt_shape_square);
    part_type_size(global.pt_confetti, 0.06, 0.12, 0, 0);
    part_type_scale(global.pt_confetti, 1, 0.5);
    part_type_speed(global.pt_confetti, 1, 3, 0, 0.5);
    part_type_direction(global.pt_confetti, 250, 290, 0, 8);
    part_type_gravity(global.pt_confetti, 0.04, 270);
    part_type_orientation(global.pt_confetti, 0, 360, 8, 0, false);
    part_type_life(global.pt_confetti, 200, 300);

    // --- Ambiente de cada nivel ---
    global.pt_amb_firefly = part_type_create();     // Planeta purpura
    part_type_shape(global.pt_amb_firefly, pt_shape_disk);
    part_type_size(global.pt_amb_firefly, 0.03, 0.07, 0, 0.01);
    part_type_speed(global.pt_amb_firefly, 0.2, 0.6, 0, 0.1);
    part_type_direction(global.pt_amb_firefly, 0, 360, 0, 20);
    part_type_colour2(global.pt_amb_firefly, make_colour_rgb(220, 140, 255), make_colour_rgb(120, 200, 255));
    part_type_life(global.pt_amb_firefly, 180, 320);
    part_type_alpha3(global.pt_amb_firefly, 0, 0.9, 0);
    part_type_blend(global.pt_amb_firefly, true);

    global.pt_amb_spore = part_type_create();       // Bosque hongo
    part_type_shape(global.pt_amb_spore, pt_shape_disk);
    part_type_size(global.pt_amb_spore, 0.03, 0.08, 0, 0.005);
    part_type_speed(global.pt_amb_spore, 0.3, 0.9, 0, 0);
    part_type_direction(global.pt_amb_spore, 70, 110, 0, 15);
    part_type_colour2(global.pt_amb_spore, make_colour_rgb(140, 255, 160), make_colour_rgb(80, 220, 255));
    part_type_life(global.pt_amb_spore, 200, 360);
    part_type_alpha3(global.pt_amb_spore, 0, 0.8, 0);
    part_type_blend(global.pt_amb_spore, true);

    global.pt_amb_sand = part_type_create();        // Desierto
    part_type_shape(global.pt_amb_sand, pt_shape_pixel);
    part_type_size(global.pt_amb_sand, 1, 2.5, 0, 0);
    part_type_speed(global.pt_amb_sand, 2, 4, 0, 0.3);
    part_type_direction(global.pt_amb_sand, 175, 190, 0, 4);
    part_type_colour1(global.pt_amb_sand, make_colour_rgb(255, 205, 140));
    part_type_life(global.pt_amb_sand, 200, 400);
    part_type_alpha3(global.pt_amb_sand, 0, 0.7, 0);

    global.pt_amb_crystal = part_type_create();     // Luna cristal
    part_type_shape(global.pt_amb_crystal, pt_shape_flare);
    part_type_size(global.pt_amb_crystal, 0.05, 0.12, 0, 0);
    part_type_speed(global.pt_amb_crystal, 0.3, 0.8, 0, 0);
    part_type_direction(global.pt_amb_crystal, 260, 280, 0, 5);
    part_type_orientation(global.pt_amb_crystal, 0, 360, 2, 0, false);
    part_type_colour2(global.pt_amb_crystal, make_colour_rgb(180, 230, 255), make_colour_rgb(200, 160, 255));
    part_type_life(global.pt_amb_crystal, 240, 420);
    part_type_alpha3(global.pt_amb_crystal, 0, 0.8, 0);
    part_type_blend(global.pt_amb_crystal, true);

    global.pt_amb_ember = part_type_create();       // Volcan
    part_type_shape(global.pt_amb_ember, pt_shape_disk);
    part_type_size(global.pt_amb_ember, 0.02, 0.06, -0.0002, 0);
    part_type_speed(global.pt_amb_ember, 0.8, 2.2, 0, 0.1);
    part_type_direction(global.pt_amb_ember, 80, 100, 0, 10);
    part_type_colour3(global.pt_amb_ember, make_colour_rgb(255, 240, 150), make_colour_rgb(255, 120, 30), make_colour_rgb(160, 20, 10));
    part_type_life(global.pt_amb_ember, 120, 260);
    part_type_alpha3(global.pt_amb_ember, 1, 0.8, 0);
    part_type_blend(global.pt_amb_ember, true);
}

/// Crea los sistemas de particulas de la sala actual
function fx_room_start() {
    fx_init();
    global.ps_back  = part_system_create();
    part_system_depth(global.ps_back, 940);       // detras de plataformas
    global.ps_front = part_system_create();
    part_system_depth(global.ps_front, -50);      // delante de los slimes
    global.amb_emitter = part_emitter_create(global.ps_back);
    global.shake   = 0;
    global.hitstop = 0;
}

function fx_room_end() {
    if (variable_global_exists("ps_back") && part_system_exists(global.ps_back)) part_system_destroy(global.ps_back);
    if (variable_global_exists("ps_front") && part_system_exists(global.ps_front)) part_system_destroy(global.ps_front);
}

function fx_pause(_paused) {
    if (variable_global_exists("ps_back") && part_system_exists(global.ps_back))   part_system_automatic_update(global.ps_back, !_paused);
    if (variable_global_exists("ps_front") && part_system_exists(global.ps_front)) part_system_automatic_update(global.ps_front, !_paused);
}

/// Particulas de ambiente segun el nivel ("firefly","spore","sand","crystal","ember")
function fx_set_ambient(_kind) {
    var _ps = global.ps_back;
    var _em = global.amb_emitter;
    part_particles_clear(_ps);
    var _pt = global.pt_amb_firefly;
    var _rate = -4;   // negativo = 1 particula cada N frames de media
    switch (_kind) {
        case "spore":   _pt = global.pt_amb_spore;   _rate = -3; part_emitter_region(_ps, _em, 0, GAME_W, GAME_H - 140, GAME_H, ps_shape_rectangle, ps_distr_linear); break;
        case "sand":    _pt = global.pt_amb_sand;    _rate = 2;  part_emitter_region(_ps, _em, GAME_W, GAME_W + 40, 0, GAME_H, ps_shape_rectangle, ps_distr_linear); break;
        case "crystal": _pt = global.pt_amb_crystal; _rate = -3; part_emitter_region(_ps, _em, 0, GAME_W, -20, 0, ps_shape_rectangle, ps_distr_linear); break;
        case "ember":   _pt = global.pt_amb_ember;   _rate = 2;  part_emitter_region(_ps, _em, 0, GAME_W, GAME_H - 60, GAME_H, ps_shape_rectangle, ps_distr_linear); break;
        default:        part_emitter_region(_ps, _em, 0, GAME_W, 0, GAME_H - 120, ps_shape_rectangle, ps_distr_linear); break;
    }
    part_emitter_stream(_ps, _em, _pt, _rate);
}

function fx_burst(_x, _y, _type, _colour, _count) {
    if (!variable_global_exists("ps_front") || !part_system_exists(global.ps_front)) return;
    part_particles_create_colour(global.ps_front, _x, _y, _type, _colour, _count);
}

/// Golpe: chispas + gotas del color del slime
function fx_hit(_x, _y, _colour) {
    fx_burst(_x, _y, global.pt_spark, c_white, 10);
    fx_burst(_x, _y, global.pt_spark, _colour, 8);
    fx_burst(_x, _y, global.pt_splat, _colour, 14);
}

function fx_dust(_x, _y, _count) {
    fx_burst(_x, _y, global.pt_dust, c_white, _count);
}

function fx_shake(_amount) {
    global.shake = max(global.shake, _amount);
}

// ---------------------------------------------------------------------
//  Dibujo
// ---------------------------------------------------------------------

/// Dibuja un sprite con giro de tono (hue) y flash blanco
function fx_draw_tinted(_spr, _img, _x, _y, _xs, _ys, _hue, _flash, _alpha) {
    if (global.shader_ok && (_hue != 0 || _flash > 0)) {
        shader_set(sh_SlimeColor);
        shader_set_uniform_f(global.u_hue, _hue);
        shader_set_uniform_f(global.u_flash, clamp(_flash, 0, 1));
        draw_sprite_ext(_spr, _img, _x, _y, _xs, _ys, 0, c_white, _alpha);
        shader_reset();
    } else {
        draw_sprite_ext(_spr, _img, _x, _y, _xs, _ys, 0, c_white, _alpha);
    }
}

/// Texto grande con contorno (la fuente por defecto escalada se ve pixel-art)
function draw_text_outlined(_x, _y, _str, _scale, _colour, _outline, _alpha) {
    var _old_alpha = draw_get_alpha();
    draw_set_alpha(_alpha * _old_alpha);
    draw_set_colour(_outline);
    var _o = max(1, round(_scale * 1.2));
    for (var _dx = -1; _dx <= 1; _dx++) {
        for (var _dy = -1; _dy <= 1; _dy++) {
            if (_dx != 0 || _dy != 0) draw_text_transformed(_x + _dx * _o, _y + _dy * _o, _str, _scale, _scale, 0);
        }
    }
    draw_set_colour(_colour);
    draw_text_transformed(_x, _y, _str, _scale, _scale, 0);
    draw_set_alpha(_old_alpha);
    draw_set_colour(c_white);
}

/// Panel redondeado semitransparente
function draw_panel(_x1, _y1, _x2, _y2, _colour, _alpha) {
    var _old = draw_get_alpha();
    draw_set_alpha(_alpha * _old);
    draw_roundrect_colour_ext(_x1, _y1, _x2, _y2, 18, 18, _colour, merge_colour(_colour, c_black, 0.45), false);
    draw_set_alpha(0.5 * _old);
    draw_roundrect_colour_ext(_x1, _y1, _x2, _y2, 18, 18, c_white, c_white, true);
    draw_set_alpha(_old);
}

/// Barra con color, fondo y "rastro" del dano reciente
function draw_bar(_x, _y, _w, _h, _value, _trail, _colour) {
    draw_set_colour(make_colour_rgb(20, 14, 30));
    draw_rectangle(_x - 2, _y - 2, _x + _w + 2, _y + _h + 2, false);
    draw_set_colour(c_white);
    draw_rectangle(_x, _y, _x + _w * clamp(_trail, 0, 1), _y + _h, false);
    draw_rectangle_colour(_x, _y, _x + _w * clamp(_value, 0, 1), _y + _h,
        merge_colour(_colour, c_white, 0.35), merge_colour(_colour, c_white, 0.35), _colour, _colour, false);
    draw_set_colour(c_white);
}

// ---------------------------------------------------------------------
//  Audio
// ---------------------------------------------------------------------
function sfx(_snd, _pitch_var) {
    var _i = audio_play_sound(_snd, 1, false);
    audio_sound_pitch(_i, 1 + random_range(-_pitch_var, _pitch_var));
    return _i;
}

function music_play(_snd) {
    if (global.music_asset == _snd && global.music != -1 && audio_is_playing(global.music)) return;
    music_stop();
    global.music = audio_play_sound(_snd, 10, true);
    global.music_asset = _snd;
}

function music_stop() {
    if (global.music != -1) audio_stop_sound(global.music);
    global.music = -1;
    global.music_asset = -1;
}
