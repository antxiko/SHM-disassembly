"""La prosa de la web en ingles."""
EN = {}
EN["THE-GAME"] = """# The game

[![The title](imagenes/titulo.png)](imagenes/titulo.png)

SHM is a shooter seen from behind: the ship flies into the screen, over a chequered ground, and the enemies come out of the horizon and grow as they get closer. Namcot made it in 1989 and it came on its Disk NG 2 floppy.

![Playing](imagenes/fase_1.gif)

There are six stages, with a boss at the end of the second, fourth and sixth. After the sixth it is back to the first, harder. **It has no ending.**

## Controls

![The two modes](imagenes/modos.gif)

You start by choosing which way the ship moves: in MODE 1, up goes up; in MODE 2, up goes down, like the stick of a plane.

| | Keyboard | Joystick |
|---|---|---|
| move | cursor keys | directions |
| fire | space bar or X | button 1 |
| bombs | Z | button 2 |
| weapon window | ESC | - |

**You have to hammer the button.** Held down, it only fires once every 64 turns of the game loop (`disparos`, 0x5879).

## The shield

![A hit](imagenes/escudo.gif)

The SHILED bar -spelt like that- has 16 points and every hit takes four. The ship takes four hits; the next one brings it down (`choca_nave`, 0x5E76).

![The ship goes down](imagenes/caida.gif)

When an enemy is close and straight ahead, the panel warns with ALART.

## Scoring

You start with three lives. There is another at 20,000 points, and then one every 50,000.

Losing the last one brings GAME OVER. If the score is among the best five you write your name: left and right change the letter, fire accepts it and the bomb button deletes. CONTINUE carries on in the same stage, with three lives but with the score and the weapons you started with (`continua`, 0x512E).

![From the end to the best five](imagenes/final.gif)

## The demo is your last game

![The demo](imagenes/demo.gif)

While you play, the program writes down the controls of every turn, up to 4,096. The demo on the title screen **plays that recording back** (`lee_grabacion`, 0x733F). When the game has just been loaded there is nothing recorded, and the ship stays still. XVM does the same.

![The best five](imagenes/mejores.png)
"""

EN["THE-STAGES"] = """# The stages

Each stage is a list of orders: bring out this enemy at this height, move the horizon, call the boss. Here are all six in full, start to finish and left to right, with each enemy at its height and in the colour it has in that stage. The red line is the boss.

{{FASES}}

## The ground

The ground does not move: **it changes colour**. The squares are always drawn in the same place, and the program shares out the two colours in three ways, one after another (`suelo`, 0x5FFF). Each one shifts the bands a little, and you seem to be moving forward.

## The horizon

The trees, towers and castles do move, one square at a time. They are born in the centre, open out to both sides and grow in three jumps (`horizonte_todo`, 0x61A1).

Each stage has four sets of figures, and the script decides when to change from one to another: in the first, for instance, a red wall comes after the trees.

## The rounds

With every round of the six stages the bosses take more: one hit in two counts in the first round, one in four in the second and one in eight from the third on. The stages are the same.
"""

EN["THE-ENEMIES"] = """# The enemies

Every enemy has its place in space: height, side and distance. `proyecta` (0x5AD9) turns it into a point on the screen and picks one of its four drawings by how far away it is. The shadow is worked out the same way, with height zero.

They all come from the back. The distance is split into four stretches, and nearly every routine does something different in each. The points are what you get for shooting it down.

{{ENEMIGOS}}

## The shots

| Drawing | Types | Whose |
|---|---|---|
| ![Shot](imagenes/tipo_06.png) | 6 | nearly every enemy: they let one go at two fixed distances (`dispara_si`, 0x862E) |
| ![Ball](imagenes/tipo_20.png) | 28 | the ones that go along the ground, types 7 and 17 |
| ![Ball](imagenes/tipo_22.png) | 20, 22 and 24 | the bosses |
| ![Box](imagenes/tipo_12.png) | 12 | the third boss |

Enemy shots cannot be shot down, but **yours are used up on them**.

## The explosion

![The explosion](imagenes/explosion.png)

One row per size, from near to far, and four steps.
"""

EN["THE-BOSSES"] = """# The bosses

| Stage 2 | Stage 4 | Stage 6 |
|---|---|---|
| ![The first](imagenes/jefe_1.png) | ![The second](imagenes/jefe_2.png) | ![The third](imagenes/jefe_3.png) |

They rise from the horizon, row by row (`jefe_entra`, 0x61DC):

![The first comes in](imagenes/jefe_1_entra.gif) ![The second comes in](imagenes/jefe_2_entra.gif) ![The third comes in](imagenes/jefe_3_entra.gif)

## How to hurt them

![Against the first](imagenes/jefe_1_lucha.gif) ![Against the second](imagenes/jefe_2_lucha.gif) ![Against the third](imagenes/jefe_3_lucha.gif)

The centre of the boss opens and closes. The only shot that counts is one that **reaches the back through the centre while the mouth is open** (`choca_jefe`, 0x63B6). Height does not matter.

Shots take some 18 turns to get there, so you have to fire before it opens. That is what the **POWER** bar is for: in front of a boss it fills up by itself while you are not firing, and once full the button lets off **five shots in a row** (`disparos`, 0x5879). Any single shot empties it.

The three of them open in this order, eight turns per drawing; 0 is the open mouth:

| Boss | Order |
|---|---|
| first | 0 1 2 3 2 1 |
| second and third | 3 2 1 0 1 2 |

## When they are nearly done

![The first falls](imagenes/jefe_1_cae.gif) ![The second falls](imagenes/jefe_2_cae.gif) ![The third falls](imagenes/jefe_3_cae.gif)

On the last quarter of the bar they turn red. As they fall they come apart: the drawing is wiped out in stripes, with fewer dots each time (`jefe_estalla`, 0x64BD).
"""

EN["THE-WEAPONS"] = """# The weapons

![The weapon window](imagenes/ventana.gif)

ESC opens the window and stops the game. A is the shot and B the bomb; left and right change the weapon. You start with only the first ones, and each WEAPON item gives you one more of each kind. The window also opens by itself on reaching stages 3 and 5 and with each new round.

{{ARMAS}}

The width is how far off a shot can be, in dots to each side, when the enemy is near. The ones that go through are not used up: they carry on and hit the next one.

Bombs fall towards the ground as they go, and never reach the back.

## The items

![Their drawings](imagenes/objeto.png)

One comes out every 15 enemies shot down, right in front of the ship. They all look the same; the panel says which one it is when it gets close.

**Which one you get is a roulette**: the program counts the turns of the game loop in fives and gives whichever is up at the moment of the fifteenth (`sale_objeto`, 0x6712).

| | Name | What it does |
|---|---|---|
| ![DEAD](imagenes/objeto_1.gif) | DEAD | brings down every enemy around, and gives their points |
| ![SPEED](imagenes/objeto_2.gif) | SPEED | a faster ship, up to five levels; lost when you go down |
| ![WEAPON](imagenes/objeto_3.gif) | WEAPON | one more weapon of each kind, up to five |
| ![SHILED](imagenes/objeto_4.gif) | SHILED | four shield points: one hit |
| ![1 UP](imagenes/objeto_5.gif) | 1 UP | another life |
"""

EN["THE-GRAPHICS"] = """# The graphics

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
"""

EN["THE-SOUND"] = """# The sound

Seven tunes and eight effects, on the three channels of the PSG. They come from running the game's own engine.

## The tunes

{{MUSICAS}}

The ones that start again are recorded twice, with a fade-out.

## The effects

{{EFECTOS}}

An effect takes from the music the channels it needs, and gives them back when it ends. While one is playing, only itself or another with a lower number can interrupt it.

The engine is the same as XVM's (`motor`, 0x73D4).
"""

EN["THE-TEXTS"] = """# The texts

It is all in English, with a couple of misspellings:

{{TEXTOS}}

The best scores you start with are five "NAMCOT", with 500,000, 400,000, 300,000, 200,000 and 100,000 points.
"""

EN["SECRETS"] = """# Secrets and bugs

## A switch for not dying

`choca_nave` (0x5E76) begins by looking at a byte of the program itself, 0x41CC. It is 0. With a **1**, the routine goes back without checking anything and nothing can hit the ship. No part of the game changes it: it is a switch left by whoever programmed it. The stage videos on this website were made with it.

## Opening the window makes the weapon better

At the start of each life, shots reach 14 dots to each side. When the weapon window closes, the program writes down the reach of the chosen weapon again, and that of NORMAL is **16** (`armas_elegidas`, 0x565A). So opening it and closing it with ESC, without touching anything, gives you a slightly wider shot. The same goes for the bomb.

## Free hits on the boss

`choca_jefe` (0x63B6) goes through the five shots in a loop. When one of them hits and the bar has to go down, drawing the bar spoils the loop's count. The program goes on looking for shots far beyond the five, through the rest of memory, and sometimes finds bytes that look like one: hits that nobody fired.

In a whole fight with each boss, out of the thirty hits it took, five, three and six came from there.

## Enemies never used

![The enemy that never comes out](imagenes/tipo_19.png)

Type 19 has a drawing, points and a routine, but **it is in no stage** and nobody lets it out. Types 10, 14, 21 and 23 never come out either, but others use their drawings. Type 14 would not even move: its routine is a single instruction, the one to go back (`enemigo_quieto`, 0x8388).

Sound effects 2, 4 and 6 are not used either.

## Misspellings

ALART for ALERT, and SHILED for SHIELD, both on the panel and on the item.

## Leftovers of a PC

The game ends at 0xC12B, halfway through a sector of the disk. What follows, up to 0xC7FF, is **code from a PC program**, with its calls to MS-DOS. It is loaded into the MSX's memory along with the game and nobody uses it.
"""

EN["UNDER-THE-HOOD"] = """# Under the hood

- Code: %CODIGO% bytes. Data: %DATOS%. Unexplained: 0.
- %INSTRUCCIONES% instructions, %COMENTARIOS% commented (%DENSIDAD%%), %RUTINAS% routines and labels.
- 34,816 bytes, sha1 `4bd4d2aa811c89270aee64d01b9337de5579ba00`.

## Where it comes from

On Disk NG 2 the game takes up sectors 1152 to 1219, and it runs in the MSX's memory, from 0x4000 on. **It does not fit in a 32 KB cartridge**: the script of the sixth stage, with the third boss, goes on past 0xBFFF.

The 64 KB ROM going around is a wrapper: a loader, the 32 KB, the part that follows and padding. `tools/saca_juego.py` gets the same bytes from the disk or from that ROM.

| Addresses | What is there |
|---|---|
| 0x4000 - 0x7CF0 | the program and, from 0x73B7, the sound engine |
| 0x7CF1 - 0x8107 | tunes and effects |
| 0x8108 - 0x8664 | the 29 types of enemy and their routines |
| 0x8665 - 0xB504 | drawings |
| 0xB505 - 0xC12B | the scripts of the six stages |
| 0xC12C - 0xC7FF | leftovers of a PC program |
| 0xC800 - 0xEE35 | variables, unpacked drawings and the demo recording |

## One turn

The game does not wait for the screen: it goes round as fast as it can, some 22 times a second (`bucle_vuelta`, 0x5054). The more enemies there are, the slower everything goes. Each turn it moves the ship, the ground, the script, the boss, the enemies and the shots, and swaps the sprite table.

The interrupt (`interrupcion`, 0x7141) only swaps the table and plays the sound. It goes straight back to the game, without going through the rest of the BIOS one.

## An object's record

Enemies, shots and items have the same 17-byte record: eight for enemies, five for shots and one for the item. `enemigos` (0x5B50) copies each one to 0xCD02, works there and puts it back.

| Byte | What it is |
|---|---|
| 0 | type; 0 free, 0xFF exploding |
| 1 | animation frame |
| 2, 5 and 7 | height, side and distance |
| 3, 4 and 6 | line, line of the shadow and column on the screen |
| 8 and 9 | sprite shape and colour |
| 10 and 11 | speed and its count |
| 13 | size, from 0 near to 3 far |
| 14 | weapon, or where it came from |
| 15 | reach |

## A stage's script

`guion` (0x67DC) reads one step every ten frames:

| Bytes | What they do |
|---|---|
| 1 to 4, type, height and side | an enemy comes out; with 1, height and side are counted from the ship |
| 5 onwards | moves the horizon with figure N - 5 |
| 0xFE, n, v | moves the horizon n steps |
| 0xFF, n | boss n |
| 0 | the next stage |

## Rebuilding it

```
python3 tools/saca_juego.py disco.dsk   # leaves shm.rom
make verify     # reassembles it and compares byte by byte
make sanity     # not one byte unexplained
make test       # the tests
make imagenes gif musica web
```

The emulator is `tools/maquina.c`, and the one playing in the videos, `piloto`, in `tools/piloto.py`.
"""
