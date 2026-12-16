# 🫟 Slime Wars

> **A chaotic 2–4 player local arena fighting game built with GameMaker.**

<p align="center">
  <img src="docs/intro.gif" alt="Slime Wars intro: four slimes drop into the arena, clash, and the logo appears" width="720">
</p>

**Slime Wars** is a chaotic local multiplayer fighting game for **2 to 4 players** (keyboard, gamepads or CPU bots). Slimes shrink when they take hits and grow when they grab power-ups. Last slime standing wins the round.

Built with **GameMaker Studio 2**, the project focuses on responsive movement, collision detection, combat mechanics, and a fun arcade-style experience.

---

## 🎮 Gameplay

1. **Intro**: an animated cinematic plays the first time the game opens (any key skips it).
2. **Lobby**: each player joins with their device and picks one of 4 slimes. Press `TAB` to add CPU bots.
3. **Level select**: choose one of 5 arenas, or **Galactic Tour** to play all of them in order.
4. **Fight**: best of 3 rounds (first to 3 on Galactic Tour). The winner gets crowned on the victory screen.

### 🫟 Characters

| Slime | Style | Special |
|---|---|---|
| **EMBER** | Balanced | Strong fireballs |
| **FROST** | Fast | Shots freeze and slow enemies |
| **MOSS** | Heavy | 130 HP, brutal punches, huge knockback |
| **SPARK** | Agile | Triple jump, rapid fire, low HP |

### 🌌 Levels

| # | Level | Feature |
|---|---|---|
| 1 | Purple Planet | The original hand-made arena |
| 2 | Mushroom Forest | Mushroom-cap platforms, glowing spores |
| 3 | Bone Desert | Mesas, wooden platforms, sandstorm |
| 4 | Crystal Moon | Low gravity and a bottomless pit |
| 5 | Volcanic Core | Lava pit that burns and launches you |

### 🏆 Win Condition

- Each slime has health; its **size shows its health**: it shrinks with every hit.
- Falling into a pit or touching lava hurts too.
- Power-ups fall from the sky: they heal and make you grow.
- Last slime alive wins the round.

---

## ✨ Features

- 🕹️ **Local multiplayer for 2–4 players** (2 keyboards + gamepads)
- 🤖 **CPU bots** to fill empty slots
- 🫟 **4 characters** with different stats and abilities
- 🌌 **5 levels** with their own backgrounds, platforms and hazards
- 🎬 **Animated intro** cinematic
- ⚔️ Punches, projectiles, knockback, hit-stop and invulnerability frames
- ✨ Particles, screen shake, hit flash, squash & stretch, shadows
- ❤️ HUD with animated health bars and round counters
- 🔄 Rematch / main menu from the victory and pause screens

---

## 🎯 Controls

| Action | Keyboard 1 | Keyboard 2 | Gamepad |
|---|---|---|---|
| Move | `A` / `D` | `←` / `→` | Stick / D-pad |
| Jump (double jump) | `W` | `↑` | `A` |
| Drop through platform | `S` | `↓` | Down |
| Punch | `C` | `Num0` or `.` | `X` |
| Shoot | `V` | `Right Ctrl` or `-` | `B` / `Y` |
| Sprint | `Left Shift` | `Right Shift` | Triggers / bumpers |
| Join / ready | `C` | `Num0` | `A` |
| Start | `Space` | `Enter` | `Start` |

`TAB` adds a CPU player, `Backspace` removes one, `ESC` pauses, `F12` saves a screenshot, `Alt+Enter` toggles fullscreen.

---

## 🧩 Tech Stack

| Technology | Purpose |
|---|---|
| **GameMaker Studio 2** | Game engine |
| **GML** | Gameplay programming |
| **Aseprite** | Pixel-art and sprite creation |
| **Git** | Version control |
| **GitHub** | Repository and project hosting |
| **Freesound** | Sound effects |

---

## 🧠 Core Systems

### 🏃 Movement System

Handles player movement, jumping, gravity, and arena boundaries.

### ⚔️ Combat System

Manages attacks, hitboxes, hit detection, damage, and player interactions.

### ❤️ Health System

Tracks player health and determines when a player is defeated.

### ⚡ Power-Up System

Spawns power-ups around the arena to add variety and strategic choices during combat.

### 🧱 Collision System

Handles collisions between players, attacks, platforms, and the environment.

### 🏆 Round System

Controls player defeat, victory conditions, and restarting the arena for the next round.

---

## 🎨 Art & Audio

Slime Wars uses a simple pixel-art visual style designed around readable and responsive gameplay.

- 🎨 Custom sprites created with **Aseprite**
- ✨ Custom particle effects
- 🔊 Sound effects from **Freesound**
- 🫟 Original slime character design

---

## 🚀 How to Run

### Requirements

- **GameMaker Studio 2**
- A supported desktop environment
- **Git** *(optional)*

### Clone the Repository

```bash
git clone https://github.com/Wls-barr17/slime-wars-game.git
cd slime-wars-game 
```

### Open the Project

1. Open **GameMaker Studio 2**.
2. Select **Open Project**.
3. Open the `slime-wars-game` folder.
4. Select the `.yyp` project file.
5. Press **Run** to start the game.

---

## 📁 Project Structure

```text
slime-wars-game/
├── sprites/        # Character and environment sprites
├── sounds/         # Gameplay sound effects
├── objects/        # Game objects and entities
├── rooms/          # Game arenas and scenes
├── scripts/        # Config, input/AI, effects and level data
├── fonts/          # Game fonts
└── slime wars.yyp       # GameMaker project file
```

## 🛠️ Development

This project focuses on learning and implementing core **2D game development** concepts using GameMaker Studio 2.

- 🎮 GameMaker Studio 2
- 💻 GML programming
- 🏃 Player movement and physics
- 🧱 Collision detection
- ⚔️ Combat mechanics
- 💥 Hitbox and damage systems
- 🧠 Player state management
- 🕹️ Local multiplayer
- ⚡ Power-up mechanics
- 🎨 Pixel-art integration
- 🔊 Audio implementation

---

## 🗺️ Future Improvements

- [x] Add more playable characters
- [x] Add new arenas
- [ ] Add new attacks and abilities
- [ ] Expand the power-up system
- [ ] Add character-specific abilities
- [x] Add round-based scoring
- [ ] Add a settings menu
- [x] Improve visual effects and animations
- [x] Add background music
- [ ] Add additional game modes
- [ ] Add online multiplayer

---

## 📸 Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/lobby.png" alt="Choose your slime - 2 to 4 players, keyboard, gamepad or CPU"><br><sub><b>Choose your slime - 2 to 4 players, keyboard, gamepad or CPU</b></sub></td>
    <td width="50%"><img src="docs/screenshots/level-select.png" alt="Level select - 5 levels or the Galactic Tour"><br><sub><b>Level select - 5 levels or the Galactic Tour</b></sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/purple-planet.png" alt="1. Purple Planet"><br><sub><b>1. Purple Planet</b></sub></td>
    <td width="50%"><img src="docs/screenshots/mushroom-forest.png" alt="2. Mushroom Forest"><br><sub><b>2. Mushroom Forest</b></sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/bone-desert.png" alt="3. Bone Desert"><br><sub><b>3. Bone Desert</b></sub></td>
    <td width="50%"><img src="docs/screenshots/crystal-moon.png" alt="4. Crystal Moon - low gravity"><br><sub><b>4. Crystal Moon - low gravity</b></sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/volcanic-core.png" alt="5. Volcanic Core - mind the lava"><br><sub><b>5. Volcanic Core - mind the lava</b></sub></td>
    <td width="50%"><img src="docs/screenshots/round-win.png" alt="Round results"><br><sub><b>Round results</b></sub></td>
  </tr>
</table>

Captured in-game (1920×1080) during a match against 3 CPU players.

Press **`F12`** while playing to save your own screenshot. On Windows it goes to `%LOCALAPPDATA%\slime_wars\screenshots`.

---

## 👨‍💻 Author

**Wilson Barrera
  Gerson Chamorro
**

*Slime Wars* is a 2–4 player local arena fighting game developed with **GameMaker Studio 2**.

---

## 📄 License

Copyright © 2026 Wilson Barrera.

The source code is licensed under the **[Apache License 2.0](LICENSE)**.

Third-party assets, audio, and other external resources remain subject to their respective licenses and original creators.
