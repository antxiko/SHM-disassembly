# Los dibujos

Todo está en SCREEN 2, un modo de los primeros MSX. Cada imagen sale de leer los bytes del juego o de ejecutarlo.

## La nave

![La nave](../imagenes/nave.png)

De frente, a la izquierda, a la derecha, bajando y subiendo: dos sprites cada una, uno por color. Y su sombra, en cuatro tamaños:

![La sombra](../imagenes/sombra.png)

La explosión son tres dibujos de 32 por 32, cuatro sprites blancos y cuatro verdes:

![La explosión de la nave](../imagenes/explosion_nave.png)

## Dos tablas de sprites

El MSX solo pinta cuatro sprites por línea. El juego los escribe empezando cada vez por uno distinto, y así parpadean en vez de desaparecer. Además guarda dos listas: escribe en una mientras se ve la otra, y las cambia al acabar la vuelta (`interrupcion`, 0x7141). Por eso no se ven a medio mover.

## Las letras

![Las letras](../imagenes/letras.png)

## El título y los modos

| | |
|---|---|
| ![El logotipo](../imagenes/logotipo.png) | ![Elegir el modo](../imagenes/modos.png) |

## Al final

| | |
|---|---|
| ![El nombre](../imagenes/nombre.png) | ![Game over](../imagenes/game_over.png) |
