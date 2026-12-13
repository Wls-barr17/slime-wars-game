// =====================================================================
//  scr_Levels - Los 5 niveles de Slime Wars
//
//  Cada nivel es un struct con:
//    solids  : [x, y, ancho, alto]  bloques solidos
//    oneways : [x, y, ancho]        plataformas que se atraviesan desde abajo
//    lava    : [x, y, ancho, alto]  zonas que queman
//    spawns  : 4 puntos [x, y] de aparicion
//  El nivel 1 usa el arte original de la sala Room1 (tiles);
//  los otros dibujan su fondo y plataformas por codigo.
// =====================================================================

function level_get(_i) {
    switch (_i) {
        case 0: return {
            name: "PLANETA PURPURA", subtitle: "Donde empezo la guerra",
            tiles: true, theme: 0, gravity: 1, ambient: "firefly",
            sky_top: make_colour_rgb(26, 16, 51), sky_bottom: make_colour_rgb(70, 38, 110),
            plat_top: make_colour_rgb(170, 90, 220), plat_body: make_colour_rgb(50, 30, 80), plat_dark: make_colour_rgb(25, 15, 40),
            solids: [
                [0, 608, 1280, 112],
                [132, 128, 184, 32], [708, 128, 184, 32],
                [324, 288, 376, 32], [836, 320, 184, 32],
                [1124, 416, 156, 32], [164, 448, 152, 32],
                [548, 512, 184, 96]
            ],
            oneways: [], lava: [],
            spawns: [[230, 400], [1200, 370], [420, 240], [930, 270]]
        };

        case 1: return {
            name: "BOSQUE HONGO", subtitle: "Esporas que brillan en la oscuridad",
            tiles: false, theme: 1, gravity: 1, ambient: "spore",
            sky_top: make_colour_rgb(8, 26, 36), sky_bottom: make_colour_rgb(30, 74, 60),
            plat_top: make_colour_rgb(120, 220, 110), plat_body: make_colour_rgb(58, 44, 52), plat_dark: make_colour_rgb(30, 22, 30),
            solids: [[0, 608, 1280, 112]],
            oneways: [[110, 470, 220], [950, 470, 220], [470, 360, 340], [200, 240, 180], [900, 240, 180], [560, 140, 160]],
            lava: [],
            spawns: [[200, 420], [1060, 420], [540, 300], [740, 300]]
        };

        case 2: return {
            name: "DESIERTO DE HUESOS", subtitle: "Aqui yacen los slimes de antes",
            tiles: false, theme: 2, gravity: 1, ambient: "sand",
            sky_top: make_colour_rgb(43, 22, 56), sky_bottom: make_colour_rgb(224, 112, 58),
            plat_top: make_colour_rgb(240, 190, 110), plat_body: make_colour_rgb(200, 140, 75), plat_dark: make_colour_rgb(130, 85, 45),
            solids: [[0, 608, 1280, 112], [0, 520, 230, 100], [1050, 520, 230, 100], [590, 500, 100, 120]],
            oneways: [[300, 440, 160], [820, 440, 160], [540, 320, 200], [130, 300, 150], [1000, 300, 150]],
            lava: [],
            spawns: [[110, 470], [1170, 470], [380, 390], [900, 390]]
        };

        case 3: return {
            name: "LUNA CRISTAL", subtitle: "Baja gravedad. Cuidado con el abismo",
            tiles: false, theme: 3, gravity: 0.7, ambient: "crystal",
            sky_top: make_colour_rgb(5, 6, 26), sky_bottom: make_colour_rgb(26, 42, 90),
            plat_top: make_colour_rgb(160, 220, 255), plat_body: make_colour_rgb(60, 64, 122), plat_dark: make_colour_rgb(30, 32, 70),
            solids: [[0, 608, 500, 112], [780, 608, 500, 112]],
            oneways: [[540, 540, 200], [230, 430, 170], [880, 430, 170], [540, 330, 200], [120, 250, 150], [1010, 250, 150], [560, 150, 160]],
            lava: [],
            spawns: [[150, 560], [1130, 560], [300, 380], [960, 380]]
        };

        case 4: return {
            name: "NUCLEO VOLCANICO", subtitle: "No toques la lava",
            tiles: false, theme: 4, gravity: 1, ambient: "ember",
            sky_top: make_colour_rgb(26, 5, 5), sky_bottom: make_colour_rgb(100, 22, 10),
            plat_top: make_colour_rgb(255, 110, 30), plat_body: make_colour_rgb(48, 30, 30), plat_dark: make_colour_rgb(20, 10, 10),
            solids: [[0, 608, 520, 112], [760, 608, 520, 112]],
            oneways: [[540, 500, 200], [300, 400, 160], [820, 400, 160], [560, 290, 160], [120, 280, 150], [1010, 280, 150]],
            lava: [[520, 630, 240, 90]],
            spawns: [[180, 560], [1100, 560], [380, 350], [900, 350]]
        };
    }
    return level_get(0);
}

/// Crea capas de dibujo del nivel (llamar al inicio de la sala de juego)
function level_setup_layers() {
    global.layer_bg    = layer_create(950, "LevelBG");
    global.layer_geo   = layer_create(350, "LevelGeo");
    global.layer_decor = layer_create(340, "LevelDecor");
    layer_script_begin(global.layer_bg, level_draw_background);
    layer_script_begin(global.layer_decor, level_draw_decor);
}

/// Muestra u oculta las capas de tiles/fondo hechas a mano en la sala
function level_set_room_art_visible(_vis) {
    var _layers = layer_get_all();
    for (var i = 0; i < array_length(_layers); i++) {
        var _l = _layers[i];
        var _els = layer_get_all_elements(_l);
        if (array_length(_els) == 0) continue;
        var _t = layer_get_element_type(_els[0]);
        if (_t == layerelementtype_tilemap || _t == layerelementtype_background || _t == layerelementtype_sprite) layer_set_visible(_l, _vis);
    }
}

/// Construye la geometria del nivel _i
function level_build(_i) {
    var L = level_get(_i);
    global.level_id   = _i;
    global.level_data = L;

    with (obj_PlatformPlaceholder) instance_destroy();   // incluye obj_Solid (hijo)
    with (obj_OneWay) instance_destroy();
    with (obj_Lava) instance_destroy();

    level_set_room_art_visible(L.tiles);

    var i, r, _o;
    for (i = 0; i < array_length(L.solids); i++) {
        r = L.solids[i];
        _o = instance_create_layer(r[0] + r[2] / 2, r[1] + r[3] / 2, global.layer_geo, obj_Solid);
        _o.image_xscale = r[2] / 32;
        _o.image_yscale = r[3] / 32;
    }
    for (i = 0; i < array_length(L.oneways); i++) {
        r = L.oneways[i];
        _o = instance_create_layer(r[0] + r[2] / 2, r[1] + 8, global.layer_geo, obj_OneWay);
        _o.image_xscale = r[2] / 32;
        _o.image_yscale = 16 / 32;
    }
    for (i = 0; i < array_length(L.lava); i++) {
        r = L.lava[i];
        _o = instance_create_layer(r[0] + r[2] / 2, r[1] + r[3] / 2, global.layer_geo, obj_Lava);
        _o.image_xscale = r[2] / 32;
        _o.image_yscale = r[3] / 32;
    }

    // Estrellas fijas del fondo (posiciones aleatorias pero estables)
    var _seed = random_get_seed();
    random_set_seed(1234 + _i);
    global.bg_stars = [];
    for (i = 0; i < 140; i++) {
        array_push(global.bg_stars, [irandom(GAME_W), irandom(GAME_H - 160), random_range(1, 2.6), random(360)]);
    }
    random_set_seed(_seed);

    fx_set_ambient(L.ambient);
}

// ---------------------------------------------------------------------
//  Dibujo del fondo (layer script, se ejecuta en cada evento de dibujo)
// ---------------------------------------------------------------------
function level_draw_background() {
    if (event_type != ev_draw || event_number != 0) return;
    var L = global.level_data;
    if (is_undefined(L) || L.tiles) return;

    var _t = current_time / 1000;
    var i, s;

    // Degradado del cielo (con margen por el temblor de camara)
    draw_rectangle_colour(-64, -64, GAME_W + 64, GAME_H + 64, L.sky_top, L.sky_top, L.sky_bottom, L.sky_bottom, false);

    switch (L.theme) {
        case 1: // ---------------- BOSQUE HONGO ----------------
            level_draw_stars(0.5);
            draw_sprite_ext(Planet, 0, 1010 - 104, 150 - 104, 1.3, 1.3, 0, make_colour_rgb(170, 255, 200), 0.55);
            gpu_set_blendmode(bm_add);
            draw_circle_colour(1010, 150, 190, make_colour_rgb(20, 60, 40), c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_sprite_ext(backgroundspace1, 0, -20 + sin(_t * 0.2) * 10, 300, 1.05, 1.2, 0, make_colour_rgb(20, 70, 60), 1);
            draw_sprite_ext(backgroundspace3, 0, -10 - sin(_t * 0.25) * 14, 380, 1.03, 1.1, 0, make_colour_rgb(12, 40, 38), 1);
            // Hongos gigantes al fondo
            for (i = 0; i < 6; i++) {
                var _hx = 60 + i * 240 + (i mod 2) * 60;
                var _hs = 2.2 + (i mod 3) * 0.6;
                draw_sprite_ext(spr_BigMushrooms, 0, _hx, 615 - 46 * _hs, _hs, _hs, sin(_t + i) * 1.5, make_colour_rgb(60, 110, 120), 0.55);
            }
            break;

        case 2: // ---------------- DESIERTO DE HUESOS ----------------
            level_draw_stars(0.25);
            // Sol con brillo
            gpu_set_blendmode(bm_add);
            draw_circle_colour(880, 330, 260, make_colour_rgb(90, 40, 10), c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_circle_colour(880, 330, 110, make_colour_rgb(255, 230, 160), make_colour_rgb(255, 140, 60), false);
            // Franjas del sol poniente
            draw_set_colour(L.sky_bottom);
            for (i = 0; i < 5; i++) draw_rectangle(760, 340 + i * 18, 1000, 340 + i * 18 + 4 + i, false);
            draw_set_colour(c_white);
            draw_sprite_ext(spr_BackgroundBonesFlat, 0, -10, 430, 3.3, 2.2, 0, make_colour_rgb(120, 60, 60), 1);
            draw_sprite_ext(spr_BackgroundBones, 0, -40 + sin(_t * 0.15) * 8, 470, 3.4, 2.0, 0, make_colour_rgb(180, 110, 80), 1);
            break;

        case 3: // ---------------- LUNA CRISTAL ----------------
            level_draw_stars(1);
            draw_sprite_ext(Planet, 0, 300 - 208, 230 - 208, 2.6, 2.6, 0, c_white, 0.9);
            draw_sprite_ext(Mane_Stor, 0, 1050, 120, 1.6, 1.6, 0, c_white, 1);
            draw_sprite_ext(Mane_liten, 0, 1160 + sin(_t * 0.3) * 30, 230, 1.2, 1.2, 0, c_white, 1);
            // Estrella fugaz cada ~6 segundos
            var _ph = (_t mod 6) / 6;
            if (_ph < 0.3) {
                var _k = _ph / 0.3;
                draw_sprite_ext(spr_shootingstar1, floor(_k * sprite_get_number(spr_shootingstar1)),
                    1300 - _k * 900, 40 + _k * 260, 1, 1, 0, c_white, 1 - _k);
            }
            draw_sprite_ext(backgroundspace3, 0, -10, 470, 1.03, 1.0, 0, make_colour_rgb(40, 50, 110), 1);
            break;

        case 4: // ---------------- NUCLEO VOLCANICO ----------------
            // Volcanes al fondo
            draw_set_colour(make_colour_rgb(40, 10, 10));
            draw_triangle(-100, 620, 260, 220, 620, 620, false);
            draw_triangle(700, 620, 1060, 180, 1420, 620, false);
            draw_set_colour(make_colour_rgb(255, 90, 20));
            draw_triangle(230, 232, 290, 232, 260, 220, false);
            draw_triangle(1030, 192, 1090, 192, 1060, 180, false);
            draw_set_colour(c_white);
            // Humo/brillo pulsante
            gpu_set_blendmode(bm_add);
            var _pulse = 0.6 + sin(_t * 2) * 0.2;
            draw_set_alpha(_pulse);
            draw_circle_colour(260, 220, 120, make_colour_rgb(120, 30, 0), c_black, false);
            draw_circle_colour(1060, 180, 120, make_colour_rgb(120, 30, 0), c_black, false);
            draw_rectangle_colour(-64, 520, GAME_W + 64, GAME_H + 64, c_black, c_black, make_colour_rgb(140, 40, 0), make_colour_rgb(140, 40, 0), false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
            draw_sprite_ext(spr_BackgroundBonesFlat, 0, -10, 470, 3.3, 1.8, 0, make_colour_rgb(70, 20, 20), 1);
            break;
    }
}

function level_draw_stars(_alpha) {
    var _t = current_time / 1000;
    draw_set_colour(c_white);
    for (var i = 0; i < array_length(global.bg_stars); i++) {
        var s = global.bg_stars[i];
        draw_set_alpha(_alpha * (0.4 + 0.6 * abs(sin(_t * 1.5 + s[3]))));
        draw_rectangle(s[0], s[1], s[0] + s[2], s[1] + s[2], false);
    }
    draw_set_alpha(1);
}

// ---------------------------------------------------------------------
//  Decoracion delante de las plataformas (detras de los slimes)
// ---------------------------------------------------------------------
function level_draw_decor() {
    if (event_type != ev_draw || event_number != 0) return;
    var L = global.level_data;
    if (is_undefined(L) || L.tiles) return;
    var _t = current_time / 1000;
    var i;

    switch (L.theme) {
        case 1: // flora alienigena en el suelo
            for (i = 0; i < 9; i++) {
                var _fx = 40 + i * 150;
                draw_sprite_ext(alienfloraall, 0, _fx, 608 - 128 * 0.7 + 4, 0.7, 0.7, sin(_t * 1.2 + i) * 3, c_white, 0.9);
            }
            break;
        case 2: // accesorios del desierto
            draw_sprite_ext(spr_DesertProps, 0, 300, 608 - 54 * 1.5, 1.5, 1.5, 0, c_white, 1);
            draw_sprite_ext(spr_DesertProps, 0, 820, 608 - 54 * 1.5, -1.5, 1.5, 0, c_white, 1);
            break;
        case 4: // vapor sobre la lava
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.25 + sin(_t * 3) * 0.1);
            draw_rectangle_colour(520, 560, 760, 640, c_black, c_black, make_colour_rgb(255, 80, 0), make_colour_rgb(255, 80, 0), false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
            break;
    }
}
