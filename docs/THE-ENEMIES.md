# The enemies

Every enemy has its place in space: height, side and distance. `proyecta` (0x5AD9) turns it into a point on the screen and picks one of its four drawings by how far away it is. The shadow is worked out the same way, with height zero.

They all come from the back. The distance is split into four stretches, and nearly every routine does something different in each. The points are what you get for shooting it down.

| Type | Near to far | On the move | What it does | Stages | Points |
|---|---|---|---|---|---|
| 1 | ![1](imagenes/tipo_01.png) | ![1](imagenes/enemigo_01.gif) | The ball. Straight and very fast | 1, 2, 3, 4, 5, 6 | 200 |
| 2 | ![2](imagenes/tipo_02.png) | ![2](imagenes/enemigo_02.gif) | Flies in a square and fires | 1, 2, 3, 4, 5, 6 | 200 |
| 3 | ![3](imagenes/tipo_03.png) | ![3](imagenes/enemigo_03.gif) | The same, turning the other way | 1, 2, 3, 4, 5, 6 | 200 |
| 4 | ![4](imagenes/tipo_04.png) | ![4](imagenes/enemigo_04.gif) | Goes straight, climbs as it gets closer and fires | 1, 4, 5 | 200 |
| 5 | ![5](imagenes/tipo_05.png) | ![5](imagenes/enemigo_05.gif) | Chases the ship and fires | 1, 4, 5 | 200 |
| 7 | ![7](imagenes/tipo_07.png) | ![7](imagenes/enemigo_07.gif) | Goes along the ground, chases the ship sideways and lets balls go | 1, 2, 4, 5, 6 | 500 |
| 8 | ![8](imagenes/tipo_08.png) | ![8](imagenes/enemigo_08.gif) | Moves aside in two stretches and fires | 1, 4, 5, 6 | 200 |
| 9 | ![9](imagenes/tipo_09.png) | ![9](imagenes/enemigo_09.gif) | Goes straight and, once near, chases the ship; fires | 1, 3, 4, 5, 6 | 300 |
| 11 | ![11](imagenes/tipo_11.png) | ![11](imagenes/enemigo_11.gif) | Chases the ship and fires while it is far away; then goes straight | 2, 3, 6 | 300 |
| 13 | ![13](imagenes/tipo_13.png) | ![13](imagenes/enemigo_13.gif) | Left, right and at the ship in the end; fires | 2, 3, 6 | 400 |
| 15 | ![15](imagenes/tipo_15.png) | ![15](imagenes/enemigo_15.gif) | Chases the ship from afar, then goes down and off to the right; fires | 2, 3, 6 | 100 |
| 16 | ![16](imagenes/tipo_16.png) | ![16](imagenes/enemigo_16.gif) | The slow one: chases the ship all the way and fires | 3, 6 | 300 |
| 17 | ![17](imagenes/tipo_17.png) | ![17](imagenes/enemigo_17.gif) | Like the one along the ground, with another drawing | 3, 4, 5, 6 | 200 |
| 18 | ![18](imagenes/tipo_18.png) | ![18](imagenes/enemigo_18.gif) | Chases the ship from afar, then climbs and finally drops; fires | 3, 6 | 200 |
| 25 | ![25](imagenes/tipo_25.png) | ![25](imagenes/enemigo_25.gif) | Left, up, right and at the ship; fires | 5, 6 | 100 |
| 26 | ![26](imagenes/tipo_26.png) | ![26](imagenes/enemigo_26.gif) | The same | 5, 6 | 400 |
| 27 | ![27](imagenes/tipo_27.png) | ![27](imagenes/enemigo_27.gif) | The same | 6 | 500 |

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
