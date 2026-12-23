#!/usr/bin/env python3
"""Las imagenes fijas de la web, dibujadas desde los bytes del juego o sacadas de ejecutarlo.

Uso: imagenes.py <carpeta> [que ...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from PIL import Image  # noqa: E402
import formatos as F  # noqa: E402
import vdp  # noqa: E402

PAL = [tuple(c) for c in vdp.PALETA]
CIELO = (60, 70, 110)


def guarda(im, sal, nombre, escala=1):
    if escala > 1:
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST)
    im.save(os.path.join(sal, nombre), optimize=True)
    print("  %s %dx%d" % (nombre, im.width, im.height), flush=True)


class Gif:
    """Cuadros con su duracion real; los iguales seguidos se juntan."""
    def __init__(self):
        self.im, self.ms, self.ult = [], [], None

    def pon(self, im, cuadros=1):
        t = im.tobytes()
        if t == self.ult:
            self.ms[-1] += cuadros * 1000 / 60
        else:
            self.ult = t
            self.im.append(im)
            self.ms.append(cuadros * 1000 / 60)

    def guarda(self, sal, nombre):
        d, resto = [], 0.0
        for m in self.ms:                       # en centesimas, repartiendo lo que sobra
            v = m + resto
            c = max(2, round(v / 10)) * 10
            resto = v - c
            d.append(c)
        self.im[0].save(os.path.join(sal, nombre), save_all=True, append_images=self.im[1:], duration=d, loop=0, optimize=False, disposal=1)
        print("  %s %d imagenes, %.1f s, %d KB" % (nombre, len(self.im), sum(d) / 1000, os.path.getsize(os.path.join(sal, nombre)) // 1024), flush=True)


def figura(im, x0, y0, d, color):
    """32 bytes de sprite de 16x16."""
    for q in range(4):
        for f in range(8):
            for k in range(8):
                if d[q * 8 + f] >> (7 - k) & 1:
                    im.putpixel((x0 + (q >> 1) * 8 + k, y0 + (q & 1) * 8 + f), color)


def tamanos(dibujos, col, fondo=CIELO):
    """Cada fila, un dibujo en sus cuatro tamanos: de cerca a lejos."""
    im = Image.new("RGB", (4 * 18 + 2, len(dibujos) * 18 + 2), fondo)
    for j, d in enumerate(dibujos):
        for i in range(4):
            figura(im, 2 + i * 18, 2 + j * 18, d[i * 32:i * 32 + 32], col)
    return im


def enemigos(sal):
    donde = {}
    for n in range(6):
        for _, q, v in F.guion(n):
            if q == "enemigo":
                donde.setdefault(v[1], (n, v[0]))
    for t in F.TIPOS:
        x = F.tipo(t)
        anim = sorted(set(x["pasos"])) if t in (2, 3, 25) else [0, 1, 2] if t == 8 else [0]
        if x["dibujo"] == 0x8C25 and t != 1:
            anim = [0]
        c = F.color(*donde[t]) if t in donde else 15
        guarda(tamanos([F.b(x["dibujo"] + 128 * k, 128) for k in anim], PAL[c] if c > 1 else (0, 0, 0)), sal, "tipo_%02d.png" % t, 3)


def armas(sal):
    for a, nom in F.ARMAS:
        guarda(tamanos([F.b(F.DIBUJO_ARMA[a], 128)], PAL[15]), sal, "dibujo_%s.png" % nom.lower(), 3)


def nave(sal):
    d = F.b(0x8665, 0x1C0)
    im = Image.new("RGB", (5 * 20 + 2, 20), CIELO)
    v = _vram_nave()
    for i in range(5):
        figura(im, 2 + i * 20, 2, v[i * 64 + 32:i * 64 + 64], PAL[14])
        figura(im, 2 + i * 20, 2, v[i * 64:i * 64 + 32], PAL[15])
    guarda(im, sal, "nave.png", 4)
    assert d[:320] == v[:320]
    im = Image.new("RGB", (4 * 18 + 2, 20), (180, 180, 180))
    for i in range(4):
        figura(im, 2 + i * 18, 2, F.b(0x87A5 + 32 * i, 32), (0, 0, 0))
    guarda(im, sal, "sombra.png", 4)


def _vram_nave():
    from shm_run import en_fase
    g = en_fase(0)
    return bytes(g.vram[0x3800:0x3800 + 320])


def explosiones(sal):
    e, _ = F.descomprime(0x98A5)
    guarda(tamanos([e[128 * k:128 * k + 128] for k in range(4)], PAL[15]), sal, "explosion.png", 3)
    n, _ = F.descomprime(0x9A59)
    im = Image.new("RGB", (3 * 34 + 2, 36), CIELO)
    for i, d in enumerate((n, F.b(0x9AB2, 256), F.b(0x9BB2, 256))):
        for q in range(4):                      # 0x5588: cuatro trozos, y cada uno en dos colores
            x, y = 2 + i * 34 + (q >> 1) * 0 + (q & 1) * 0, 2
            dy, dx = (16 if q & 1 else 0), (16 if q & 2 else 0)
            figura(im, x + dx, y + dy, d[q * 32 + 128:q * 32 + 160], PAL[3])
            figura(im, x + dx, y + dy, d[q * 32:q * 32 + 32], PAL[15])
    guarda(im, sal, "explosion_nave.png", 4)
    o, _ = F.descomprime(0x9CB2)
    guarda(tamanos([o], PAL[3]), sal, "objeto.png", 3)


def letras(sal):
    im = Image.new("RGB", (16 * 9 + 1, 3 * 9 + 1), (40, 40, 48))
    for c in range(48):
        d = F.b(0x9E4E + 8 * c, 8)
        for y in range(8):
            for x in range(8):
                im.putpixel((1 + c % 16 * 9 + x, 1 + c // 16 * 9 + y), PAL[15] if d[y] >> (7 - x) & 1 else (0, 0, 0))
    guarda(im, sal, "letras.png", 4)


def pantallas(sal):
    from shm_run import Shm, en_fase
    g = Shm()
    g.hasta(0x6DE7)
    g.corre(4)
    guarda(g.foto(), sal, "titulo.png", 2)
    guarda(g.foto().crop((8, 8, 240, 86)), sal, "logotipo.png", 2)
    g.hasta(0x6DF5, tope=90000)                 # tras la demostracion, los cinco mejores
    g.hasta(0x6DE7)
    g.corre(4)
    guarda(g.foto(), sal, "mejores.png", 2)
    g = Shm()
    g.hasta(0x6DE7)
    g.tecla("espacio")
    g.hasta(0x4C06)
    g.corre(3)
    guarda(g.foto(), sal, "modos.png", 2)
    for n in range(6):
        g = en_fase(n, invencible=True)
        for _ in range(110):
            g.hasta(0x5123)
        guarda(g.foto(), sal, "fase_%d.png" % (n + 1), 2)


def fondos(sal):
    """El horizonte de cada fase, cuando ya ha llegado a los lados."""
    from shm_run import en_fase
    for n in range(6):
        g = en_fase(n, invencible=True)
        for _ in range(150):
            g.hasta(0x5123)
        g.mem[0xC839] = g.mem[0xC839]
        im = vdp.imagen(bytes(g.vram[:0x4000]), bytes(g.vr[:8]), 1, False)
        guarda(im.crop((0, 96, 176, 192)), sal, "horizonte_%d.png" % (n + 1), 2)


def jefes(sal):
    """Los tres jefes enteros, sin nada delante."""
    from escenas import al_jefe, toma
    for k, n in enumerate((1, 3, 5)):
        g = al_jefe(n)
        assert toma(g, 200, Gif(), lambda q: [], lambda q: q.mem[0xC89E] == 1)
        g.hasta(0x5123)
        im = vdp.imagen(bytes(g.vram[:0x4000]), bytes(g.vr[:8]), 1, False)
        guarda(im.crop((0, 0, 176, 192)), sal, "jefe_%d.png" % (k + 1), 2)


def guiones(sal):
    """Cada fase, de izquierda a derecha: cada enemigo del guion en su altura, con su dibujo y su color."""
    for n in range(6):
        g = F.guion(n)
        ev, x = [], 0
        for _, q, v in g:
            if q == "enemigo":
                ev.append((x, v))
                x += 14
            elif q == "jefe":
                ev.append((x + 6, None))
                x += 40
            else:
                x += 2
        im = Image.new("RGB", (x + 20, 100), CIELO)
        for x0, v in ev:
            if v is None:
                for y in range(100):
                    im.putpixel((x0 + 8, y), PAL[8])
                continue
            o, t, y, _ = v
            d = F.tipo(t)["dibujo"]
            if o == 2:
                y = 0x40
            c = F.color(n, o)
            figura(im, x0, max(0, min(83, 83 - y * 83 // 160)), F.b(d, 32), PAL[c] if c > 1 else (0, 0, 0))
        guarda(im, sal, "guion_%d.png" % (n + 1), 1)


TODO = dict(enemigos=enemigos, armas=armas, nave=nave, explosiones=explosiones, letras=letras, pantallas=pantallas, fondos=fondos, jefes=jefes, guiones=guiones)
if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for q in sys.argv[2:] or TODO:
        TODO[q](sys.argv[1])
