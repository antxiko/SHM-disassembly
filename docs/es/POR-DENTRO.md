# Por dentro

- Código: 15.402 bytes. Datos: 19.414. Sin explicar: 0.
- 7.926 instrucciones, 3.740 comentadas (47,2 %), 1.157 rutinas y etiquetas.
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
