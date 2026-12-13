/// obj_Projectile - Step
if (global.hitstop > 0) exit;

x += dir * spd;
life -= 1;
image_xscale = dir;
if (life mod 2 == 0) fx_burst(x - dir * 8, y + random_range(-3, 3), global.pt_trail, colour, 1);

// Impact against a slime
var _t = instance_place(x, y, obj_Slime);
if (_t != noone && _t != owner) {
    var _knock = (effect == "heavy") ? 9 : 5;
    with (_t) take_damage(other.damage, other.dir, _knock, other.effect);
    fx_burst(x, y, global.pt_splat, colour, 10);
    instance_destroy();
    exit;
}

// Hit walls / out of the room
if (place_meeting(x, y, obj_PlatformPlaceholder) || life <= 0 || x < -40 || x > room_width + 40) {
    fx_burst(x, y, global.pt_splat, colour, 8);
    fx_burst(x, y, global.pt_spark, colour, 4);
    instance_destroy();
}
