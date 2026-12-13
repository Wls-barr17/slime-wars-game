/// obj_PowerUpSpawner - Step
if (!instance_exists(obj_GameManager) || obj_GameManager.state != "fight") exit;
if (global.hitstop > 0) exit;

spawn_timer -= 1;
if (spawn_timer <= 0) {
    spawn_timer = irandom_range(420, 720);
    if (instance_number(obj_PowerUp) < 2) {
        instance_create_layer(random_range(80, room_width - 80), -30, "Instances", obj_PowerUp);
    }
}
