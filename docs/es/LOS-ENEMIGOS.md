# Los enemigos

Cada enemigo tiene su sitio en el espacio: altura, lado y distancia. `proyecta` (0x5AD9) lo convierte en un punto de la pantalla y elige uno de sus cuatro dibujos según lo lejos que esté. La sombra se calcula igual, con altura cero.

Todos salen del fondo. La distancia se parte en cuatro tramos, y casi todas las rutinas hacen algo distinto en cada uno. Los puntos son los que da al derribarlo.

| Tipo | De cerca a lejos | En marcha | Qué hace | Fases | Puntos |
|---|---|---|---|---|---|
| 1 | ![1](../imagenes/tipo_01.png) | ![1](../imagenes/enemigo_01.gif) | La bola. Va recta y muy deprisa | 1, 2, 3, 4, 5, 6 | 200 |
| 2 | ![2](../imagenes/tipo_02.png) | ![2](../imagenes/enemigo_02.gif) | Vuela en cuadrado y dispara | 1, 2, 3, 4, 5, 6 | 200 |
| 3 | ![3](../imagenes/tipo_03.png) | ![3](../imagenes/enemigo_03.gif) | Lo mismo, girando al revés | 1, 2, 3, 4, 5, 6 | 200 |
| 4 | ![4](../imagenes/tipo_04.png) | ![4](../imagenes/enemigo_04.gif) | Va recto, sube cuando ya se acerca y dispara | 1, 4, 5 | 200 |
| 5 | ![5](../imagenes/tipo_05.png) | ![5](../imagenes/enemigo_05.gif) | Persigue a la nave y dispara | 1, 4, 5 | 200 |
| 7 | ![7](../imagenes/tipo_07.png) | ![7](../imagenes/enemigo_07.gif) | Va por el suelo, persigue a la nave de lado y suelta bolas | 1, 2, 4, 5, 6 | 500 |
| 8 | ![8](../imagenes/tipo_08.png) | ![8](../imagenes/enemigo_08.gif) | Se aparta hacia un lado en dos tramos y dispara | 1, 4, 5, 6 | 200 |
| 9 | ![9](../imagenes/tipo_09.png) | ![9](../imagenes/enemigo_09.gif) | Va recto y, al acercarse, persigue a la nave; dispara | 1, 3, 4, 5, 6 | 300 |
| 11 | ![11](../imagenes/tipo_11.png) | ![11](../imagenes/enemigo_11.gif) | Persigue a la nave y dispara mientras está lejos; luego va recto | 2, 3, 6 | 300 |
| 13 | ![13](../imagenes/tipo_13.png) | ![13](../imagenes/enemigo_13.gif) | A la izquierda, a la derecha y al final a por la nave; dispara | 2, 3, 6 | 400 |
| 15 | ![15](../imagenes/tipo_15.png) | ![15](../imagenes/enemigo_15.gif) | Persigue a la nave de lejos, luego baja y se va a la derecha; dispara | 2, 3, 6 | 100 |
| 16 | ![16](../imagenes/tipo_16.png) | ![16](../imagenes/enemigo_16.gif) | El lento: persigue a la nave todo el camino y dispara | 3, 6 | 300 |
| 17 | ![17](../imagenes/tipo_17.png) | ![17](../imagenes/enemigo_17.gif) | Como el que va por el suelo, con otro dibujo | 3, 4, 5, 6 | 200 |
| 18 | ![18](../imagenes/tipo_18.png) | ![18](../imagenes/enemigo_18.gif) | Persigue a la nave de lejos, luego sube y al final baja; dispara | 3, 6 | 200 |
| 25 | ![25](../imagenes/tipo_25.png) | ![25](../imagenes/enemigo_25.gif) | A la izquierda, arriba, a la derecha y a por la nave; dispara | 5, 6 | 100 |
| 26 | ![26](../imagenes/tipo_26.png) | ![26](../imagenes/enemigo_26.gif) | Lo mismo | 5, 6 | 400 |
| 27 | ![27](../imagenes/tipo_27.png) | ![27](../imagenes/enemigo_27.gif) | Lo mismo | 6 | 500 |

## Los disparos

| Dibujo | Tipos | De quién |
|---|---|---|
| ![Disparo](../imagenes/tipo_06.png) | 6 | casi todos los enemigos: al pasar por dos distancias fijas sueltan uno (`dispara_si`, 0x862E) |
| ![Bola](../imagenes/tipo_20.png) | 28 | los que van por el suelo, tipos 7 y 17 |
| ![Bola](../imagenes/tipo_22.png) | 20, 22 y 24 | los jefes |
| ![Caja](../imagenes/tipo_12.png) | 12 | el tercer jefe |

Los disparos enemigos no se pueden derribar, pero **los tuyos sí se gastan contra ellos**.

## La explosión

![La explosión](../imagenes/explosion.png)

Una fila por tamaño, de cerca a lejos, y cuatro pasos.
