#!/usr/bin/env python3
"""Los GIF de la web: el juego ejecutado (tools/shm_run.py), una imagen por cada vuelta del bucle y con su duracion real.

El piloto (tools/piloto.py) juega con las reglas del listado. Para ensenar las fases enteras se usa
el interruptor del propio juego que quita los choques (0x41CC, leido en 0x5E77).

Uso: escenas.py <carpeta> [que ...]
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from imagenes import Gif, guarda  # noqa: E402
from piloto import VUELTA, al_jefe, piloto, s8  # noqa: E402
from shm_run import Shm, en_fase  # noqa: E402

def toma(g, vueltas, gif, mando=piloto, para=None, caja=None, salta=1):
    """Tantas vueltas del juego, cada una con las teclas de `mando`; `para(g)` corta."""
    antes = g.cuadro
    for k in range(vueltas):
        g.tecla(*(mando(g) if callable(mando) else mando))
        if g.hasta(VUELTA, 0x4DD9) == 0x4DD9:                  # se ha abierto la ventana de las armas: hasta aqui
            g.tecla()
            gif.pon(g.foto(), 60)
            return True
        if k % salta == 0:
            im = g.foto()
            gif.pon(im.crop(caja) if caja else im, g.cuadro - antes)
            antes = g.cuadro
        if para and para(g):
            return True
    g.tecla()
    return False


JUEGO = (0, 0, 176, 192)


def fases(sal):
    for n in range(6):
        g = en_fase(n, invencible=True)
        gif = Gif()
        toma(g, 330, gif, salta=2)
        gif.guarda(sal, "fase_%d.gif" % (n + 1))


def jefes(sal):
    for k, n in enumerate((1, 3, 5)):
        g = al_jefe(n)
        gif = Gif()
        a = toma(g, 200, gif, lambda q: [], lambda q: q.mem[0xC89E] == 1)
        toma(g, 20, gif, lambda q: [])
        gif.guarda(sal, "jefe_%d_entra.gif" % (k + 1))
        gif = Gif()
        fin = toma(g, 1500, gif, para=lambda q: q.mem[0xC8DA] == 1)
        total = len(gif.im)
        cae = Gif()
        cae.im, cae.ms = gif.im[-25:], gif.ms[-25:]
        gif.im, gif.ms = gif.im[:150], gif.ms[:150]
        gif.guarda(sal, "jefe_%d_lucha.gif" % (k + 1))
        toma(g, 330, cae, lambda q: [], lambda q: q.mem[0xC89D] == 0, salta=2)
        if not g.mem[0xC818]:
            toma(g, 10, cae, lambda q: [])
        cae.guarda(sal, "jefe_%d_cae.gif" % (k + 1))
        print("   jefe", k + 1, "entra", a, "cae", fin, "vueltas", total, "fase", g.mem[0xC8FB], "puntos", g.w(0xC938))


def armas(sal):
    for i, (a, nom) in enumerate(F.ARMAS):
        g = en_fase(0, invencible=True)
        g.mem[0xC838] = 5                                      # el nivel que dan los objetos WEAPON
        g.mem[0xC8F7 if a < 10 else 0xC8F8] = a
        g.mem[0xC841 if a < 10 else 0xC842] = [0x10, 0x11, 0x13, 0x15, 0x17][a % 10]
        gif = Gif()
        n = [0]

        def machaca(q):                                       # apretar y soltar: si se mantiene, uno cada 64 vueltas
            n[0] += 1
            return [("espacio" if a < 10 else "bomba")] if n[0] % 6 == 1 else []
        g.mem[0xCC02] = 0x70
        toma(g, 70, gif, machaca, caja=JUEGO)
        gif.guarda(sal, "arma_%s.gif" % nom.lower())


def solo_un_enemigo(t, orden=3, y=0x50, x=0x14):
    """Un guion de un solo enemigo, en RAM que nadie usa (los restos de detras del juego)."""
    g = en_fase(0, invencible=True)
    toma(g, 1, Gif(), lambda q: [])
    for a in range(0xCC7A, 0xCD02):
        g.mem[a] = 0
    g.mem[0xC89A] = 0
    s = bytes([orden, t, y, x & 255, 6]) + bytes([0xFE, 0xFF, 6]) * 8 + b"\0"
    for i, v in enumerate(s):
        g.mem[0xC200 + i] = v
    g.mem[0xC839], g.mem[0xC83A] = 0x00, 0xC2
    g.mem[0xC890] = g.mem[0xC891] = g.mem[0xC892] = 0
    return g


def enemigos(sal):
    for t in sorted({x[2][1] for n in range(6) for x in F.guion(n) if x[1] == "enemigo"}):
        g = solo_un_enemigo(t)
        gif = Gif()
        visto = [False]

        def acaba(q):
            hay = any(q.mem[a] == t for a in range(0xCC7A, 0xCD02, 17))
            visto[0] |= hay
            return visto[0] and not any(q.mem[a] for a in range(0xCC7A, 0xCD02, 17))
        fin = toma(g, 220, gif, lambda q: [], acaba, JUEGO)
        gif.guarda(sal, "enemigo_%02d.gif" % t)
        print("   tipo", t, "visto", visto[0], "acaba", fin)


def objetos(sal):
    for i, nom in enumerate(F.OBJETOS):
        g = en_fase(0, invencible=True)
        toma(g, 60, Gif(), lambda q: [])
        g.mem[0xCC0F] = 15                                      # quince derribados: sale uno
        gif, visto = Gif(), [False]

        def acaba(q):
            visto[0] |= q.mem[0xCC14] == i + 1
            return visto[0] and q.mem[0xCC14] == 0
        g.hasta(0x6726)                                         # ahora elige cual, por la vuelta en que este
        g.mem[0xC800] = i
        g.hasta(0x6726 + 1)
        g.z.a = i + 1
        fin = toma(g, 120, gif, lambda q: [], acaba)
        toma(g, 14, gif, lambda q: [])
        gif.guarda(sal, "objeto_%d.gif" % (i + 1))
        print("   ", nom, visto[0], fin)


def caida(sal):
    g = en_fase(0)
    g.mem[0xC881] = g.mem[0xC882] = g.mem[0xC883] = 0           # sin escudo
    gif = Gif()

    def contra(q):
        return [k for k in piloto(q, False)]
    fin = toma(g, 900, gif, contra, lambda q: q.mem[0xC900] == 1)
    gif.im, gif.ms = gif.im[-30:], gif.ms[-30:]
    toma(g, 46, gif, lambda q: [])
    gif.guarda(sal, "caida.gif")
    print("   cae", fin)


def golpe(sal):
    g = en_fase(0)
    gif = Gif()
    toma(g, 30, gif, lambda q: [])
    lleno = g.mem[0xC883] * 4 + g.mem[0xC881]
    fin = toma(g, 900, gif, lambda q: piloto(q, False), lambda q: q.mem[0xC883] * 4 + q.mem[0xC881] < lleno)
    gif.im, gif.ms = gif.im[-25:], gif.ms[-25:]
    toma(g, 25, gif, lambda q: [])
    gif.guarda(sal, "escudo.gif")
    print("   golpe", fin)


def ventana(sal):
    g = en_fase(0, invencible=True)
    g.mem[0xC838] = 5
    toma(g, 40, Gif(), lambda q: [])
    gif = Gif()

    def sigue(cuadros):
        for _ in range(cuadros):
            g.corre(1)
            gif.pon(g.foto(), 1)
    g.tecla("ESC")
    sigue(6)
    g.tecla()
    sigue(30)
    for k in ("derecha", "derecha", "derecha", "derecha", "abajo", "derecha", "derecha", "arriba"):
        g.tecla(k)
        sigue(4)
        g.tecla()
        sigue(16)
    g.tecla("ESC")
    sigue(6)
    g.tecla()
    sigue(30)
    gif.guarda(sal, "ventana.gif")


def modos(sal):
    g = Shm()
    g.hasta(0x6DE7)
    gif = Gif()
    for _ in range(40):
        g.corre(1)
        gif.pon(g.foto(), 1)
    g.tecla("espacio")
    g.hasta(0x4C06)
    g.tecla()
    for k in (None, "derecha", "izquierda", "derecha", "izquierda"):
        g.tecla(*([k] if k else []))
        for j in range(30):
            if j == 4:
                g.tecla()
            g.corre(1)
            gif.pon(g.foto(), 1)
    gif.guarda(sal, "modos.gif")


def final(sal):
    """GAME OVER, el nombre y los cinco mejores, con 1.500 puntos puestos para que entre."""
    g = en_fase(0)
    g.mem[0xC833] = 1
    g.mem[0xC938], g.mem[0xC939] = 0xDC, 0x05
    g.mem[0xC93C] = g.mem[0xC93D] = 0xFF                        # que esos puntos no den otra vida
    g.mem[0xC881] = g.mem[0xC882] = g.mem[0xC883] = 0
    toma(g, 1500, Gif(), lambda q: piloto(q, False), lambda q: q.mem[0xC900] == 1)
    g.tecla()
    gif = Gif()

    def hasta(dire, tope=4000, cada=2, mando=None):
        for _ in range(tope // cada):
            g._paradas[0], g._np.value = dire, 1
            g.d.corre(cada)
            g._np.value = 0
            g._mira()
            gif.pon(g.foto(), cada)
            if g._parado.value == dire:
                return True
        return False
    print("   nombre", hasta(0x6B7E))
    guarda(g.foto(), sal, "nombre.png", 2)
    for k in ("derecha", "derecha", "espacio", "derecha", "espacio", "izquierda", "espacio") + ("espacio",) * 5:
        g.tecla(k)
        for _ in range(3):
            g.corre(2)
            gif.pon(g.foto(), 2)
        g.tecla()
        for _ in range(7):
            g.corre(2)
            gif.pon(g.foto(), 2)
    print("   continuar", hasta(0x51E3))
    guarda(g.foto(), sal, "game_over.png", 2)
    for k in ("abajo", "arriba"):
        g.tecla(k)
        for _ in range(3):
            g.corre(2)
            gif.pon(g.foto(), 2)
        g.tecla()
        for _ in range(20):
            g.corre(2)
            gif.pon(g.foto(), 2)
    gif.guarda(sal, "final.gif")
    g.tecla("espacio")
    g.hasta(0x512E)
    g.tecla()
    g.hasta(0x5054)
    print("   sigue en la fase", g.mem[0xC8FB], "vidas", g.mem[0xC833])


def demo(sal):
    """La demostracion repite la grabacion de la ultima partida; al acabar, los cinco mejores."""
    g = en_fase(0, invencible=True)
    toma(g, 260, Gif())
    g.mem[0x41CC] = 0
    g.mem[0xC833], g.mem[0xC8FF], g.mem[0xC901] = 1, 1, 0x27
    g.tecla()
    g.hasta(0x51E3, 0x6B7E)
    n = g.w(0xC8F9)
    g.pulsa("abajo", cuadros=6)
    g.tecla("espacio")
    g.hasta(0x6DE7, 0x4C06, tope=3000)
    g.tecla()
    g.hasta(0x503F, tope=3000)
    gif = Gif()
    toma(g, 200, gif, lambda q: [], salta=2)
    gif.guarda(sal, "demo.gif")
    print("   grabadas %d vueltas; en la demo la nave ha ido a" % (n - 0xDE36), g.mem[0xCC02], s8(g.mem[0xCC03]))


TODO = dict(fases=fases, jefes=jefes, armas=armas, enemigos=enemigos, objetos=objetos, caida=caida, golpe=golpe, ventana=ventana, modos=modos, final=final, demo=demo)
if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for q in sys.argv[2:] or TODO:
        print(q, flush=True)
        TODO[q](sys.argv[1])
