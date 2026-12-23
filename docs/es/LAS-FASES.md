# Las fases

Cada fase es una lista de órdenes: saca este enemigo a esta altura, mueve el horizonte, llama al jefe. Aquí están las seis enteras, de principio a fin y de izquierda a derecha, cada enemigo a su altura y con el color que lleva en esa fase. La raya roja es el jefe.

## Fase 1

73 enemigos.

[![El guion](../imagenes/guion_1.png)](../imagenes/guion_1.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_1.gif) | ![El horizonte](../imagenes/horizonte_1.png) |

## Fase 2

79 enemigos y un jefe.

[![El guion](../imagenes/guion_2.png)](../imagenes/guion_2.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_2.gif) | ![El horizonte](../imagenes/horizonte_2.png) |

## Fase 3

67 enemigos.

[![El guion](../imagenes/guion_3.png)](../imagenes/guion_3.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_3.gif) | ![El horizonte](../imagenes/horizonte_3.png) |

## Fase 4

67 enemigos y un jefe.

[![El guion](../imagenes/guion_4.png)](../imagenes/guion_4.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_4.gif) | ![El horizonte](../imagenes/horizonte_4.png) |

## Fase 5

77 enemigos.

[![El guion](../imagenes/guion_5.png)](../imagenes/guion_5.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_5.gif) | ![El horizonte](../imagenes/horizonte_5.png) |

## Fase 6

72 enemigos y un jefe.

[![El guion](../imagenes/guion_6.png)](../imagenes/guion_6.png)

|   |   |
|---|---|
| ![Jugada](../imagenes/fase_6.gif) | ![El horizonte](../imagenes/horizonte_6.png) |


## El suelo

El suelo no se mueve: **cambia de color**. Los cuadros están siempre dibujados en el mismo sitio, y el programa reparte los dos colores de tres maneras, una detrás de otra (`suelo`, 0x5FFF). Cada reparto adelanta un poco las bandas, y parece que se avanza.

## El horizonte

Los árboles, las torres y los castillos sí se mueven, una casilla cada vez. Nacen en el centro, se abren hacia los dos lados y crecen en tres saltos (`horizonte_todo`, 0x61A1).

Cada fase lleva cuatro juegos de figuras, y el guion decide cuándo cambia de uno a otro: en la primera, por ejemplo, después de los árboles viene una muralla roja.

## Las vueltas

Con cada vuelta a las seis fases los jefes aguantan más: uno de cada dos aciertos en la primera, uno de cada cuatro en la segunda y uno de cada ocho desde la tercera. Las fases son las mismas.
