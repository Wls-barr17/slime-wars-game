/// obj_RestartButton - Step
// Revancha: mismos jugadores y mismo nivel
var hover = point_in_rectangle(mouse_x, mouse_y, bbox_left, bbox_top, bbox_right, bbox_bottom);
sprite_index = hover ? spr_RestartButtonSelected : spr_RestartButton;

if (hover && mouse_check_button_pressed(mb_left)) {
    global.pause = 0;
    global.rematch = true;
    instance_activate_all();
    room_goto(Room1);
}
