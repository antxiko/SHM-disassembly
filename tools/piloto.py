"""Quien juega en los videos y en las pruebas, con las reglas del listado: la nave se pone a la altura (0xCC02) y al lado (0xCC03) del
enemigo mas cercano que venga de frente y dispara; delante del jefe carga la rafaga (0x58D0), se queda en el centro, que es donde esta
el punto debil (0x640A), y sube y baja para no gastar los disparos en los suyos."""
import formatos as F
from shm_run import Shm, en_fase

VUELTA = 0x5123
Shm.pulsado = False
s8 = lambda v: v - 256 if v > 127 else v                      # noqa: E731


def boca(g):
    """Vueltas que faltan para que el jefe abra la boca (el dibujo 0 de su orden, 0xB1CA; cambia cada ocho)."""
    m, a = g.mem, F.w(0xB1C4 + 2 * g.mem[0xC8A1])
    o = []
    while F.b(a + len(o))[0] != 0xFF:
        o.append(F.b(a + len(o))[0])
    return next(m[0xC89F] + 8 * j for j in range(len(o) + 1) if o[(m[0xC8DF] + j) % len(o)] == 0)


def piloto(g, dispara=True, bomba=False):
    """Las teclas de esta vuelta."""
    m, t = g.mem, []
    y, x = m[0xCC02], s8(m[0xCC03])
    obj = None
    if m[0xC89E]:                                             # el jefe: la altura no cuenta (0x640A); arriba y abajo, lejos de sus tiros
        obj = (0x90 if g.cuadro // 90 % 2 else 0x18, 0)
    elif m[0xCC14] not in (0, 255):                           # un objeto que coger
        obj = (m[0xCC16], s8(m[0xCC19]))
    else:
        c = [(m[a + 7], m[a + 2], s8(m[a + 5])) for a in range(0xCC7A, 0xCD02, 17) if m[a] not in (0, 255, 6, 0x1D) and 24 < m[a + 7] < 220]
        if c:
            obj = min(c)[1:]
    if obj:
        dy, dx = max(0x14, min(0x94, obj[0])) - y, max(-0x4E, min(0x4E, obj[1])) - x
        if abs(dy) > 2:
            t.append("arriba" if dy > 0 else "abajo")
        if abs(dx) > 2:
            t.append("derecha" if dx > 0 else "izquierda")
    if m[0xC832]:                                             # MODE 2: arriba y abajo, al reves
        t = [{"arriba": "abajo", "abajo": "arriba"}.get(k, k) for k in t]
    if dispara and m[0xC848] == 0 or dispara and not g.pulsado:     # soltar y volver a pulsar: si se mantiene, uno cada 64 vueltas
        t.append("espacio")
    if m[0xC89E]:                                             # con el jefe: la rafaga, cargada y a tiempo de llegar con la boca abierta
        t = [k for k in t if k != "espacio"]
        if dispara and m[0xC880] >= 3 and 16 <= boca(g) <= 18:
            t.append("espacio")
    g.pulsado = "espacio" in t
    if bomba:
        t.append("bomba")
    return t


def al_jefe(n):
    """La fase n (1, 3 o 5) con el guion puesto justo donde llama al jefe."""
    g = en_fase(n, invencible=True)
    o = [x[0] for x in F.guion(n) if x[1] == "jefe"][0]
    g.mem[0xC890], g.mem[0xC891] = o & 255, o >> 8
    return g
