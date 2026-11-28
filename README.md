# Neo KL Runner

A Mario-style platformer set in Malaysia. Run, jump and stomp through levels themed on the states and Federal Territories, collect food, and beat a boss at the end of each level. Built with Godot 4.

Four levels are playable so far: Kuala Lumpur, Selangor, Negeri Sembilan and Malacca. The rest show as locked.

## Run the game

1. Download **Godot 4.7** (standard version, not .NET) from https://godotengine.org/download.
2. Clone this repo:
   ```
   git clone https://github.com/lyamlim97/xsolla-game.git
   ```
3. Start Godot, click **Import**, and choose the `project.godot` file in the cloned folder.
4. Press **F5** (or the Play button) to run.

You can also run it from a terminal, without opening the editor:

```
godot --path path/to/xsolla-game
```

## Controls

| Action | Keys |
|---|---|
| Move | Arrow keys or A / D |
| Jump (press again in the air to double jump) | Space, Up, W or Z |
| Run | Shift or X |
| Dash (unlocked at the first checkpoint) | C or K |
| Menu | Arrow keys to choose, Enter or Space to play, Esc to go back |

Touch controls appear automatically on touch screens.

## How to play

- Stomp enemies by landing on them from above. Touching them from the side hurts.
- Hit `?` blocks from below for food and power-ups: shield, speed and magnet.
- Reach the end of the level to fight the boss. Stomp it (or dash into it) to damage it. Each boss has its own attacks and a signature skill that shows a warning first, so move out of the marked area.
- Beating a boss opens the portal. Finishing a level unlocks the next one, and your progress is saved.

## Settings

Click the gear in the top right corner:

- **Volume** and **Mute**
- **God mode (no damage)**: handy for testing
- **Unlock all levels**: opens every level that has been built

## Project layout

- `scripts/main.gd`: game logic and drawing (everything is drawn in code)
- `scripts/levels.gd`: the data for each level (layout, theme, boss)
- `scripts/settings.gd`: the settings panel
- `tools/check_levels.gd`: checks that the difficulty rises from level to level

To run the level check:

```
godot --headless --path . -s tools/check_levels.gd
```
