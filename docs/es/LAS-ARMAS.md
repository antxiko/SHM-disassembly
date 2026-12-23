# Las armas

![La ventana de armas](../imagenes/ventana.gif)

ESC abre la ventana y para el juego. A es el disparo y B, la bomba; izquierda y derecha cambian el arma. Se empieza solo con las primeras, y cada objeto WEAPON da una más de cada clase. La ventana también se abre sola al llegar a las fases 3 y 5 y con cada vuelta nueva.

| | Arma | De cerca a lejos | En marcha | Ancho | Atraviesa |
|---|---|---|---|---|---|
| A | NORMAL | ![NORMAL](../imagenes/dibujo_normal.png) | ![NORMAL](../imagenes/arma_normal.gif) | 16 | no |
| A | BEAM | ![BEAM](../imagenes/dibujo_beam.png) | ![BEAM](../imagenes/arma_beam.gif) | 17 | sí |
| A | LASER | ![LASER](../imagenes/dibujo_laser.png) | ![LASER](../imagenes/arma_laser.gif) | 19 | no |
| A | LASER2 | ![LASER2](../imagenes/dibujo_laser2.png) | ![LASER2](../imagenes/arma_laser2.gif) | 21 | sí |
| A | MEGA | ![MEGA](../imagenes/dibujo_mega.png) | ![MEGA](../imagenes/arma_mega.gif) | 23 | no |
| B | BOMB | ![BOMB](../imagenes/dibujo_bomb.png) | ![BOMB](../imagenes/arma_bomb.gif) | 16 | no |
| B | BOMB2 | ![BOMB2](../imagenes/dibujo_bomb2.png) | ![BOMB2](../imagenes/arma_bomb2.gif) | 17 | sí |
| B | BOMBZ | ![BOMBZ](../imagenes/dibujo_bombz.png) | ![BOMBZ](../imagenes/arma_bombz.gif) | 19 | no |
| B | BOMBES | ![BOMBES](../imagenes/dibujo_bombes.png) | ![BOMBES](../imagenes/arma_bombes.gif) | 21 | sí |
| B | BOMBER | ![BOMBER](../imagenes/dibujo_bomber.png) | ![BOMBER](../imagenes/arma_bomber.gif) | 23 | no |

El ancho es lo que puede fallar el disparo, en puntos hacia cada lado, cuando el enemigo está cerca. Las que atraviesan no se gastan: siguen y dan al siguiente.

Las bombas caen hacia el suelo mientras avanzan, y no llegan al fondo.

## Los objetos

![Sus dibujos](../imagenes/objeto.png)

Cada 15 enemigos derribados sale uno, justo delante de la nave. Todos son iguales; el panel dice cuál es cuando se acerca.

**Cuál sale es una ruleta**: el programa cuenta de cinco en cinco las vueltas del juego y da el que toque en el instante del decimoquinto (`sale_objeto`, 0x6712).

| | Nombre | Qué hace |
|---|---|---|
| ![DEAD](../imagenes/objeto_1.gif) | DEAD | derriba a todos los enemigos que haya, y da sus puntos |
| ![SPEED](../imagenes/objeto_2.gif) | SPEED | la nave corre más, hasta cinco niveles; se pierde al caer |
| ![WEAPON](../imagenes/objeto_3.gif) | WEAPON | un arma más de cada clase, hasta cinco |
| ![SHILED](../imagenes/objeto_4.gif) | SHILED | cuatro puntos de escudo: un golpe |
| ![1 UP](../imagenes/objeto_5.gif) | 1 UP | otra vida |
