/// obj_Results - Step
fx_screenshot_check();
t += 1;
// Place the buttons at the bottom (they did not exist yet in Create)
if (t == 1) {
    with (obj_RestartButton)  { x = 440; y = 650; }
    with (obj_MainMenuButton) { x = 840; y = 650; }
}
// Confetti rain in the players' colours
if (t mod 3 == 0) {
    fx_burst(random(room_width), -10, global.pt_confetti, global.player_colors[irandom(3)], 2);
}
if (t == 20) sfx(LanzamientoAtack, 0);
