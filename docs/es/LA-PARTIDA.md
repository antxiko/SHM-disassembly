# La partida

[![El título](../imagenes/titulo.png)](../imagenes/titulo.png)

SHM es un juego de naves visto desde atrás: la nave vuela hacia el fondo de la pantalla, sobre un suelo a cuadros, y los enemigos salen del horizonte y crecen según se acercan. Namcot lo hizo en 1989 y venía en su disquete Disk NG 2.

![Jugando](../imagenes/fase_1.gif)

Son seis fases, con un jefe al final de la segunda, la cuarta y la sexta. Después de la sexta vuelve a empezar la primera, más difícil. **No tiene final.**

## Los mandos

![Los dos modos](../imagenes/modos.gif)

Al empezar se elige hacia dónde se mueve la nave: en MODE 1, arriba sube; en MODE 2, arriba baja, como la palanca de un avión.

| | Teclado | Mando |
|---|---|---|
| mover | cursores | direcciones |
| disparar | barra espaciadora o X | botón 1 |
| bombas | Z | botón 2 |
| ventana de armas | ESC | - |

**Hay que machacar el botón.** Si se mantiene pulsado solo sale un disparo cada 64 vueltas del juego (`disparos`, 0x5879).

## El escudo

![Un golpe](../imagenes/escudo.gif)

La barra SHILED -así, mal escrita- tiene 16 puntos y cada golpe quita cuatro. La nave aguanta cuatro; el siguiente la derriba (`choca_nave`, 0x5E76).

![La nave cae](../imagenes/caida.gif)

Cuando un enemigo está cerca y de frente, el panel avisa con ALART.

## Los puntos

Se empieza con tres vidas. Hay otra a los 20.000 puntos, y luego una cada 50.000.

Al perder la última sale GAME OVER. Si la puntuación entra entre las cinco mejores se escribe el nombre: izquierda y derecha cambian la letra, el disparo la acepta y la bomba borra. CONTINUE sigue en la misma fase, con tres vidas pero con los puntos y las armas del principio (`continua`, 0x512E).

![Del final a los cinco mejores](../imagenes/final.gif)

## La demostración es tu última partida

![La demostración](../imagenes/demo.gif)

Mientras se juega, el programa apunta los mandos de cada vuelta, hasta 4.096. La demostración del título **repite esa grabación** (`lee_grabacion`, 0x733F). Con el juego recién cargado no hay nada grabado, y la nave se queda quieta. XVM hace lo mismo.

![Los cinco mejores](../imagenes/mejores.png)
