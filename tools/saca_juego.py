#!/usr/bin/env python3
"""Saca shm.rom -los 34.816 bytes del juego, 0x4000-0xC7FF- de la imagen del Disk NG 2 o de la ROM de 64 KB que circula.

La ROM es un envoltorio: 8 KB de cargador, los 32 KB del juego y relleno. Lleva los 2 KB que en el disquete van detras de los
32, y dos bytes distintos: la "A" de la cabecera y el ultimo.

Uso: saca_juego.py <disco.dsk o rom de 64 KB>
"""
import hashlib
import sys

SHA1 = "4bd4d2aa811c89270aee64d01b9337de5579ba00"


def saca(d):
    if len(d) == 737280:
        return d[0x90000:0x98800]
    if len(d) == 65536:
        j = bytearray(d[0x8000:0xA000] + d[0x2000:0x8000] + d[0x100:0x900])
        j[0], j[-1] = 0x41, 0xE9
        return bytes(j)
    sys.exit("no es ni un disquete de 720 KB ni una ROM de 64 KB")


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as f:
        j = saca(f.read())
    if hashlib.sha1(j).hexdigest() != SHA1:
        sys.exit("no sale el juego esperado")
    with open("shm.rom", "wb") as f:
        f.write(j)
    print("shm.rom, %d bytes" % len(j))
