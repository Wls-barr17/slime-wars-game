/// obj_StartButton - Step
fx_screenshot_check();
if (instance_exists(obj_Intro)) exit;
var hover = point_in_rectangle(mouse_x, mouse_y, bbox_left, bbox_top, bbox_right, bbox_bottom);
sprite_index = hover ? spr_StartButtonSelected : spr_StartButton;

if ((hover && mouse_check_button_pressed(mb_left)) || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
    global.rematch = false;
    room_goto(Room1);
}
