# The stages

Each stage is a list of orders: bring out this enemy at this height, move the horizon, call the boss. Here are all six in full, start to finish and left to right, with each enemy at its height and in the colour it has in that stage. The red line is the boss.

## Stage 1

73 enemies.

[![The script](imagenes/guion_1.png)](imagenes/guion_1.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_1.gif) | ![The horizon](imagenes/horizonte_1.png) |

## Stage 2

79 enemies and a boss.

[![The script](imagenes/guion_2.png)](imagenes/guion_2.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_2.gif) | ![The horizon](imagenes/horizonte_2.png) |

## Stage 3

67 enemies.

[![The script](imagenes/guion_3.png)](imagenes/guion_3.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_3.gif) | ![The horizon](imagenes/horizonte_3.png) |

## Stage 4

67 enemies and a boss.

[![The script](imagenes/guion_4.png)](imagenes/guion_4.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_4.gif) | ![The horizon](imagenes/horizonte_4.png) |

## Stage 5

77 enemies.

[![The script](imagenes/guion_5.png)](imagenes/guion_5.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_5.gif) | ![The horizon](imagenes/horizonte_5.png) |

## Stage 6

72 enemies and a boss.

[![The script](imagenes/guion_6.png)](imagenes/guion_6.png)

|   |   |
|---|---|
| ![Played](imagenes/fase_6.gif) | ![The horizon](imagenes/horizonte_6.png) |


## The ground

The ground does not move: **it changes colour**. The squares are always drawn in the same place, and the program shares out the two colours in three ways, one after another (`suelo`, 0x5FFF). Each one shifts the bands a little, and you seem to be moving forward.

## The horizon

The trees, towers and castles do move, one square at a time. They are born in the centre, open out to both sides and grow in three jumps (`horizonte_todo`, 0x61A1).

Each stage has four sets of figures, and the script decides when to change from one to another: in the first, for instance, a red wall comes after the trees.

## The rounds

With every round of the six stages the bosses take more: one hit in two counts in the first round, one in four in the second and one in eight from the third on. The stages are the same.
