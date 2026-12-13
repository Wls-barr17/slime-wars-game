/// obj_StartButton - Create
music_play(Inicio);
fx_init();

// Animated intro the first time the game is opened
if (!global.intro_seen && !instance_exists(obj_Intro)) {
    instance_create_depth(0, 0, -1000, obj_Intro);
}
