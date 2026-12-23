# El sonido

Siete músicas y ocho efectos, con los tres canales del PSG. Salen de ejecutar el motor del juego.

## Las músicas

| N.º | Cuándo suena | |
|---|---|---|
| 0x80 | Elegir el modo | <audio controls src="../audio/sonido_80.mp3"></audio> |
| 0x85 | Las fases | <audio controls src="../audio/sonido_85.mp3"></audio> |
| 0x86 | Los jefes | <audio controls src="../audio/sonido_86.mp3"></audio> |
| 0x84 | La nave cae | <audio controls src="../audio/sonido_84.mp3"></audio> |
| 0x82 | GAME OVER | <audio controls src="../audio/sonido_82.mp3"></audio> |
| 0x81 | Escribir el nombre | <audio controls src="../audio/sonido_81.mp3"></audio> |
| 0x83 | La ventana de armas | <audio controls src="../audio/sonido_83.mp3"></audio> |

Las que vuelven a empezar están grabadas dos veces, con fundido.

## Los efectos

| N.º | Cuándo suena | |
|---|---|---|
| 1 | Coger un objeto | <audio controls src="../audio/sonido_01.mp3"></audio> |
| 2 | **No lo pide nadie** | <audio controls src="../audio/sonido_02.mp3"></audio> |
| 3 | Un enemigo derribado | <audio controls src="../audio/sonido_03.mp3"></audio> |
| 4 | **No lo pide nadie** | <audio controls src="../audio/sonido_04.mp3"></audio> |
| 5 | Soltar una bomba, y un golpe en el escudo | <audio controls src="../audio/sonido_05.mp3"></audio> |
| 6 | **No lo pide nadie** | <audio controls src="../audio/sonido_06.mp3"></audio> |
| 7 | El disparo normal | <audio controls src="../audio/sonido_07.mp3"></audio> |
| 8 | Las demás armas | <audio controls src="../audio/sonido_08.mp3"></audio> |

Un efecto le quita a la música los canales que necesita, y se los devuelve al acabar. Si suena uno, solo lo interrumpe él mismo u otro con un número más bajo.

El motor es el mismo de XVM (`motor`, 0x73D4).
