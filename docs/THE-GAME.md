# The game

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
