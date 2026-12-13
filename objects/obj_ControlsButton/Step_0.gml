/// obj_ControlsButton - Step
if (instance_exists(obj_Intro)) exit;
var hover = point_in_rectangle(mouse_x, mouse_y, bbox_left, bbox_top, bbox_right, bbox_bottom);
sprite_index = hover ? spr_ControlsButtonSelected : spr_ControlsButton;

if (hover && mouse_check_button_pressed(mb_left)) {
    room_goto(RoomControls);
}
