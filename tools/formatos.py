#!/usr/bin/env python3
"""Los datos de SHM, leidos de sus bytes: comprimidos, enemigos, objetos, armas, jefes, guiones y musicas."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_J = None


def juego():
    global _J
    if _J is None:
        with open(os.path.join(RAIZ, "shm.rom"), "rb") as f:
            _J = f.read()
    return _J


def b(a, n=1):
    return juego()[a - 0x4000:a - 0x4000 + n]


def w(a):
    x = b(a, 2)
    return x[0] | x[1] << 8


def descomprime(a):
    """0x7124: 1 v n repite v n veces, 1 0 0 acaba. (los datos, la direccion de detras)."""
    o = bytearray()
    while True:
        c = b(a)[0]
        a += 1
        if c != 1:
            o.append(c)
            continue
        v, n = b(a, 2)
        a += 2
        if not (v or n):
            return bytes(o), a
        o += bytes([v]) * (n or 256)


# tipo -> como se mueve (las rutinas de 0x821C a 0x8502)
TIPOS = range(1, 30)


def tipo(t):
    """La ficha del enemigo t (0x8108): rutina, dibujo, puntos, color y que dibujo toca en cada paso."""
    r, f = w(0x8108 + 4 * (t - 1)), w(0x810A + 4 * (t - 1))
    x = b(f, 12)
    return dict(tipo=t, rutina=r, ficha=f, dibujo=x[0] | x[1] << 8, puntos=x[2], color=x[3], pasos=list(x[4:12]))


def color(fase, orden):
    """El color con que sale un enemigo (0x5D1A): por fase y segun la orden del guion, de 1 a 4."""
    return b(0xB1DF + 4 * fase + orden - 1)[0]


FASES = [0xB505, 0xB711, 0xB946, 0xBB25, 0xBD00, 0xBF28]


def guion(n):
    """La fase n (0-5), como la lee 0x67DC: [(desplazamiento, orden, datos)]."""
    a0 = a = FASES[n]
    out = []
    while True:
        c, o = b(a)[0], a - a0
        if c == 0:
            return out + [(o, "fin", ())]
        if c == 0xFF:
            out.append((o, "jefe", (b(a + 1)[0],)))
            a += 2
        elif c == 0xFE:
            out.append((o, "repite", tuple(b(a + 1, 2))))
            a += 3
        elif c < 5:
            t, y, x = b(a + 1, 3)
            out.append((o, "enemigo", (c, t, y, x - 256 if x > 127 else x)))
            a += 4
        else:
            out.append((o, "mueve", (c - 5,)))
            a += 1


ARMAS = [(0, "NORMAL"), (1, "BEAM"), (2, "LASER"), (3, "LASER2"), (4, "MEGA"), (10, "BOMB"), (11, "BOMB2"), (12, "BOMBZ"), (13, "BOMBES"), (14, "BOMBER")]
DIBUJO_ARMA = {0: 0x8825, 1: 0x88A5, 2: 0x8925, 3: 0x8A25, 4: 0x8AA5, 6: 0x8C25, 10: 0x89A5, 11: 0x89A5, 12: 0x8B25, 13: 0x8B25, 14: 0x8BA5}      # 0x5A8C
OBJETOS = ["DEAD", "SPEED", "WEAPON", "SHILED", "1 UP"]


def pista(a):
    """Una pista (0x7572): [(tic, orden, valores)] y los tics hasta el final. Ritmo de salida, 150 o 400."""
    musica = a in [w(0x7ECE + 2 * i) for i in range(7)]
    ritmo, falta, tic, out = (150, 1, 0, []) if musica else (400, 0, 0, [])
    while True:
        falta -= ritmo
        while falta < 0:
            espera = None
            while espera is None:
                c = b(a)[0]
                a += 1
                if c == 0xFE:
                    return out, tic + 1, b(a)[0] == 0xFD or any(x[1] == "FD" for x in out)
                if c == 0xFF:
                    espera = b(a)[0] * 64
                    a += 1
                elif c == 0xF1:
                    ritmo = w(a)
                    a += 2
                    falta = 0
                elif c in (0xF7, 0xFB):
                    pass
                elif c == 0xFD:
                    out.append((tic, "FD", ()))
                elif c > 0xF1:
                    out.append((tic, "%02X" % c, (b(a)[0],)))
                    a += 1
                elif c >= 0xC0:
                    espera = (c & 63) * 64
                else:
                    out.append((tic, "nota", (c >> 6, c & 63)))
            falta += espera
        tic += 1


if __name__ == "__main__":
    for n in range(6):
        g = guion(n)
        print(n + 1, len([x for x in g if x[1] == "enemigo"]), [x[2] for x in g if x[1] == "jefe"], sorted({x[2][1] for x in g if x[1] == "enemigo"}), g[-1])
    for t in TIPOS:
        print({k: ("%04X" % v if k in ("rutina", "ficha", "dibujo") else v) for k, v in tipo(t).items()})
