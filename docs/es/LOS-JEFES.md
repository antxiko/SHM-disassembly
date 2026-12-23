# Los jefes

| Fase 2 | Fase 4 | Fase 6 |
|---|---|---|
| ![El primero](../imagenes/jefe_1.png) | ![El segundo](../imagenes/jefe_2.png) | ![El tercero](../imagenes/jefe_3.png) |

Suben desde el horizonte, fila a fila (`jefe_entra`, 0x61DC):

|   |   |   |
|---|---|---|
| ![Entra el primero](../imagenes/jefe_1_entra.gif) | ![Entra el segundo](../imagenes/jefe_2_entra.gif) | ![Entra el tercero](../imagenes/jefe_3_entra.gif) |

## Cómo se les hace daño

|   |   |   |
|---|---|---|
| ![Contra el primero](../imagenes/jefe_1_lucha.gif) | ![Contra el segundo](../imagenes/jefe_2_lucha.gif) | ![Contra el tercero](../imagenes/jefe_3_lucha.gif) |

El centro del jefe se abre y se cierra. Solo cuenta un disparo que **llegue al fondo por el centro con la boca abierta** (`choca_jefe`, 0x63B6). La altura da igual.

Tardan unas 18 vueltas en llegar, así que hay que disparar antes de que se abra. Y ahí entra la barra **POWER**: delante del jefe sube sola mientras no se dispara, y con ella llena el botón suelta **cinco disparos seguidos** (`disparos`, 0x5879). Cualquier disparo suelto la vacía.

Los tres se abren en este orden, ocho vueltas cada dibujo; el 0 es la boca abierta:

| Jefe | Orden |
|---|---|
| primero | 0 1 2 3 2 1 |
| segundo y tercero | 3 2 1 0 1 2 |

## Cuando les queda poco

|   |   |   |
|---|---|---|
| ![Cae el primero](../imagenes/jefe_1_cae.gif) | ![Cae el segundo](../imagenes/jefe_2_cae.gif) | ![Cae el tercero](../imagenes/jefe_3_cae.gif) |

Con el último cuarto de la barra se ponen rojos. Al caer se deshacen: el dibujo se borra a rayas, cada vez con menos puntos (`jefe_estalla`, 0x64BD).
