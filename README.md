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
main.lua                                    LÖVE callbacks and the single draw pass
src/core/viewport.lua                       Responsive virtual canvas, input mapping, anchors
src/core/scene_manager.lua                  Scene switching
src/core/input.lua                          Mouse/touch to pointer events
src/core/codec.lua                          Tiny serializer for LAN messages
src/net/lan.lua                             ENet wrapper (host/join/poll/send)
src/scenes/menu.lua                         Menu (Play/Host/Join + IP/port inputs)
src/ui/card_image.lua                       Loads and draws card images
src/ui/button.lua                           Simple button
src/ui/theme.lua                            Colours and fonts
src/games/briscola/game_scene.lua           Briscola table scene (renders a controller view)
src/games/briscola/session.lua              Authoritative game state and rules application
src/games/briscola/rules.lua                Briscola rules (trick winner, points)
src/games/briscola/deck.lua                 Deck build/shuffle/draw
src/games/briscola/card.lua                 Card helpers
src/games/briscola/bots/random.lua          Simple random bot
src/games/briscola/controller_local.lua     Local play-vs-bot controller
src/games/briscola/lan_host.lua             LAN host controller (authoritative)
src/games/briscola/lan_client.lua           LAN client controller (sends intents, renders snapshots)
assets/images/triestine/                    Briscola card images
```

Briscola-specific code lives under `src/games/briscola/` so other game modes can be added later under `src/games/`.

## LAN (1v1)

- Uses LÖVE-bundled `enet` for reliable messages.
- No game discovery yet, manual IP address and port number required to join.
- Host is authoritative.
