# SHM - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **SHM** (Namcot, 1989) para MSX: el juego de naves en perspectiva del disquete Disk NG 2.

- **100 %** explicado: 15.402 bytes de código y 19.414 de datos con nombre.
- **47,2 %** de las instrucciones comentadas, 1.157 rutinas y etiquetas.
- Vuelve a salir **byte a byte** (`make verify`).
- Las seis fases dibujadas enteras desde sus guiones: [LAS FASES](docs/es/LAS-FASES.md). Los 17 enemigos en movimiento: [LOS ENEMIGOS](docs/es/LOS-ENEMIGOS.md). Cómo vencer a los jefes: [LOS JEFES](docs/es/LOS-JEFES.md).
- Un interruptor para no morir, golpes de regalo contra los jefes y un enemigo que nunca sale: [SECRETOS](docs/es/SECRETOS.md).
- Todas las imágenes y los sonidos salen de leer el juego o de ejecutarlo en un emulador propio (`make imagenes`, `make gif`, `make musica`).

La web: <https://antxiko.github.io/SHM-disassembly/es/>
(en inglés: <https://antxiko.github.io/SHM-disassembly/>).

## Rehacerlo

El juego no se distribuye. `python3 tools/saca_juego.py` lo saca, como `shm.rom` (sha1 `4bd4d2aa...`), de tu imagen del Disk NG 2 o de la ROM de 64 KB. Después, `make`. Los detalles, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Aviso legal

El juego es de Namco (Bandai Namco) y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Ver [AVISO-LEGAL.md](AVISO-LEGAL.md).
