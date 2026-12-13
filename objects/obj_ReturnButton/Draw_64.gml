/// obj_ReturnButton - Draw GUI
// Panel con los controles actualizados (la imagen antigua estaba desfasada)
fx_init();
display_set_gui_size(1366, 768);
draw_panel(80, 60, 1060, 700, make_colour_rgb(30, 18, 50), 0.95);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_outlined(570, 110, "CONTROLES", 4, c_white, make_colour_rgb(80, 30, 120), 1);

var _cols = [
    ["TECLADO 1", "A / D", "W", "S", "C", "V", "Shift izq.", "C", "Espacio"],
    ["TECLADO 2", "Flechas", "Arriba", "Abajo", "Num0  o  .", "Ctrl der.  o  -", "Shift der.", "Num0", "Enter"],
    ["MANDO", "Stick / Cruceta", "A", "Abajo", "X", "B  o  Y", "Gatillos", "A", "Start"]
];
var _rows = ["", "Mover", "Saltar (x2)", "Bajar plataforma", "Golpe", "Disparo", "Correr", "Unirse / Listo", "Empezar"];

draw_set_halign(fa_left);
for (var r = 0; r < array_length(_rows); r++) {
    var _y = 180 + r * 48;
    draw_text_outlined(120, _y, _rows[r], 1.5, c_ltgray, c_black, 1);
    for (var c = 0; c < 3; c++) {
        var _col = (r == 0) ? global.player_colors[c] : c_white;
        draw_text_outlined(420 + c * 220, _y, _cols[c][r], (r == 0) ? 1.8 : 1.4, _col, c_black, 1);
    }
}
draw_text_outlined(120, 640, "TAB anade un jugador CPU  -  ESC pausa  -  Los power-ups curan y hacen crecer", 1.3, make_colour_rgb(255, 220, 140), c_black, 1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
