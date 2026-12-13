/// obj_Results - Step
t += 1;
// Colocar los botones abajo (en el Create aun no existian)
if (t == 1) {
    with (obj_RestartButton)  { x = 440; y = 650; }
    with (obj_MainMenuButton) { x = 840; y = 650; }
}
// Lluvia de confeti con los colores de los jugadores
if (t mod 3 == 0) {
    fx_burst(random(room_width), -10, global.pt_confetti, global.player_colors[irandom(3)], 2);
}
if (t == 20) sfx(LanzamientoAtack, 0);
