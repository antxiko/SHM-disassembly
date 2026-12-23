# The sound

Seven tunes and eight effects, on the three channels of the PSG. They come from running the game's own engine.

## The tunes

| No. | When it plays | |
|---|---|---|
| 0x80 | Choosing the mode | <audio controls src="audio/sonido_80.mp3"></audio> |
| 0x85 | The stages | <audio controls src="audio/sonido_85.mp3"></audio> |
| 0x86 | The bosses | <audio controls src="audio/sonido_86.mp3"></audio> |
| 0x84 | The ship goes down | <audio controls src="audio/sonido_84.mp3"></audio> |
| 0x82 | GAME OVER | <audio controls src="audio/sonido_82.mp3"></audio> |
| 0x81 | Writing the name | <audio controls src="audio/sonido_81.mp3"></audio> |
| 0x83 | The weapon window | <audio controls src="audio/sonido_83.mp3"></audio> |

The ones that start again are recorded twice, with a fade-out.

## The effects

| No. | When it plays | |
|---|---|---|
| 1 | Picking up an item | <audio controls src="audio/sonido_01.mp3"></audio> |
| 2 | **Nobody asks for it** | <audio controls src="audio/sonido_02.mp3"></audio> |
| 3 | An enemy shot down | <audio controls src="audio/sonido_03.mp3"></audio> |
| 4 | **Nobody asks for it** | <audio controls src="audio/sonido_04.mp3"></audio> |
| 5 | Letting a bomb go, and a hit on the shield | <audio controls src="audio/sonido_05.mp3"></audio> |
| 6 | **Nobody asks for it** | <audio controls src="audio/sonido_06.mp3"></audio> |
| 7 | The normal shot | <audio controls src="audio/sonido_07.mp3"></audio> |
| 8 | The other weapons | <audio controls src="audio/sonido_08.mp3"></audio> |

An effect takes from the music the channels it needs, and gives them back when it ends. While one is playing, only itself or another with a lower number can interrupt it.

The engine is the same as XVM's (`motor`, 0x73D4).
