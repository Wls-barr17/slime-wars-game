/// obj_pause - Draw
// It used to use "pause" (a non-existent variable) and the game crashed.
if (global.pause == 1) {
    draw_set_alpha(0.7);
    draw_set_colour(c_black);
    draw_rectangle(-64, -64, room_width + 64, room_height + 64, false);
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_outlined(room_width / 2, room_height - 120, "ESC to resume", 2, c_white, c_black, 1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
