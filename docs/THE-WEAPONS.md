# The weapons

![The weapon window](imagenes/ventana.gif)

ESC opens the window and stops the game. A is the shot and B the bomb; left and right change the weapon. You start with only the first ones, and each WEAPON item gives you one more of each kind. The window also opens by itself on reaching stages 3 and 5 and with each new round.

| | Weapon | Near to far | In use | Width | Goes through |
|---|---|---|---|---|---|
| A | NORMAL | ![NORMAL](imagenes/dibujo_normal.png) | ![NORMAL](imagenes/arma_normal.gif) | 16 | no |
| A | BEAM | ![BEAM](imagenes/dibujo_beam.png) | ![BEAM](imagenes/arma_beam.gif) | 17 | yes |
| A | LASER | ![LASER](imagenes/dibujo_laser.png) | ![LASER](imagenes/arma_laser.gif) | 19 | no |
| A | LASER2 | ![LASER2](imagenes/dibujo_laser2.png) | ![LASER2](imagenes/arma_laser2.gif) | 21 | yes |
| A | MEGA | ![MEGA](imagenes/dibujo_mega.png) | ![MEGA](imagenes/arma_mega.gif) | 23 | no |
| B | BOMB | ![BOMB](imagenes/dibujo_bomb.png) | ![BOMB](imagenes/arma_bomb.gif) | 16 | no |
| B | BOMB2 | ![BOMB2](imagenes/dibujo_bomb2.png) | ![BOMB2](imagenes/arma_bomb2.gif) | 17 | yes |
| B | BOMBZ | ![BOMBZ](imagenes/dibujo_bombz.png) | ![BOMBZ](imagenes/arma_bombz.gif) | 19 | no |
| B | BOMBES | ![BOMBES](imagenes/dibujo_bombes.png) | ![BOMBES](imagenes/arma_bombes.gif) | 21 | yes |
| B | BOMBER | ![BOMBER](imagenes/dibujo_bomber.png) | ![BOMBER](imagenes/arma_bomber.gif) | 23 | no |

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
