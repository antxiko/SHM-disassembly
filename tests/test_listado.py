"""Lo que se afirma de SHM, comprobado contra sus bytes, su listado y el juego en marcha."""
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
os.chdir(RAIZ)
import formatos as F  # noqa: E402
from shm_run import Shm, en_fase  # noqa: E402

SHA1 = "4bd4d2aa811c89270aee64d01b9337de5579ba00"
_I = {}


def ins():
    if not _I:
        with open("src/shm.asm", encoding="utf-8") as f:
            for ln in f:
                g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
                if g and not g.group(1).startswith("def"):
                    _I[int(g.group(2), 16)] = re.sub(r"\s+", " ", g.group(1)).strip()
    return _I


def s8(v):
    return v - 256 if v > 127 else v


class ElJuego(unittest.TestCase):
    def test_los_bytes(self):
        self.assertEqual((len(F.juego()), hashlib.sha1(F.juego()).hexdigest()), (34816, SHA1))

    def test_el_guion_de_la_sexta_no_cabe_en_32_KB(self):
        g = F.guion(5)
        self.assertEqual(F.FASES[5] + g[-1][0], 0xC12B)
        self.assertGreater(F.FASES[5] + [x[0] for x in g if x[1] == "jefe"][0], 0xC000)
        self.assertIn(b"\xcd\x21", F.b(0xC12C, 0x6D4))                      # int 21h de MS-DOS

    def test_ni_una_rutina_floja_y_al_45(self):
        r = subprocess.run([sys.executable, "tools/densidad.py", "src/shm.asm"], capture_output=True, text=True).stdout
        self.assertIn("---- 0 rutinas por debajo del 10 %", r)
        self.assertGreaterEqual(float(re.search(r"([\d.]+) %\s*$", r.strip()).group(1)), 45.0)


class LasFases(unittest.TestCase):
    def test_los_jefes_y_los_enemigos(self):
        self.assertEqual([[x[2][0] for x in F.guion(n) if x[1] == "jefe"] for n in range(6)], [[], [0], [], [1], [], [2]])
        salen = {x[2][1] for n in range(6) for x in F.guion(n) if x[1] == "enemigo"}
        self.assertEqual(len(salen), 17)
        # los que sueltan otros: 6 (0x862E), 0x1C (0x8232) y los del jefe (0x6533-0x6577)
        sueltan = {6, 0x1C, 0x1D} | {int(re.match(r"ld c,0?([0-9a-f]+)h", ins()[a])[1], 16) for a in (0x6536, 0x653E, 0x6546, 0x6563, 0x656B, 0x6573)}
        self.assertEqual(set(F.TIPOS) - salen - sueltan, {10, 14, 19, 21, 23})
        self.assertEqual(ins()[0x8388], "ret")

    def test_como_se_mueve_cada_uno(self):
        """Cada rutina, ejecutada una vez en cada tramo (3 lejos, 0 cerca) con la nave a un lado: hacia donde va."""
        esperado = {1: "    ", 4: "  ^ ", 11: "n   ", 13: "<>>n", 15: "nv>>", 16: "nnnn", 18: "nn^v", 25: "<^>n", 26: "<^>n", 27: "<^>n", 9: "  nn"}
        g = en_fase(0)
        g.hasta(0x5123)
        base = g.guarda()
        for t, e in esperado.items():
            sale = ""
            for tramo in (3, 2, 1, 0):
                g.repon(base)
                m = g.mem
                for a, v in ((0xCC02, 0x20), (0xCC03, 0xD0), (0xCD02, t), (0xCD03, 0), (0xCD04, 0x60), (0xCD07, 0x20), (0xCD08, 0x78), (0xCD09, tramo * 64 + 40), (0xCD0F, tramo), (0xC200, 0xCD), (0xC203, 0x00), (0xC204, 0x18), (0xC205, 0xFE)):
                    m[a] = v
                r = F.tipo(t)["rutina"]
                m[0xC201], m[0xC202] = r & 255, r >> 8
                g.z.pc, g.z.sp, g.z.iff = 0xC200, 0xEF00, 0
                g.hasta(0xC203)
                dy, dx = m[0xCD04] - 0x60, s8(m[0xCD07]) - 0x20
                sale += {(0, 0): " ", (8, 0): "^", (-8, 0): "v", (0, 8): ">", (0, -8): "<", (-4, -2): "n"}[(dy, dx)]
            self.assertEqual(sale, e, t)


class LaPartida(unittest.TestCase):
    def test_vidas_y_escudo(self):
        self.assertEqual([ins()[a] for a in (0x4CC3, 0x5240, 0x6A3D)], ["ld a,003h", "ld de,000c8h", "ld hl,001f4h"])
        g = en_fase(0)
        g.hasta(0x5123)

        def golpe():
            m = g.mem
            m[0xC882] = m[0xC881]                                            # 0x5066: la barra se pinta en cada vuelta
            for a, v in ((0xCD02, 1), (0xCD03, 0), (0xCD04, m[0xCC02]), (0xCD07, m[0xCC03]), (0xCD09, 0), (0xC200, 0xCD), (0xC201, 0x76), (0xC202, 0x5E), (0xC203, 0), (0xC204, 0x18), (0xC205, 0xFE)):
                m[a] = v
            g.z.pc, g.z.sp, g.z.iff = 0xC200, 0xEF00, 0
            g.hasta(0xC203)
            return g.z.f & 1
        self.assertEqual([golpe() for _ in range(5)], [0, 0, 0, 0, 1])      # cuatro golpes, y al quinto cae
        g.mem[0xC900], g.mem[0x41CC] = 0, 1
        self.assertEqual(golpe(), 0)                                         # con el interruptor, nada

    def test_nadie_toca_el_interruptor(self):
        self.assertEqual([a for a, t in ins().items() if "041cch" in t or "escribe" == t], [0x5E77])
        self.assertEqual(F.b(0x41CC)[0], 0)

    def test_la_ventana_mejora_el_arma(self):
        g = en_fase(0)
        g.hasta(0x5123)
        self.assertEqual((g.mem[0xC841], g.mem[0xC842]), (14, 14))
        g.tecla("ESC")
        g.hasta(0x4DD9)
        g.tecla()
        g.corre(6)
        g.tecla("ESC")
        g.hasta(0x4DEF)
        self.assertEqual((g.mem[0xC841], g.mem[0xC842]), (16, 16))

    def test_la_demostracion_repite_la_partida(self):
        g = en_fase(0)
        for k in range(60):
            g.tecla(*(["derecha"] if k % 9 < 5 else ["arriba", "espacio"]))
            g.hasta(0x5123)
        n = g.w(0xC8F9) - 0xDE36
        grabado = bytes(g.mem[0xDE36:0xDE36 + n])
        self.assertGreaterEqual(n, 60)
        self.assertGreater(len(set(grabado)), 1)
        g.tecla()
        g.z.pc, g.z.sp = 0x49C6, 0xF000                                      # al titulo, sin tocar nada
        g.hasta(0x503F, tope=3000)
        g.hasta(0x5051)
        self.assertEqual(g.z.a, grabado[0])

    def test_la_ruleta_de_los_objetos(self):
        self.assertEqual([ins()[a] for a in (0x671B, 0x6723, 0x6726, 0x6727)], ["cp 00fh", "ld a,(0c800h)", "inc a", "ld (0c8edh),a"])


class LosJefes(unittest.TestCase):
    def test_golpes_de_regalo(self):
        """Tras un acierto que baja la barra, B queda estropeado y el bucle se sale de las cinco fichas."""
        from piloto import al_jefe, piloto
        g = al_jefe(1)
        while g.mem[0xC89E] != 1:
            g.hasta(0x5123)
        dentro = fuera = 0
        for _ in range(1500):
            g.tecla(*piloto(g))
            while g.hasta(0x641E, 0x5123) == 0x641E:
                hl = g.z.h << 8 | g.z.l
                dentro, fuera = dentro + (hl < 0xCC7A), fuera + (hl >= 0xCC7A)
            if g.mem[0xC8DA] == 1:
                break
        self.assertEqual((g.mem[0xC8DA], dentro, fuera), (1, 25, 5))


class ElSonido(unittest.TestCase):
    def test_los_tics(self):
        from sonidos import TODOS, corre, direccion
        for n in TODOS:
            _, vuelve, una = corre(n)
            leidos = F.pista(direccion(n))
            self.assertLessEqual(abs(una - leidos[1]), 4, n)
            self.assertEqual(vuelve, leidos[2], n)

    def test_los_efectos_que_nadie_pide(self):
        i = sorted(ins().items())
        piden = set()
        for k, (a, t) in enumerate(i):
            if re.match(r"(call|jp|jr) (\w+,)?suena$", t) or a == 0x7122:
                for b, u in i[max(0, k - 4):k]:
                    m = re.match(r"ld a,0?([0-9a-f]+)h$", u)
                    if m:
                        piden.add(int(m[1], 16))
        self.assertEqual(piden & {1, 2, 3, 4, 5, 6, 7, 8}, {1, 3, 5, 7, 8})


if __name__ == "__main__":
    unittest.main()
