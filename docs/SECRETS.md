# Secrets and bugs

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
