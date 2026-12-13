// =====================================================================
//  scr_Config - Configuracion global de Slime Wars
//  El codigo de nivel superior de un script se ejecuta UNA vez al
//  arrancar el juego (GameMaker 2.3+), antes de la primera sala.
// =====================================================================

#macro GAME_W 1280
#macro GAME_H 720
#macro MAX_PLAYERS 4
#macro LEVEL_COUNT 5
#macro LEVEL_TOUR 5          // opcion extra del selector: jugar todos los niveles

// ---------------------------------------------------------------------
//  Estado global
// ---------------------------------------------------------------------
global.pause        = 0;
global.intro_seen   = false;
global.slots        = undefined;   // array de 4 jugadores (ver obj_GameManager)
global.rematch      = false;       // true = saltar el lobby y repetir partida
global.level_choice = 0;
global.level_id     = 0;
global.level_data   = undefined;
global.match_winner = -1;
global.hitstop      = 0;
global.shake        = 0;
global.music        = -1;
global.music_asset  = -1;
global.fx_ready     = false;

// Colores de identidad de cada jugador (P1..P4)
global.player_colors = [
    make_colour_rgb(255,  80,  80),
    make_colour_rgb( 70, 190, 255),
    make_colour_rgb(110, 230, 100),
    make_colour_rgb(255, 210,  60)
];

// ---------------------------------------------------------------------
//  Juegos de sprites. "facing" = hacia donde mira el dibujo original
//  (los slimes rojos miran a la derecha, los azules a la izquierda).
// ---------------------------------------------------------------------
global.sprite_sets = {
    red: {
        idle: spr_RedSlimeIdle,  run: spr_RedSlimeRun,  sprint: spr_RedSlimeSprint,
        jump_up: spr_RedSlimeJumpUp, jump_down: spr_RedSlimeJumpDown,
        hit: spr_RedSlimeHit, shoot: spr_RedSlimeShoot, ball: spr_RedSlimeBallR,
        facing: 1
    },
    blue: {
        idle: spr_BlueSlimeIdle, run: spr_BlueSlimeRun, sprint: spr_BlueSlimeSprint,
        jump_up: spr_BlueSlimeJumpUp, jump_down: spr_BlueSlimeJumpDown,
        hit: spr_BlueSlimeHit, shoot: spr_BlueSlimeShoot, ball: spr_BlueSlimeBallR,
        facing: -1
    }
};

// ---------------------------------------------------------------------
//  Los 4 personajes. "hue" gira el color del sprite con el shader
//  sh_SlimeColor (fraccion de vuelta: 0.14 = +50 grados).
//  shot_effect: "none" | "slow" (congela) | "heavy" (empuja mucho)
// ---------------------------------------------------------------------
global.characters = [
    {
        name: "BRASA", desc: "Equilibrado. Bolas de fuego que empujan fuerte.",
        sprites: "red", hue: 0, color: make_colour_rgb(240, 80, 60),
        max_hp: 100, walk: 5, sprint: 7.5, jump: 10, jumps: 2, weight: 1.0,
        punch_dmg: 16, punch_cd: 22, shot_dmg: 11, shot_speed: 9, shot_cd: 30,
        shot_effect: "none"
    },
    {
        name: "ESCARCHA", desc: "Rapida. Sus disparos congelan y frenan.",
        sprites: "blue", hue: 0, color: make_colour_rgb(90, 200, 255),
        max_hp: 95, walk: 5.3, sprint: 8, jump: 10, jumps: 2, weight: 0.9,
        punch_dmg: 14, punch_cd: 20, shot_dmg: 9, shot_speed: 12, shot_cd: 26,
        shot_effect: "slow"
    },
    {
        name: "MUSGO", desc: "Pesado. Golpes brutales y mucha vida.",
        sprites: "blue", hue: -0.17, color: make_colour_rgb(110, 220, 90),
        max_hp: 130, walk: 4.2, sprint: 6.3, jump: 9.6, jumps: 2, weight: 1.6,
        punch_dmg: 22, punch_cd: 30, shot_dmg: 12, shot_speed: 7.5, shot_cd: 40,
        shot_effect: "heavy"
    },
    {
        name: "CHISPA", desc: "Agil. Triple salto y disparo rapido.",
        sprites: "red", hue: 0.14, color: make_colour_rgb(255, 210, 60),
        max_hp: 80, walk: 6, sprint: 9, jump: 10.5, jumps: 3, weight: 0.8,
        punch_dmg: 12, punch_cd: 16, shot_dmg: 7, shot_speed: 12, shot_cd: 16,
        shot_effect: "none"
    }
];

// Utilidad: mueve un valor hacia un objetivo sin pasarse
function approach(_value, _target, _amount) {
    if (_value < _target) return min(_value + _amount, _target);
    return max(_value - _amount, _target);
}
