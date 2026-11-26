# psj-projekt

A small briscola (mobile) game project made with the LÖVE game engine, currently in development. 

## Run

From this folder:

```bash
love .
```

The desktop window is resizable. On phones/tablets the game should fill the screen.
(There is no mobile build yet)

## Controls

- Mouse or touch: press the buttons.
- `Enter` / `Space`: start the game from the menu.
- `Esc`: go back from the game, or quit from the menu on desktop.

## Project layout

```text
main.lua                     LÖVE callbacks and the single draw pass
src/core/viewport.lua        Responsive virtual canvas, input mapping, anchors
src/core/scene_manager.lua   Scene switching
src/core/input.lua           Mouse/touch to pointer events
src/scenes/menu.lua          Menu with animated card
src/scenes/game.lua          Placeholder game scene
src/ui/card_image.lua        Loads and draws card images
src/ui/button.lua            Simple button
src/ui/theme.lua             Colours and fonts
assets/images/triestine/     Briscola card images
```
