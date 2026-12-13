/// obj_StartButton - Create
music_play(Inicio);
fx_init();

// Intro animada la primera vez que se abre el juego
if (!global.intro_seen && !instance_exists(obj_Intro)) {
    instance_create_depth(0, 0, -1000, obj_Intro);
}
