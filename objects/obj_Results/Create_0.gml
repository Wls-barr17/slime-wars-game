/// obj_Results - Create (room Room1End)
display_set_gui_size(GAME_W, GAME_H);
fx_room_start();
music_play(Inicio);
t = 0;

winner = global.match_winner;
valid = !is_undefined(global.slots) && winner >= 0 && !is_undefined(global.slots[winner]);

