# The graphics

Everything is in SCREEN 2, a mode of the first MSX machines. Every picture comes from reading the bytes of the game or running it.

## The ship

![The ship](imagenes/nave.png)

Straight ahead, left, right, going down and going up: two sprites each, one per colour. And its shadow, in four sizes:

![The shadow](imagenes/sombra.png)

The explosion is three drawings of 32 by 32, four white sprites and four green ones:

![The ship's explosion](imagenes/explosion_nave.png)

## Two sprite tables

The MSX only draws four sprites per line. The game writes them starting from a different one each time, so they flicker instead of disappearing. It also keeps two lists: it writes to one while the other is on screen, and swaps them at the end of the turn (`interrupcion`, 0x7141). That is why you never see them half moved.

## The letters

![The letters](imagenes/letras.png)

## The title and the modes

| | |
|---|---|
| ![The logo](imagenes/logotipo.png) | ![Choosing the mode](imagenes/modos.png) |

## At the end

| | |
|---|---|
| ![The name](imagenes/nombre.png) | ![Game over](imagenes/game_over.png) |
