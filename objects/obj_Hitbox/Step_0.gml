/// obj_Hitbox - Step
if (global.hitstop > 0) exit;
if (!instance_exists(owner)) { instance_destroy(); exit; }

// Sigue al dueno
x = owner.x + dir * 34 * owner.scale;
y = owner.y;

// Cada slime solo puede recibir este golpe UNA vez
var _list = ds_list_create();
var _n = instance_place_list(x, y, obj_Slime, _list, false);
for (var i = 0; i < _n; i++) {
    var _t = _list[| i];
    if (_t == owner || _t.last_hitbox == id) continue;
    _t.last_hitbox = id;
    with (_t) take_damage(other.damage, other.dir, other.knock, "none");
}
ds_list_destroy(_list);

life -= 1;
if (life <= 0) instance_destroy();
