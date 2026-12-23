"""EL CONTENIDO de la web de este juego: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui. Las cifras estan
medidas sobre los listados y tests/test_web.py comprueba que siguen siendo esas.
"""

NOMBRE = "SHM"
EDITOR = "Namcot"
ANIO = 1989
REPOSITORIO = "https://github.com/antxiko/SHM-disassembly"
SHA1 = "4bd4d2aa811c89270aee64d01b9337de5579ba00"          # shm.rom

CODIGO = 15402
DATOS = 19414
RUTINAS = 1157
INSTRUCCIONES = 7926
COMENTARIOS = 3740


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>SHM</em> es de Namco; lo public&oacute; Namcot en su disquete <em>Disk NG 2</em>, para MSX. Todos los derechos sobre el "
          "juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y el juego no "
          "se distribuye.",
    "en": "<em>SHM</em> belongs to Namco; it was published by Namcot on its <em>Disk NG 2</em> floppy, for the MSX. All rights in the "
          "game remain with their holders. This is preservation, study and documentation work, and the game is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="SHM - desensamblado comentado",
        claim="El juego de naves en perspectiva que Namcot meti&oacute; en un disquete, desmontado y comentado: las seis fases enteras, los "
              "17 enemigos en movimiento, los tres jefes y c&oacute;mo se les vence, las diez armas y los quince sonidos. Y un interruptor "
              "para no morir, golpes de regalo contra los jefes y un enemigo que nunca sale.",
        ficha=["Namcot - <b>1989</b>", "Del disquete <b>Disk NG 2</b>", "<b>34 KB</b>", "<b>MSX</b>", "Volcado <b>4bd4d2aa...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen sale de <b>leer los bytes del juego</b> o de <b>ejecutarlo</b> en un "
              "emulador propio.",
    ),
    "en": dict(
        titulo="SHM - commented disassembly",
        claim="The into-the-screen shooter Namcot put on a floppy disk, taken apart and commented: the six stages in full, the 17 enemies "
              "on the move, the three bosses and how to beat them, the ten weapons and the fifteen sounds. Plus a switch for not dying, "
              "free hits on the bosses and an enemy that never comes out.",
        ficha=["Namcot - <b>1989</b>", "From the <b>Disk NG 2</b> floppy", "<b>34 KB</b>", "<b>MSX</b>", "Dump <b>4bd4d2aa...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture comes from <b>reading the bytes of the game</b> or <b>running it</b> on "
              "our own emulator.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida", "controls, shield, scoring and the demo", "los mandos, el escudo, los puntos y la demostraci&oacute;n"),
     ("THE-STAGES.html", "LAS-FASES.html", "The stages", "Las fases", "all six in full, the ground and the horizon", "las seis enteras, el suelo y el horizonte"),
     ("THE-ENEMIES.html", "LOS-ENEMIGOS.html", "The enemies", "Los enemigos", "all 17, on the move, and their shots", "los 17, en movimiento, y sus disparos"),
     ("THE-BOSSES.html", "LOS-JEFES.html", "The bosses", "Los jefes", "the three of them and how to beat them", "los tres y c&oacute;mo se les vence"),
     ("THE-WEAPONS.html", "LAS-ARMAS.html", "The weapons", "Las armas", "ten weapons and five items", "diez armas y cinco objetos"),
     ("THE-GRAPHICS.html", "LOS-DIBUJOS.html", "The graphics", "Los dibujos", "the ship, the letters and the screens", "la nave, las letras y las pantallas"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos", "everything it says", "todo lo que dice, traducido"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido", "7 tunes and 8 effects, in MP3", "7 m&uacute;sicas y 8 efectos, en MP3")],
    [("SECRETS.html", "SECRETOS.html", "Secrets and bugs", "Secretos y fallos", "the switch, the free hits and the enemy nobody has seen", "el interruptor, los golpes de regalo y el enemigo que nadie ha visto")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro", "where it comes from, one turn of the game and how to rebuild it", "de d&oacute;nde sale, una vuelta del juego y c&oacute;mo rehacerlo")],
]

LOGOTIPO = "logotipo.png"
VIEJAS = {}
