/// obj_Intro - Create
// Opening cutscene (flash-game style): short story,
// the 4 slimes drop onto the stage, clash, and the logo appears.
// Any key / click / button skips it.
fx_init();
display_set_gui_size(GAME_W, GAME_H);

t = 0;
fading = false;
fade = 0;
flash = 0;
shake = 0;
parts = [];

// Background stars
stars = [];
for (var i = 0; i < 160; i++) array_push(stars, [random(GAME_W), random(GAME_H), random_range(1, 3), random(360)]);

// The 4 main slimes
slimes = [];
for (var j = 0; j < 4; j++) {
    array_push(slimes, {
        ch: j, x: 280 + j * 240, home: 280 + j * 240, y: -100, vy: 0, vx: 0,
        drop_at: 230 + j * 40, active: false, landed: false, sq: 1, label: 0
    });
}

/// Particle burst (screen coordinates)
burst = function(_x, _y, _col, _n, _spd) {
    for (var k = 0; k < _n; k++) {
        var _a = random(360);
        var _v = random_range(_spd * 0.3, _spd);
        array_push(parts, { x: _x, y: _y, vx: lengthdir_x(_v, _a), vy: lengthdir_y(_v, _a) - 2,
                            life: irandom_range(30, 60), col: _col, size: random_range(2, 6) });
    }
};

/// Text with typewriter effect
typewriter = function(_str, _start, _x, _y, _scale, _col) {
    var _n = clamp(floor((t - _start) / 2), 0, string_length(_str));
    if (_n <= 0) return;
    draw_text_outlined(_x, _y, string_copy(_str, 1, _n), _scale, _col, c_black, 1);
};
