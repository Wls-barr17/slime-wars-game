/// obj_Intro - Step
t += 1;
flash = max(0, flash - 0.05);
shake *= 0.85;

// Skip the intro
if (!fading && t > 10 && input_any_pressed()) fading = true;
if (!fading && t > 1500) fading = true;
if (fading) {
    fade += 1 / 30;
    if (fade >= 1) {
        global.intro_seen = true;
        instance_destroy();
        exit;
    }
}

var _ground = 560;
var _clash = 620;   // moment of the clash

for (var i = 0; i < 4; i++) {
    var s = slimes[i];
    if (!s.active && t >= s.drop_at) { s.active = true; s.y = -80; s.vy = 4; }
    if (!s.active) continue;

    // Clash scene: everyone jumps to the centre
    if (t == 540) { s.vy = -11; s.vx = (GAME_W / 2 - s.x) / 80; s.landed = false; }
    if (t == _clash) {
        s.vx = (s.x < GAME_W / 2 ? -1 : 1) * random_range(6, 9);
        s.vy = -9;
        s.landed = false;
    }
    // Return to their spot for the logo
    if (t > 700 && s.landed) s.x = lerp(s.x, s.home, 0.06);

    if (!s.landed) {
        s.vy += 0.35;
        s.x += s.vx;
        s.y += s.vy;
        if (s.y >= _ground && s.vy > 0) {
            s.y = _ground;
            s.vy = 0;
            s.vx = 0;
            s.landed = true;
            s.sq = 0.6;
            shake = max(shake, 4);
            burst(s.x, _ground + 20, c_white, 8, 3);
        }
    } else if (t > 760) {
        // Happy little hops under the logo
        if ((t + i * 15) mod 60 == 0) { s.vy = -6; s.landed = false; }
    }
    s.sq = lerp(s.sq, 1, 0.15);
    s.label = (s.landed || s.label > 0) ? min(1, s.label + 0.08) : 0;
}

// Central clash
if (t == _clash) {
    flash = 1;
    shake = 18;
    for (var c = 0; c < 4; c++) burst(GAME_W / 2, _ground - 60, global.characters[c].color, 25, 12);
    burst(GAME_W / 2, _ground - 60, c_white, 30, 14);
    sfx(Golpesonido, 0);
}
if (t == 540) sfx(LanzamientoAtack, 0);

// Particles
for (var p = array_length(parts) - 1; p >= 0; p--) {
    var q = parts[p];
    q.x += q.vx;
    q.y += q.vy;
    q.vy += 0.2;
    q.life -= 1;
    if (q.life <= 0) array_delete(parts, p, 1);
}
