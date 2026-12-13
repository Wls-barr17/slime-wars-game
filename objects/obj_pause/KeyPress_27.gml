/// obj_pause - Escape
if (!global.pause) {
    // In the match menus ESC does not pause
    if (instance_exists(obj_GameManager)) {
        var _st = obj_GameManager.state;
        if (_st == "levelselect") exit;     // the GameManager goes back to the lobby
        if (_st == "lobby") {
            global.rematch = false;
            room_goto(RoomStart);
            exit;
        }
    }
    global.pause = 1;
    fx_pause(true);
    instance_deactivate_all(true);
    instance_activate_object(obj_Paused);
    instance_activate_object(obj_RestartButton);
    instance_activate_object(obj_MainMenuButton);
} else {
    global.pause = 0;
    fx_pause(false);
    instance_activate_all();
    instance_deactivate_object(obj_Paused);
    instance_deactivate_object(obj_RestartButton);
    instance_deactivate_object(obj_MainMenuButton);
}
