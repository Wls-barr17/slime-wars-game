// =====================================================================
//  scr_Config - Global configuration for Slime Wars
//  A script's top-level code runs ONCE when the game
//  starts (GameMaker 2.3+), before the first room.
// =====================================================================

#macro GAME_W 1280
#macro GAME_H 720
#macro MAX_PLAYERS 4
#macro LEVEL_COUNT 5
#macro LEVEL_TOUR 5          // extra selector option: play every level

// ---------------------------------------------------------------------
//  Global state
// ---------------------------------------------------------------------
global.pause        = 0;
global.intro_seen   = false;
global.slots        = undefined;   // array of 4 players (see obj_GameManager)
global.rematch      = false;       // true = skip the lobby and replay the match
global.level_choice = 0;
global.level_id     = 0;
global.level_data   = undefined;
global.match_winner = -1;
global.hitstop      = 0;
global.shake        = 0;
global.music        = -1;
global.music_asset  = -1;
global.fx_ready     = false;

// Identity colour of each player (P1..P4)
global.player_colors = [
    make_colour_rgb(255,  80,  80),
    make_colour_rgb( 70, 190, 255),
    make_colour_rgb(110, 230, 100),
    make_colour_rgb(255, 210,  60)
];

// ---------------------------------------------------------------------
//  Sprite sets. "facing" = which way the original drawing faces
//  (red slimes face right, blue ones face left).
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
    },
    // Recoloured copies of the blue (MOSS) and red (SPARK) sprites
    moss: {
        idle: spr_MossSlimeIdle, run: spr_MossSlimeRun, sprint: spr_MossSlimeSprint,
        jump_up: spr_MossSlimeJumpUp, jump_down: spr_MossSlimeJumpDown,
        hit: spr_MossSlimeHit, shoot: spr_MossSlimeShoot, ball: spr_MossSlimeBallR,
        facing: -1
    },
    spark: {
        idle: spr_SparkSlimeIdle, run: spr_SparkSlimeRun, sprint: spr_SparkSlimeSprint,
        jump_up: spr_SparkSlimeJumpUp, jump_down: spr_SparkSlimeJumpDown,
        hit: spr_SparkSlimeHit, shoot: spr_SparkSlimeShoot, ball: spr_SparkSlimeBallR,
        facing: 1
    }
};

// ---------------------------------------------------------------------
//  The 4 characters. Each one uses its own sprite set (see above).
//  "hue" is kept at 0: colours are baked into the sprites (no shaders).
//  shot_effect: "none" | "slow" (freezes) | "heavy" (big knockback)
// ---------------------------------------------------------------------
global.characters = [
    {
        name: "EMBER", desc: "Balanced. Fireballs with strong knockback.",
        sprites: "red", hue: 0, color: make_colour_rgb(240, 80, 60),
        max_hp: 100, walk: 5, sprint: 7.5, jump: 10, jumps: 2, weight: 1.0,
        punch_dmg: 16, punch_cd: 22, shot_dmg: 11, shot_speed: 9, shot_cd: 30,
        shot_effect: "none"
    },
    {
        name: "FROST", desc: "Fast. Shots that freeze and slow foes.",
        sprites: "blue", hue: 0, color: make_colour_rgb(90, 200, 255),
        max_hp: 95, walk: 5.3, sprint: 8, jump: 10, jumps: 2, weight: 0.9,
        punch_dmg: 14, punch_cd: 20, shot_dmg: 9, shot_speed: 12, shot_cd: 26,
        shot_effect: "slow"
    },
    {
        name: "MOSS", desc: "Heavy. Brutal punches and lots of HP.",
        sprites: "moss", hue: 0, color: make_colour_rgb(110, 220, 90),
        max_hp: 130, walk: 4.2, sprint: 6.3, jump: 9.6, jumps: 2, weight: 1.6,
        punch_dmg: 22, punch_cd: 30, shot_dmg: 12, shot_speed: 7.5, shot_cd: 40,
        shot_effect: "heavy"
    },
    {
        name: "SPARK", desc: "Agile. Triple jump and rapid fire.",
        sprites: "spark", hue: 0, color: make_colour_rgb(255, 210, 60),
        max_hp: 80, walk: 6, sprint: 9, jump: 10.5, jumps: 3, weight: 0.8,
        punch_dmg: 12, punch_cd: 16, shot_dmg: 7, shot_speed: 12, shot_cd: 16,
        shot_effect: "none"
    }
];

// Utility: moves a value towards a target without overshooting
function approach(_value, _target, _amount) {
    if (_value < _target) return min(_value + _amount, _target);
    return max(_value - _amount, _target);
}
