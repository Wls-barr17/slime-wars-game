/// obj_ReturnButton - Draw GUI
// Panel with the updated controls (the old image was out of date)
fx_init();
display_set_gui_size(1366, 768);
draw_panel(80, 60, 1060, 700, make_colour_rgb(30, 18, 50), 0.95);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_outlined(570, 110, "CONTROLS", 4, c_white, make_colour_rgb(80, 30, 120), 1);

var _cols = [
    ["KEYBOARD 1", "A / D", "W", "S", "C", "V", "Left Shift", "C", "Space"],
    ["KEYBOARD 2", "Arrows", "Up", "Down", "Num0  or  .", "Right Ctrl  or  -", "Right Shift", "Num0", "Enter"],
    ["GAMEPAD", "Stick / D-pad", "A", "Down", "X", "B  or  Y", "Triggers", "A", "Start"]
];
var _rows = ["", "Move", "Jump (x2)", "Drop through", "Punch", "Shoot", "Sprint", "Join / Ready", "Start"];

draw_set_halign(fa_left);
for (var r = 0; r < array_length(_rows); r++) {
    var _y = 180 + r * 48;
    draw_text_outlined(120, _y, _rows[r], 1.5, c_ltgray, c_black, 1);
    for (var c = 0; c < 3; c++) {
        var _col = (r == 0) ? global.player_colors[c] : c_white;
        draw_text_outlined(420 + c * 220, _y, _cols[c][r], (r == 0) ? 1.8 : 1.4, _col, c_black, 1);
    }
}
draw_text_outlined(120, 640, "TAB adds a CPU player  -  ESC pause  -  Power-ups heal you and make you grow", 1.3, make_colour_rgb(255, 220, 140), c_black, 1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
