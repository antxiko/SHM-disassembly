#!/usr/bin/env python3
"""Los sonidos de SHM, ejecutando su motor: 0x73B3 pide uno y 0x73B7 es un tic (un cuadro). Lo que escribe en el PSG lo sintetiza
tools/fmsynth.c. Las musicas que llevan la orden 0xFD vuelven a empezar: se graban dos vueltas, con fundido.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import struct
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from shm_run import GCC, Shm  # noqa: E402

CPU = 3579545.0
FS = CPU / 72
SALIDA = 44100
EXE, FUENTE = os.path.join(RAIZ, "work", "fmsynth.exe"), os.path.join(AQUI, "fmsynth.c")
SITIO = 0xC200                                                 # los restos de detras del juego: nadie los usa


def direccion(n):
    return F.w(0x7ECE + 2 * (n - 0x80)) if n & 0x80 else F.w(0x7E28 + 2 * (n - 1))


def corre(n, tope=60 * 200):
    """(cuadros [(registro, valor)], vuelve a empezar, tics de una vuelta)."""
    g = Shm()
    g.hasta(0x49BB)                                            # el motor, ya preparado
    g.mem[0xF3E0] &= 0xDF
    g.vr[1] &= 0xDF
    cod = bytes([0xF3, 0x3E, n, 0xCD, 0xB3, 0x73, 0x00, 0xCD, 0xB7, 0x73, 0x18, 0xFA])
    for i, b in enumerate(cod):
        g.mem[SITIO + i] = b
    g.z.pc, g.z.sp, g.z.iff = SITIO, 0xEF00, 0
    g.sonidos()
    g.hasta(SITIO + 6)
    out = [[x[2:] for x in g.sonidos()]]
    bit = 2 if n & 0x80 else 1
    una = None
    for k in range(1, tope):
        g.hasta(SITIO + 6)
        out.append([x[2:] for x in g.sonidos()])
        if g.mem[0xDDDB] & bit == 0:                            # se ha acabado
            una = una or k
            if not g.mem[0xDDDA]:
                return out, False, una
            if k >= 2 * una:
                return out, True, una
    raise RuntimeError("no acaba: %02X" % n)


def sintetiza(cuadros):
    import numpy as np
    if not os.path.exists(EXE) or os.path.getmtime(EXE) < os.path.getmtime(FUENTE):
        subprocess.check_call([GCC, "-O2", "-o", EXE, FUENTE, "-lm"], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
    ent, sal = os.path.join(RAIZ, "work", "fm_ev.bin"), os.path.join(RAIZ, "work", "fm_sal.raw")
    with open(ent, "wb") as f:
        for k, c in enumerate(cuadros):
            for r, v in c:
                f.write(struct.pack("<IBBBB", int(round(k * FS / 60)), 0, r, v, 0))
    subprocess.check_call([EXE, ent, sal, str(int(len(cuadros) * FS / 60))], env=dict(os.environ, FM_GPSG="0.7", FM_GFM="0.9"))
    return np.fromfile(sal, dtype=np.int16)


def mp3(x, ruta):
    import lameenc
    import numpy as np
    e = lameenc.Encoder()
    e.set_bit_rate(96), e.set_in_sample_rate(SALIDA), e.set_channels(1), e.set_quality(2)
    with open(ruta, "wb") as f:
        f.write(e.encode(x.astype(np.int16).tobytes()) + e.flush())


TODOS = [1, 2, 3, 4, 5, 6, 7, 8] + list(range(0x80, 0x87))
if __name__ == "__main__":
    import numpy as np
    os.makedirs(sys.argv[1], exist_ok=True)
    for n in TODOS:
        c, vuelve, una = corre(n)
        x = sintetiza(c if vuelve else c + [[]] * 30).astype(float)
        if vuelve:
            k = min(len(x), int(SALIDA * min(6, una / 60)))
            x[-k:] *= np.linspace(1, 0, k)
        mp3(x, os.path.join(sys.argv[1], "sonido_%02X.mp3" % n))
        print("%02X %4d tics (leidos %4d) %s pico %5d media %5d" % (n, una, F.pista(direccion(n))[1], "vuelve" if vuelve else "      ", np.max(np.abs(x)), np.sqrt(np.mean(x * x))), flush=True)
