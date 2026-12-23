#!/usr/bin/env python3
"""Escribe docs/*.md y docs/es/*.md. Las tablas salen de los datos del juego (tools/formatos.py); la prosa, de
tools/contenido_paginas.py y tools/contenido_paginas_en.py.

Uso: paginas_web.py
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402


def im(es):
    return "../imagenes/" if es else "imagenes/"


def audio(es, n):
    return '<audio controls src="%ssonido_%02X.mp3"></audio>' % ("../audio/" if es else "audio/", n)


# lo que hace cada tipo que sale en las fases, leido en su rutina
QUE = {
    1: ("La bola. Va recta y muy deprisa", "The ball. Straight and very fast"),
    2: ("Vuela en cuadrado y dispara", "Flies in a square and fires"), 3: ("Lo mismo, girando al revés", "The same, turning the other way"),
    4: ("Va recto, sube cuando ya se acerca y dispara", "Goes straight, climbs as it gets closer and fires"), 5: ("Persigue a la nave y dispara", "Chases the ship and fires"),
    7: ("Va por el suelo, persigue a la nave de lado y suelta bolas", "Goes along the ground, chases the ship sideways and lets balls go"),
    8: ("Se aparta hacia un lado en dos tramos y dispara", "Moves aside in two stretches and fires"),
    9: ("Va recto y, al acercarse, persigue a la nave; dispara", "Goes straight and, once near, chases the ship; fires"),
    11: ("Persigue a la nave y dispara mientras está lejos; luego va recto", "Chases the ship and fires while it is far away; then goes straight"),
    13: ("A la izquierda, a la derecha y al final a por la nave; dispara", "Left, right and at the ship in the end; fires"),
    15: ("Persigue a la nave de lejos, luego baja y se va a la derecha; dispara", "Chases the ship from afar, then goes down and off to the right; fires"),
    16: ("El lento: persigue a la nave todo el camino y dispara", "The slow one: chases the ship all the way and fires"),
    17: ("Como el que va por el suelo, con otro dibujo", "Like the one along the ground, with another drawing"),
    18: ("Persigue a la nave de lejos, luego sube y al final baja; dispara", "Chases the ship from afar, then climbs and finally drops; fires"),
    25: ("A la izquierda, arriba, a la derecha y a por la nave; dispara", "Left, up, right and at the ship; fires"),
    26: ("Lo mismo", "The same"), 27: ("Lo mismo", "The same")}


def t_enemigos(es):
    out = ["| Tipo | De cerca a lejos | En marcha | Qué hace | Fases | Puntos |" if es else "| Type | Near to far | On the move | What it does | Stages | Points |", "|---|---|---|---|---|---|"]
    donde = {}
    for n in range(6):
        for _, q, v in F.guion(n):
            if q == "enemigo":
                donde.setdefault(v[1], set()).add(n + 1)
    assert sorted(donde) == sorted(QUE)
    for t in sorted(QUE):
        out.append("| %d | ![%d](%stipo_%02d.png) | ![%d](%senemigo_%02d.gif) | %s | %s | %d |" % (t, t, im(es), t, t, im(es), t, QUE[t][not es], ", ".join(map(str, sorted(donde[t]))), F.tipo(t)["puntos"] * 100))
    return "\n".join(out)


def t_fases(es):
    out = []
    for n in range(6):
        g = F.guion(n)
        e = sum(1 for x in g if x[1] == "enemigo")
        j = any(x[1] == "jefe" for x in g)
        out += ["## %s %d" % ("Fase" if es else "Stage", n + 1), "", "%d %s%s." % (e, "enemigos" if es else "enemies", (" y un jefe" if es else " and a boss") if j else ""), "",
                "[![%s](%sguion_%d.png)](%sguion_%d.png)" % ("El guion" if es else "The script", im(es), n + 1, im(es), n + 1), "",
                "![%s](%sfase_%d.gif) ![%s](%shorizonte_%d.png)" % ("Jugada" if es else "Played", im(es), n + 1, "El horizonte" if es else "The horizon", im(es), n + 1), ""]
    return "\n".join(out)


ALCANCE = {0: 16, 1: 17, 2: 19, 3: 21, 4: 23, 10: 16, 11: 17, 12: 19, 13: 21, 14: 23}
ATRAVIESA = {1, 3, 11, 13}


def t_armas(es):
    out = ["| | Arma | De cerca a lejos | En marcha | Ancho | Atraviesa |" if es else "| | Weapon | Near to far | In use | Width | Goes through |", "|---|---|---|---|---|---|"]
    for a, nom in F.ARMAS:
        out.append("| %s | %s | ![%s](%sdibujo_%s.png) | ![%s](%sarma_%s.gif) | %d | %s |" % ("A" if a < 10 else "B", nom, nom, im(es), nom.lower(), nom, im(es), nom.lower(), ALCANCE[a], ("sí" if es else "yes") if a in ATRAVIESA else "no"))
    return "\n".join(out)


MUSICAS = {0x80: ("Elegir el modo", "Choosing the mode"), 0x85: ("Las fases", "The stages"), 0x86: ("Los jefes", "The bosses"), 0x84: ("La nave cae", "The ship goes down"), 0x82: ("GAME OVER", "GAME OVER"),
           0x81: ("Escribir el nombre", "Writing the name"), 0x83: ("La ventana de armas", "The weapon window")}
EFECTOS = {1: ("Coger un objeto", "Picking up an item"), 2: None, 3: ("Un enemigo derribado", "An enemy shot down"), 4: None, 5: ("Soltar una bomba, y un golpe en el escudo", "Letting a bomb go, and a hit on the shield"), 6: None,
           7: ("El disparo normal", "The normal shot"), 8: ("Las demás armas", "The other weapons")}


def t_sonidos(D, es):
    out = ["| N.º | Cuándo suena | |" if es else "| No. | When it plays | |", "|---|---|---|"]
    for k, q in D.items():
        out.append("| %s | %s | %s |" % ("0x%02X" % k if k > 9 else k, q[not es] if q else ("**No lo pide nadie**" if es else "**Nobody asks for it**"), audio(es, k)))
    return "\n".join(out)


TEXTOS = [("PUSH SPACE KEY", "Pulsa la barra espaciadora", ""), ("ALL RIGHTS RESERVED", "Todos los derechos reservados", ""), ("MODE SELECT", "Elige el modo", ""), ("UP, DOWN", "Arriba, abajo", ""),
          ("HI SCORE, SCORE", "Récord, puntuación", ""), ("POWER", "Potencia: la barra de la ráfaga", "the bar for the burst of shots"), ("SHILED", "Escudo; debería decir SHIELD", "should read SHIELD"),
          ("MESSAGE", "Mensajes", ""), ("STAGE, ROUND", "Fase, vuelta", ""), ("ALART", "Alerta; debería decir ALERT", "should read ALERT"), ("ITEM", "Objeto", ""),
          ("DEAD, SPEED, WEAPON, SHILED, 1 UP", "Muertos, velocidad, arma, escudo, una vida más", ""), ("BOSS", "Jefe", ""), ("WEAPON SELECT, LEVEL, SPEED", "Elige arma, nivel, velocidad", ""),
          ("NORMAL, BEAM, LASER, LASER2, MEGA", "Normal, rayo, láser, láser 2, mega", ""), ("BOMB, BOMB2, BOMBZ, BOMBES, BOMBER", "Bomba, bomba 2, y tres variaciones de la palabra", "three plays on the word bomb at the end"),
          ("DEMO", "Demostración", ""), ("GAME OVER, CONTINUE, END", "Fin de la partida, continuar, terminar", ""), ("INPUT YOUR NAME", "Escribe tu nombre", ""), ("SCORE BEST 5, NAME", "Las cinco mejores puntuaciones, nombre", "")]


def t_textos(es):
    if es:
        return "\n".join(["| Texto | Traducción |", "|---|---|"] + ["| %s | %s |" % (a, c) for a, c, _ in TEXTOS])
    return "\n".join(["| Text | Note |", "|---|---|"] + ["| %s | %s |" % (a, n) for a, _, n in TEXTOS])


TABLAS = dict(ENEMIGOS=t_enemigos, FASES=t_fases, ARMAS=t_armas, TEXTOS=t_textos, MUSICAS=lambda es: t_sonidos(MUSICAS, es), EFECTOS=lambda es: t_sonidos(EFECTOS, es))


def cifras(t, es):
    import contenido_web as W
    for k in ("CODIGO", "DATOS", "INSTRUCCIONES", "COMENTARIOS", "RUTINAS"):
        n = f"{getattr(W, k):,}"
        t = t.replace("%" + k + "%", n.replace(",", ".") if es else n)
    return t.replace("%DENSIDAD%", W.densidad("es" if es else "en"))


def en_fila(t):
    """Dos o mas imagenes en la misma linea, en una tabla: una al lado de otra."""
    out = []
    for ln in t.split("\n"):
        ims = re.findall(r"!\[[^\]]*\]\([^)]+\)", ln)
        if len(ims) > 1 and ln.strip() == " ".join(ims):
            ln = "| %s |\n|%s\n| %s |" % (" | ".join(" " for _ in ims), "---|" * len(ims), " | ".join(ims))
        out.append(ln)
    return "\n".join(out)


def main():
    from contenido_paginas import ES
    from contenido_paginas_en import EN
    for d, T, es in (("docs/es", ES, True), ("docs", EN, False)):
        os.makedirs(d, exist_ok=True)
        for n, t in T.items():
            for m, f in TABLAS.items():
                if "{{%s}}" % m in t:
                    t = t.replace("{{%s}}" % m, f(es))
            t = cifras(t, es)
            assert "{{" not in t, n
            with open(os.path.join(d, n + ".md"), "w", encoding="utf-8", newline="\n") as fh:
                fh.write(en_fila(t).strip("\n") + "\n")
    print("paginas escritas")


if __name__ == "__main__":
    main()
