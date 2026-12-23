#!/usr/bin/env python3
"""SHM ejecutado: tools/maquina.c compilado y manejado con ctypes, con el juego puesto en 0x4000-0xC7FF, como lo deja el disquete.

Uso (como modulo):  g = Shm(); g.hasta(0x4D8F); g.foto().save("x.png")
"""
import ctypes as ct
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import vdp  # noqa: E402

FUENTE, DLL = os.path.join(AQUI, "maquina.c"), os.path.join(RAIZ, "work", "maquina.dll")
ROM = os.path.join(RAIZ, "shm.rom")
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
TECLAS = {"espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "ESC": (7, 2), "bomba": (5, 7)}


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Shm:
    def __init__(self, juego=None, tms=False):
        if not os.path.exists(DLL) or os.path.getmtime(DLL) < os.path.getmtime(FUENTE):
            subprocess.check_call([GCC, "-O2", "-shared", "-static", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)              # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)        # noqa: E731
        self.mem = v("ram", ct.c_uint8 * 65536)
        self.vram = v("vram", ct.c_uint8 * 131072)
        self.vr = v("vr", ct.c_uint8 * 64)
        self.teclas = v("teclas", ct.c_uint8 * 16)
        self.z = v("z", Z)
        self._paradas, self._np = v("paradas", ct.c_int * 64), v("n_paradas", ct.c_int)
        self._parado, self._mal = v("parado", ct.c_int), v("desconocida", ct.c_int)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro = v("cuadro", ct.c_int64)
        v("tms", ct.c_int).value = int(tms)
        d.prepara()
        if juego is None:
            with open(ROM, "rb") as f:
                juego = f.read()
        self.mem[0x4000:0xC800] = list(juego)
        d.arranca(0x4010)

    @property
    def cuadro(self):
        return self._cuadro.value

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def _mira(self):
        if self._mal.value >= 0:
            raise RuntimeError("no se lo que es: %X (pc %04X, cuadro %d)" % (self._mal.value, self.z.pc, self.cuadro))

    def corre(self, n=1):
        """n cuadros del MSX."""
        self._np.value = 0
        k = self.d.corre(n)
        self._mira()
        return k

    def hasta(self, *dirs, tope=6000):
        """Corre hasta que el programa pase por una de esas direcciones; devuelve cual."""
        for i, a in enumerate(dirs):
            self._paradas[i] = a
        self._np.value = len(dirs)
        self.d.corre(tope)
        self._np.value = 0
        self._mira()
        if self._parado.value <= 0:
            raise RuntimeError("no llega a %s en %d cuadros (pc %04X)" % ([hex(x) for x in dirs], tope, self.z.pc))
        return self._parado.value

    def tecla(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def pulsa(self, *que, cuadros=4):
        """Aprieta y suelta."""
        self.tecla(*que)
        self.corre(cuadros)
        self.tecla()
        self.corre(cuadros)

    def foto(self, escala=1):
        return vdp.imagen(bytes(self.vram[:0x4000]), bytes(self.vr[:8]), escala)

    def sonidos(self):
        """[(ciclo, chip, registro, valor)] desde la ultima vez; chip 0 el PSG, 1 el MSX-MUSIC."""
        n = self._ns.value
        out = [(self._sont[i], self._son[i] >> 16, self._son[i] >> 8 & 255, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return out

    def guarda(self):
        b = (ct.c_uint8 * self.d.estado(None, 0))()
        self.d.estado(b, 0)
        return b

    def repon(self, b):
        self.d.estado(b, 1)


def en_fase(n, modo=0, invencible=False, **k):
    """La partida recien empezada en la fase n (0-5): 0xC8FB, puesta donde el juego la lee (0x4D0C), y su guion en 0xC839, que
    al empezar es siempre el de la primera."""
    g = Shm(**k)
    g.hasta(0x6DE7)                 # el titulo, esperando
    g.tecla("espacio")
    g.hasta(0x4C06)                 # MODE SELECT
    g.tecla()
    g.corre(4)
    if modo:
        g.pulsa("derecha")
    g.tecla("espacio")
    g.hasta(0x4D0C)
    g.tecla()
    g.mem[0xC8FB] = n
    if invencible:
        g.mem[0x41CC] = 1           # el interruptor del propio juego (0x5E77)
    g.hasta(0x5054)
    a = F.FASES[n]
    g.mem[0xC839], g.mem[0xC83A] = a & 255, a >> 8
    return g
