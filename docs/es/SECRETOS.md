# Secretos y fallos

## Un interruptor para no morir

`choca_nave` (0x5E76) empieza mirando un byte del propio programa, el 0x41CC. Vale 0. Con un **1**, la rutina se vuelve sin mirar nada y a la nave no le da nadie. Ninguna parte del juego lo cambia: es un interruptor de quien lo programó. Con él están hechos los vídeos de las fases de esta web.

## Abrir la ventana mejora el arma

Al empezar cada vida, los disparos llegan a 14 puntos hacia cada lado. Al cerrar la ventana de armas, el programa vuelve a apuntar el alcance del arma elegida, y el de NORMAL es **16** (`armas_elegidas`, 0x565A). Así que abrirla y cerrarla con ESC, sin tocar nada, da un disparo algo más ancho. Con la bomba pasa lo mismo.

## Golpes de regalo contra el jefe

`choca_jefe` (0x63B6) mira los cinco disparos con un bucle. Cuando uno acierta y hay que bajar la barra, pintarla estropea la cuenta del bucle. El programa sigue buscando disparos mucho más allá de los cinco, por el resto de la memoria, y a veces encuentra bytes que lo parecen: son aciertos que nadie ha disparado.

En una pelea entera con cada jefe, de los treinta aciertos que hicieron falta, cinco, tres y seis salieron de ahí.

## Enemigos sin estrenar

![El enemigo que no sale](../imagenes/tipo_19.png)

El tipo 19 tiene dibujo, puntos y rutina, pero **no está en ninguna fase** ni lo suelta nadie. El 10, el 14, el 21 y el 23 tampoco salen, pero sus dibujos los usan otros. El 14 ni siquiera se movería: su rutina es una sola instrucción, la de volver (`enemigo_quieto`, 0x8388).

Tampoco se usan los efectos de sonido 2, 4 y 6.

## Erratas

ALART por ALERT, y SHILED por SHIELD, en el panel y en el objeto.

## Restos de un PC

El juego acaba en 0xC12B, a mitad de un sector del disquete. Lo que sigue hasta 0xC7FF es **código de un programa de PC**, con sus llamadas a MS-DOS. Se carga en la memoria del MSX con el juego y nadie lo usa.
