/// obj_PowerUp - Step
if (global.hitstop > 0) exit;

// Cae despacio hasta posarse sobre una plataforma
if (!landed) {
    vsp = min(vsp + 0.12, 3);
    if (place_meeting(x, y + vsp, obj_PlatformPlaceholder) || (place_meeting(x, y + vsp, obj_OneWay) && !place_meeting(x, y, obj_OneWay))) {
        landed = true;
        vsp = 0;
        fx_dust(x, bbox_bottom, 4);
    }
    y += vsp;
}
if (y > room_height + 40 || place_meeting(x, y, obj_Lava)) { instance_destroy(); exit; }

bob += 4;
life -= 1;
if (life <= 0) {
    fx_burst(x, y, global.pt_star, c_aqua, 6);
    instance_destroy();
    exit;
}

// Recoger
var _s = instance_place(x, y, obj_Slime);
if (_s != noone) {
    with (_s) {
        hp = min(hp + other.heal, max_hp + 30);
        update_scale();
        unstick();
        flash = 0.8;
        squash_x = 0.7;
        squash_y = 1.4;
    }
    fx_burst(x, y, global.pt_star, c_aqua, 16);
    fx_burst(x, y, global.pt_ring, c_white, 2);
    sfx(LanzamientoAtack, 0.3);
    instance_destroy();
}
