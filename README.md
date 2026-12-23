# SHM - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **SHM** (Namcot, 1989) for MSX: the into-the-screen shooter from the Disk NG 2 floppy.

- **100%** explained: 15,402 bytes of code and 19,414 of named data.
- **47.2%** of the instructions commented, 1,157 routines and labels.
- It comes back **byte for byte** (`make verify`).
- The six stages drawn in full from their scripts: [THE STAGES](docs/THE-STAGES.md). The 17 enemies on the move: [THE ENEMIES](docs/THE-ENEMIES.md). How to beat the bosses: [THE BOSSES](docs/THE-BOSSES.md).
- A switch for not dying, free hits on the bosses and an enemy that never comes out: [SECRETS](docs/SECRETS.md).
- Every picture and sound comes from reading the game or running it on our own emulator (`make imagenes`, `make gif`, `make musica`).

The website: <https://antxiko.github.io/SHM-disassembly/>
(in Spanish: <https://antxiko.github.io/SHM-disassembly/es/>).

## Rebuilding it

The game is not distributed. `python3 tools/saca_juego.py` gets it, as `shm.rom` (sha1 `4bd4d2aa...`), from your own image of Disk NG 2 or from the 64 KB ROM. Then run `make`. Details in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal notice

The game belongs to Namco (Bandai Namco) and its holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
