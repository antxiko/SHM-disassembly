# The bosses

| Stage 2 | Stage 4 | Stage 6 |
|---|---|---|
| ![The first](imagenes/jefe_1.png) | ![The second](imagenes/jefe_2.png) | ![The third](imagenes/jefe_3.png) |

They rise from the horizon, row by row (`jefe_entra`, 0x61DC):

|   |   |   |
|---|---|---|
| ![The first comes in](imagenes/jefe_1_entra.gif) | ![The second comes in](imagenes/jefe_2_entra.gif) | ![The third comes in](imagenes/jefe_3_entra.gif) |

## How to hurt them

|   |   |   |
|---|---|---|
| ![Against the first](imagenes/jefe_1_lucha.gif) | ![Against the second](imagenes/jefe_2_lucha.gif) | ![Against the third](imagenes/jefe_3_lucha.gif) |

The centre of the boss opens and closes. The only shot that counts is one that **reaches the back through the centre while the mouth is open** (`choca_jefe`, 0x63B6). Height does not matter.

Shots take some 18 turns to get there, so you have to fire before it opens. That is what the **POWER** bar is for: in front of a boss it fills up by itself while you are not firing, and once full the button lets off **five shots in a row** (`disparos`, 0x5879). Any single shot empties it.

The three of them open in this order, eight turns per drawing; 0 is the open mouth:

| Boss | Order |
|---|---|
| first | 0 1 2 3 2 1 |
| second and third | 3 2 1 0 1 2 |

## When they are nearly done

|   |   |   |
|---|---|---|
| ![The first falls](imagenes/jefe_1_cae.gif) | ![The second falls](imagenes/jefe_2_cae.gif) | ![The third falls](imagenes/jefe_3_cae.gif) |

On the last quarter of the bar they turn red. As they fall they come apart: the drawing is wiped out in stripes, with fewer dots each time (`jefe_estalla`, 0x64BD).
