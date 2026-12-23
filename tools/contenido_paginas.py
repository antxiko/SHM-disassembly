"""La prosa de la web en castellano."""
ES = {}
ES["LA-PARTIDA"] = """# La partida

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
"""

ES["LAS-FASES"] = """# Las fases

Cada fase es una lista de órdenes: saca este enemigo a esta altura, mueve el horizonte, llama al jefe. Aquí están las seis enteras, de principio a fin y de izquierda a derecha, cada enemigo a su altura y con el color que lleva en esa fase. La raya roja es el jefe.

{{FASES}}

## El suelo

El suelo no se mueve: **cambia de color**. Los cuadros están siempre dibujados en el mismo sitio, y el programa reparte los dos colores de tres maneras, una detrás de otra (`suelo`, 0x5FFF). Cada reparto adelanta un poco las bandas, y parece que se avanza.

## El horizonte

Los árboles, las torres y los castillos sí se mueven, una casilla cada vez. Nacen en el centro, se abren hacia los dos lados y crecen en tres saltos (`horizonte_todo`, 0x61A1).

Cada fase lleva cuatro juegos de figuras, y el guion decide cuándo cambia de uno a otro: en la primera, por ejemplo, después de los árboles viene una muralla roja.

## Las vueltas

Con cada vuelta a las seis fases los jefes aguantan más: uno de cada dos aciertos en la primera, uno de cada cuatro en la segunda y uno de cada ocho desde la tercera. Las fases son las mismas.
"""

ES["LOS-ENEMIGOS"] = """# Los enemigos

Cada enemigo tiene su sitio en el espacio: altura, lado y distancia. `proyecta` (0x5AD9) lo convierte en un punto de la pantalla y elige uno de sus cuatro dibujos según lo lejos que esté. La sombra se calcula igual, con altura cero.

Todos salen del fondo. La distancia se parte en cuatro tramos, y casi todas las rutinas hacen algo distinto en cada uno. Los puntos son los que da al derribarlo.

{{ENEMIGOS}}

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
"""

ES["LOS-JEFES"] = """# Los jefes

| Fase 2 | Fase 4 | Fase 6 |
|---|---|---|
| ![El primero](../imagenes/jefe_1.png) | ![El segundo](../imagenes/jefe_2.png) | ![El tercero](../imagenes/jefe_3.png) |

Suben desde el horizonte, fila a fila (`jefe_entra`, 0x61DC):

![Entra el primero](../imagenes/jefe_1_entra.gif) ![Entra el segundo](../imagenes/jefe_2_entra.gif) ![Entra el tercero](../imagenes/jefe_3_entra.gif)

## Cómo se les hace daño

![Contra el primero](../imagenes/jefe_1_lucha.gif) ![Contra el segundo](../imagenes/jefe_2_lucha.gif) ![Contra el tercero](../imagenes/jefe_3_lucha.gif)

El centro del jefe se abre y se cierra. Solo cuenta un disparo que **llegue al fondo por el centro con la boca abierta** (`choca_jefe`, 0x63B6). La altura da igual.

Tardan unas 18 vueltas en llegar, así que hay que disparar antes de que se abra. Y ahí entra la barra **POWER**: delante del jefe sube sola mientras no se dispara, y con ella llena el botón suelta **cinco disparos seguidos** (`disparos`, 0x5879). Cualquier disparo suelto la vacía.

Los tres se abren en este orden, ocho vueltas cada dibujo; el 0 es la boca abierta:

| Jefe | Orden |
|---|---|
| primero | 0 1 2 3 2 1 |
| segundo y tercero | 3 2 1 0 1 2 |

## Cuando les queda poco

![Cae el primero](../imagenes/jefe_1_cae.gif) ![Cae el segundo](../imagenes/jefe_2_cae.gif) ![Cae el tercero](../imagenes/jefe_3_cae.gif)

Con el último cuarto de la barra se ponen rojos. Al caer se deshacen: el dibujo se borra a rayas, cada vez con menos puntos (`jefe_estalla`, 0x64BD).
"""

ES["LAS-ARMAS"] = """# Las armas

![La ventana de armas](../imagenes/ventana.gif)

ESC abre la ventana y para el juego. A es el disparo y B, la bomba; izquierda y derecha cambian el arma. Se empieza solo con las primeras, y cada objeto WEAPON da una más de cada clase. La ventana también se abre sola al llegar a las fases 3 y 5 y con cada vuelta nueva.

{{ARMAS}}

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
"""

ES["LOS-DIBUJOS"] = """# Los dibujos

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
"""

ES["EL-SONIDO"] = """# El sonido

Siete músicas y ocho efectos, con los tres canales del PSG. Salen de ejecutar el motor del juego.

## Las músicas

{{MUSICAS}}

Las que vuelven a empezar están grabadas dos veces, con fundido.

## Los efectos

{{EFECTOS}}

Un efecto le quita a la música los canales que necesita, y se los devuelve al acabar. Si suena uno, solo lo interrumpe él mismo u otro con un número más bajo.

El motor es el mismo de XVM (`motor`, 0x73D4).
"""

ES["LOS-TEXTOS"] = """# Los textos

Todo está en inglés, con un par de erratas:

{{TEXTOS}}

Los mejores de salida son cinco «NAMCOT», con 500.000, 400.000, 300.000, 200.000 y 100.000 puntos.
"""

ES["SECRETOS"] = """# Secretos y fallos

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
"""

ES["POR-DENTRO"] = """# Por dentro

- Código: %CODIGO% bytes. Datos: %DATOS%. Sin explicar: 0.
- %INSTRUCCIONES% instrucciones, %COMENTARIOS% comentadas (%DENSIDAD% %), %RUTINAS% rutinas y etiquetas.
- 34.816 bytes, sha1 `4bd4d2aa811c89270aee64d01b9337de5579ba00`.

## De dónde sale

En el Disk NG 2 el juego ocupa los sectores 1152 a 1219, y corre en la memoria del MSX, de 0x4000 en adelante. **No cabe en un cartucho de 32 KB**: el guion de la sexta fase, con el tercer jefe, sigue más allá de 0xBFFF.

La ROM de 64 KB que circula es un envoltorio: un cargador, los 32 KB, la parte que sigue y relleno. `tools/saca_juego.py` saca los mismos bytes del disquete o de esa ROM.

| Direcciones | Lo que hay |
|---|---|
| 0x4000 - 0x7CF0 | el programa y, desde 0x73B7, el motor de sonido |
| 0x7CF1 - 0x8107 | músicas y efectos |
| 0x8108 - 0x8664 | los 29 tipos de enemigo y sus rutinas |
| 0x8665 - 0xB504 | dibujos |
| 0xB505 - 0xC12B | los guiones de las seis fases |
| 0xC12C - 0xC7FF | restos de un programa de PC |
| 0xC800 - 0xEE35 | variables, dibujos descomprimidos y la grabación de la demostración |

## Una vuelta

El juego no espera a la pantalla: da vueltas tan deprisa como puede, unas 22 por segundo (`bucle_vuelta`, 0x5054). Cuantos más enemigos, más despacio va todo. En cada vuelta mueve la nave, el suelo, el guion, el jefe, los enemigos y los disparos, y cambia de tabla de sprites.

La interrupción (`interrupcion`, 0x7141) solo cambia la tabla y toca el sonido. Vuelve directamente al juego, sin pasar por el resto de la de la BIOS.

## La ficha de un objeto

Enemigos, disparos y objetos llevan la misma ficha, de 17 bytes: ocho de enemigos, cinco de disparos y una de objeto. `enemigos` (0x5B50) copia cada una a 0xCD02, trabaja ahí y la devuelve.

| Byte | Qué es |
|---|---|
| 0 | tipo; 0 libre, 0xFF estallando |
| 1 | cuadro de la animación |
| 2, 5 y 7 | altura, lado y distancia |
| 3, 4 y 6 | línea, línea de la sombra y columna en la pantalla |
| 8 y 9 | forma del sprite y color |
| 10 y 11 | velocidad y su cuenta |
| 13 | tamaño, de 0 cerca a 3 lejos |
| 14 | arma, o de dónde salió |
| 15 | alcance |

## El guion de una fase

`guion` (0x67DC) lee un paso cada diez cuadros:

| Bytes | Qué hacen |
|---|---|
| 1 a 4, tipo, altura y lado | sale un enemigo; con el 1, la altura y el lado se cuentan desde la nave |
| 5 en adelante | mueve el horizonte con la figura N - 5 |
| 0xFE, n, v | mueve el horizonte n pasos |
| 0xFF, n | el jefe n |
| 0 | la fase siguiente |

## Rehacerlo

```
python3 tools/saca_juego.py disco.dsk   # deja shm.rom
make verify     # reensambla y compara byte a byte
make sanity     # ni un byte sin explicar
make test       # los tests
make imagenes gif musica web
```

El emulador es `tools/maquina.c`, y quien juega en los vídeos, `piloto`, en `tools/piloto.py`.
"""
