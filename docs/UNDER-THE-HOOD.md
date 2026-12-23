# Under the hood

- Code: 15,402 bytes. Data: 19,414. Unexplained: 0.
- 7,926 instructions, 3,740 commented (47.2%), 1,157 routines and labels.
- 34,816 bytes, sha1 `4bd4d2aa811c89270aee64d01b9337de5579ba00`.

## Where it comes from

On Disk NG 2 the game takes up sectors 1152 to 1219, and it runs in the MSX's memory, from 0x4000 on. **It does not fit in a 32 KB cartridge**: the script of the sixth stage, with the third boss, goes on past 0xBFFF.

The 64 KB ROM going around is a wrapper: a loader, the 32 KB, the part that follows and padding. `tools/saca_juego.py` gets the same bytes from the disk or from that ROM.

| Addresses | What is there |
|---|---|
| 0x4000 - 0x7CF0 | the program and, from 0x73B7, the sound engine |
| 0x7CF1 - 0x8107 | tunes and effects |
| 0x8108 - 0x8664 | the 29 types of enemy and their routines |
| 0x8665 - 0xB504 | drawings |
| 0xB505 - 0xC12B | the scripts of the six stages |
| 0xC12C - 0xC7FF | leftovers of a PC program |
| 0xC800 - 0xEE35 | variables, unpacked drawings and the demo recording |

## One turn

The game does not wait for the screen: it goes round as fast as it can, some 22 times a second (`bucle_vuelta`, 0x5054). The more enemies there are, the slower everything goes. Each turn it moves the ship, the ground, the script, the boss, the enemies and the shots, and swaps the sprite table.

The interrupt (`interrupcion`, 0x7141) only swaps the table and plays the sound. It goes straight back to the game, without going through the rest of the BIOS one.

## An object's record

Enemies, shots and items have the same 17-byte record: eight for enemies, five for shots and one for the item. `enemigos` (0x5B50) copies each one to 0xCD02, works there and puts it back.

| Byte | What it is |
|---|---|
| 0 | type; 0 free, 0xFF exploding |
| 1 | animation frame |
| 2, 5 and 7 | height, side and distance |
| 3, 4 and 6 | line, line of the shadow and column on the screen |
| 8 and 9 | sprite shape and colour |
| 10 and 11 | speed and its count |
| 13 | size, from 0 near to 3 far |
| 14 | weapon, or where it came from |
| 15 | reach |

## A stage's script

`guion` (0x67DC) reads one step every ten frames:

| Bytes | What they do |
|---|---|
| 1 to 4, type, height and side | an enemy comes out; with 1, height and side are counted from the ship |
| 5 onwards | moves the horizon with figure N - 5 |
| 0xFE, n, v | moves the horizon n steps |
| 0xFF, n | boss n |
| 0 | the next stage |

## Rebuilding it

```
python3 tools/saca_juego.py disco.dsk   # leaves shm.rom
make verify     # reassembles it and compares byte by byte
make sanity     # not one byte unexplained
make test       # the tests
make imagenes gif musica web
```

The emulator is `tools/maquina.c`, and the one playing in the videos, `piloto`, in `tools/piloto.py`.
