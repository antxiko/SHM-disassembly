/*
 * fmsynth.c - los tres chips de sonido a partir de lo que un motor de MSX les escribe (escrito para Puyo Puyo, de esta serie).
 *
 *   PSG       AY-3-8910 (el del MSX): 3 tonos cuadrados, ruido, envolvente; reloj 1789772,5 Hz.
 *   MSX-MUSIC YM2413 (OPLL): 9 canales FM de 2 operadores, 15 instrumentos de ROM + 1 propio, ritmo.
 *   MSX-AUDIO Y8950: la parte FM (la del YM3526/OPL): 9 canales de 2 operadores, onda seno, ritmo.
 *             (Su ADPCM no: ni el motor de Puyo ni el de Family Stadium escriben los registros 0x07-0x12.)
 *
 * Los dos FM van a su muestreo (3579545 / 72 = 49716 Hz) y la salida se pasa a 44100 Hz.
 *
 * Entrada: registros de 8 bytes: u32 muestra (a 49716 Hz), u8 chip (0 PSG, 1 OPLL, 2 Y8950), u8 registro,
 *          u8 valor, u8 0; ordenados por muestra. Salida: int16 LE mono a 44100 Hz, hasta la muestra pedida.
 * Uso:     fmsynth entrada.bin salida.raw muestras_totales
 *
 * Escrito para este desensamblado. Lo que no sale de una hoja de datos (las tablas de los instrumentos de la
 * ROM del YM2413, los pasos de la envolvente, el ritmo) sigue lo que se sabe de esos chips; se coteja oyendo
 * y midiendo contra la grabacion de openMSX de la misma musica (tools/coteja_fm.py).
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>

#define RELOJ 3579545.0
#define FS (RELOJ / 72.0)          /* 49716 Hz */
#define SALIDA 44100.0
#define PI 3.14159265358979323846

/* ------------------------------------------------------------------ tablas comunes */
/* seno logaritmico + exponencial, como los chips OPL: atenuacion en pasos de 1/256 de 6 dB? -> aqui en dB */
static double seno_tab[1024];
static void tablas(void) {
    for (int i = 0; i < 1024; i++) seno_tab[i] = sin(2 * PI * i / 1024.0);
}
static double db_a_lineal(double db) { return db >= 96.0 ? 0.0 : pow(10.0, -db / 20.0); }

/* ------------------------------------------------------------------ envolvente (OPLL y OPL) */
/* La envolvente va en pasos: OPLL 128 de 0,375 dB (48 dB), OPL 512 de 0,1875 dB (96 dB).  Cada "rate" R
 * (0-63) avanza cada 2^(13 - R/4) muestras con el patron de 8 pasos de R&3 (como en los OPL); con R >= 52
 * avanza cada muestra 1, 2 o 4 pasos. El ataque es exponencial: env -= (env * k) / 8 + 1 aprox. */
static const uint8_t PATRON[4][8] = {
    {0, 1, 0, 1, 0, 1, 0, 1}, {0, 1, 0, 1, 1, 1, 0, 1}, {0, 1, 1, 1, 0, 1, 1, 1}, {0, 1, 1, 1, 1, 1, 1, 1}};

enum { ATAQUE, CAIDA, SOSTEN, SUELTA, CALLADO, AMORTIGUA };

typedef struct {
    /* parametros */
    int am, vib, egt, ksr, mult, ksl, tl, ar, dr, sl, rr, onda;   /* onda: 0 seno, 1 media onda (OPLL DM/DC) */
    /* estado */
    double fase;          /* ciclos */
    int env;              /* 0 = maximo, maxenv = callado */
    int estado;
    double sal[2];        /* las dos ultimas salidas (realimentacion) */
    int llave;
    int reinicia;         /* YM2413: acabo de amortiguar (la fase se reinicia al acabar el portador) */
} Op;

static int pasos_env(int R, uint32_t cuenta, int ataque) {
    if (R <= 0) return 0;
    if (R >= 63) R = 63;
    int rh = R >> 2, rl = R & 3;
    if (rh < 13) {
        int sh = 13 - rh;
        if (cuenta & ((1u << sh) - 1)) return 0;
        return PATRON[rl][(cuenta >> sh) & 7];
    }
    /* rapidas: cada muestra */
    int base = rh == 13 ? 1 : (rh == 14 ? 2 : 4);
    int extra = PATRON[rl][cuenta & 7];
    if (rh >= 15) return ataque ? 64 : 4;
    return base * (1 + extra) / (rh == 13 ? 1 : 1);
}

/* R efectivo: 4 * rate + RKS (rate 0 = nunca) */
static int rate_ef(int rate, int rks) {
    if (rate == 0) return 0;
    int r = 4 * rate + rks;
    return r > 63 ? 63 : r;
}

static void env_paso(Op *o, uint32_t cuenta, int rks, int maxenv, int sl_pasos, int rr_suelta) {
    switch (o->estado) {
    case AMORTIGUA: {        /* YM2413: al pulsar, primero se apaga deprisa (rate 12) y luego ataca */
        o->env += pasos_env(48, cuenta, 0);
        if (o->env >= maxenv) { o->env = maxenv; o->estado = ATAQUE; o->reinicia = 1; }
        break;
    }
    case ATAQUE: {
        int R = rate_ef(o->ar, rks);
        if (R >= 60) { o->env = 0; o->estado = CAIDA; break; }
        int k = pasos_env(R, cuenta, 1);
        if (k) {
            /* ataque exponencial: baja una fraccion de lo que queda */
            int d = (o->env * k) / 16 + 1;
            o->env -= d;
            if (o->env <= 0) { o->env = 0; o->estado = CAIDA; }
        }
        break;
    }
    case CAIDA: {
        int R = rate_ef(o->dr, rks);
        o->env += pasos_env(R, cuenta, 0);
        if (o->env >= sl_pasos) { o->env = sl_pasos; o->estado = SOSTEN; }
        if (o->env >= maxenv) { o->env = maxenv; o->estado = CALLADO; }
        break;
    }
    case SOSTEN: {
        if (!o->egt) {           /* percusivo: sigue cayendo con RR */
            int R = rate_ef(o->rr, rks);
            o->env += pasos_env(R, cuenta, 0);
            if (o->env >= maxenv) { o->env = maxenv; o->estado = CALLADO; }
        }
        break;
    }
    case SUELTA: {
        int R = rate_ef(rr_suelta, rks);
        o->env += pasos_env(R, cuenta, 0);
        if (o->env >= maxenv) { o->env = maxenv; o->estado = CALLADO; }
        break;
    }
    default:
        break;
    }
}

/* ------------------------------------------------------------------ YM2413 */
static const uint8_t OPLL_ROM[19][8] = {
    {0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00}, /* 0 propio */
    {0x71, 0x61, 0x1e, 0x17, 0xd0, 0x78, 0x00, 0x17}, /* 1 violin */
    {0x13, 0x41, 0x1a, 0x0d, 0xd8, 0xf7, 0x23, 0x13}, /* 2 guitarra */
    {0x13, 0x01, 0x99, 0x00, 0xf2, 0xc4, 0x11, 0x23}, /* 3 piano */
    {0x31, 0x61, 0x0e, 0x07, 0xa8, 0x64, 0x70, 0x27}, /* 4 flauta */
    {0x32, 0x21, 0x1e, 0x06, 0xe0, 0x76, 0x00, 0x28}, /* 5 clarinete */
    {0x31, 0x22, 0x16, 0x05, 0xe0, 0x71, 0x00, 0x18}, /* 6 oboe */
    {0x21, 0x61, 0x1d, 0x07, 0x82, 0x81, 0x10, 0x07}, /* 7 trompeta */
    {0x33, 0x21, 0x2d, 0x13, 0xb0, 0x70, 0x00, 0x07}, /* 8 organo */
    {0x61, 0x61, 0x1b, 0x06, 0x64, 0x65, 0x10, 0x17}, /* 9 trompa */
    {0x41, 0x61, 0x0b, 0x18, 0x85, 0xf0, 0x81, 0x07}, /* 10 sintetizador */
    {0x33, 0x01, 0x83, 0x11, 0xea, 0xef, 0x10, 0x04}, /* 11 clave */
    {0x17, 0xc1, 0x24, 0x07, 0xf8, 0xf8, 0x22, 0x12}, /* 12 vibrafono */
    {0x61, 0x50, 0x0c, 0x05, 0xd2, 0xf5, 0x40, 0x42}, /* 13 bajo sintetico */
    {0x01, 0x01, 0x55, 0x03, 0xe9, 0x90, 0x03, 0x02}, /* 14 contrabajo */
    {0x41, 0x41, 0x89, 0x03, 0xf1, 0xe4, 0xc0, 0x13}, /* 15 guitarra electrica */
    {0x01, 0x01, 0x18, 0x0f, 0xdf, 0xf8, 0x6a, 0x6d}, /* ritmo: bombo */
    {0x01, 0x01, 0x00, 0x00, 0xc8, 0xd8, 0xa7, 0x68}, /* ritmo: charles (mod) / caja (port) */
    {0x05, 0x01, 0x00, 0x00, 0xf8, 0xaa, 0x59, 0x55}, /* ritmo: tom (mod) / platillo (port) */
};
static const double MULT_TAB[16] = {0.5, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 12, 12, 15, 15};
static const double KSL_BASE[16] = {0, 18, 24, 27.75, 30, 32.25, 33.75, 35.25, 36, 37.5, 38.25, 39, 39.75, 40.5,
                                    41.25, 42};

static double K_FB = 4095.0 / 1024.0, K_MOD = 4.0;   /* escalas de realimentacion y modulacion (ciclos) */
static double canal_opll[14];          /* lo de cada canal en la ultima muestra: 0-8, bombo, caja, tom, platillo, charles */
static double canal_opl[14];

typedef struct {
    uint8_t r[0x40];
    Op op[9][2];
    uint8_t propio[8];
    uint32_t cuenta;
    uint32_t ruido;
    double am_fase, pm_fase;
} Opll;

static double ksl_db(int ksl_bits, int fnum_alto4, int bloque, int opl) {
    if (!ksl_bits) return 0;
    double v = KSL_BASE[fnum_alto4] - 6.0 * (7 - bloque);
    if (v < 0) v = 0;
    if (opl) { /* OPL: 1 = 3 dB/oct, 2 = 1,5 dB/oct, 3 = 6 dB/oct */
        static const double f[4] = {0, 0.5, 0.25, 1.0};
        return v * f[ksl_bits];
    }
    static const double f[4] = {0, 0.25, 0.5, 1.0};   /* OPLL: 1,5 / 3 / 6 dB/oct */
    return v * f[ksl_bits];
}

static void opll_patch(Opll *c, int ch, int ins, Op *m, Op *p) {
    const uint8_t *t = ins == 0 ? c->propio : OPLL_ROM[ins];
    m->am = t[0] >> 7; m->vib = (t[0] >> 6) & 1; m->egt = (t[0] >> 5) & 1; m->ksr = (t[0] >> 4) & 1; m->mult = t[0] & 15;
    p->am = t[1] >> 7; p->vib = (t[1] >> 6) & 1; p->egt = (t[1] >> 5) & 1; p->ksr = (t[1] >> 4) & 1; p->mult = t[1] & 15;
    m->ksl = t[2] >> 6; m->tl = t[2] & 63;
    p->ksl = t[3] >> 6; p->onda = (t[3] >> 4) & 1; m->onda = (t[3] >> 3) & 1;
    m->ar = t[4] >> 4; m->dr = t[4] & 15; p->ar = t[5] >> 4; p->dr = t[5] & 15;
    m->sl = t[6] >> 4; m->rr = t[6] & 15; p->sl = t[7] >> 4; p->rr = t[7] & 15;
    (void)ch;
}

static int opll_fb(Opll *c, int ins) { return (ins == 0 ? c->propio[3] : OPLL_ROM[ins][3]) & 7; }

static void opll_llave(Op *o, int on) {
    if (on && !o->llave) {
        if (o->estado == CALLADO) { o->estado = ATAQUE; o->fase = 0; }
        else o->estado = AMORTIGUA;
    }
    if (!on && o->llave && o->estado != CALLADO) o->estado = SUELTA;
    o->llave = on;
}

static void opl_llave(Op *o, int on) {
    if (on && !o->llave) { o->estado = ATAQUE; o->fase = 0; }
    if (!on && o->llave && o->estado != CALLADO) o->estado = SUELTA;
    o->llave = on;
}

static void opll_escribe(Opll *c, int reg, int v) {
    reg &= 0x3F;
    if (reg < 8) { c->propio[reg] = v; c->r[reg] = v; return; }
    int antes = c->r[reg];
    c->r[reg] = v;
    if (reg == 0x0E) {
        int ritmo = v & 0x20;
        if (ritmo) {
            opll_llave(&c->op[6][0], v & 0x10); opll_llave(&c->op[6][1], v & 0x10);
            opll_llave(&c->op[7][0], v & 0x01); opll_llave(&c->op[7][1], v & 0x08);
            opll_llave(&c->op[8][0], v & 0x04); opll_llave(&c->op[8][1], v & 0x02);
        } else if (antes & 0x20) {
            for (int k = 6; k < 9; k++) { opll_llave(&c->op[k][0], 0); opll_llave(&c->op[k][1], 0); }
        }
        return;
    }
    if (reg >= 0x20 && reg <= 0x28) {
        int ch = reg - 0x20;
        if (ch >= 6 && (c->r[0x0E] & 0x20)) return;
        int on = (v >> 4) & 1;
        opll_llave(&c->op[ch][0], on);
        opll_llave(&c->op[ch][1], on);
    }
}

static double fase_inc(int fnum, int bloque, int mult, int opl) {
    /* ciclos por muestra a 49716 Hz: OPLL f = fnum * FS * 2^(bloque-19); OPL f = fnum * FS * 2^(bloque-20) */
    return fnum * ldexp(1.0, bloque - (opl ? 20 : 19)) * MULT_TAB[mult];
}

static double op_sal(Op *o, double mod_ciclos, double atten_db) {
    double ph = o->fase + mod_ciclos;
    int i = ((int)floor(ph * 1024.0)) & 1023;
    double s = seno_tab[i];
    if (o->onda && s < 0) s = 0;
    return s * db_a_lineal(atten_db);
}

/* atenuacion de un operador en dB: TL (0,75 dB), KSL, envolvente, AM */
static double opll_att(Op *o, double tl_db, double ksl, double paso_env, double am) {
    return tl_db + ksl + o->env * paso_env + (o->am ? am : 0);
}

static double opll_muestra(Opll *c) {
    /* LFO: AM 3,7 Hz 4,8 dB; PM 6,4 Hz +-14 cents (aprox.) */
    c->am_fase += 3.7 / FS; if (c->am_fase >= 1) c->am_fase -= 1;
    c->pm_fase += 6.4 / FS; if (c->pm_fase >= 1) c->pm_fase -= 1;
    double am = 4.8 * (0.5 - 0.5 * cos(2 * PI * c->am_fase));
    double pm = pow(2.0, (14.0 / 1200.0) * sin(2 * PI * c->pm_fase));
    c->cuenta++;
    if (c->ruido & 1) c->ruido ^= 0x800200;
    c->ruido >>= 1;
    int ritmo = c->r[0x0E] & 0x20;
    double total = 0;
    uint32_t pg_hh = 0, pg_cym = 0;
    for (int k = 0; k < 14; k++) canal_opll[k] = 0;
    for (int ch = 0; ch < 9; ch++) {
        int fnum = c->r[0x10 + ch] | ((c->r[0x20 + ch] & 1) << 8);
        int bloque = (c->r[0x20 + ch] >> 1) & 7;
        int sus = (c->r[0x20 + ch] >> 5) & 1;
        int ins = c->r[0x30 + ch] >> 4, vol = c->r[0x30 + ch] & 15;
        Op *m = &c->op[ch][0], *p = &c->op[ch][1];
        int rit = ritmo && ch >= 6;
        int patch = rit ? 10 + ch : ins;      /* 16, 17, 18 */
        if (rit) {
            const uint8_t *t = OPLL_ROM[patch];
            m->am = t[0] >> 7; m->vib = (t[0] >> 6) & 1; m->egt = (t[0] >> 5) & 1; m->ksr = (t[0] >> 4) & 1; m->mult = t[0] & 15;
            p->am = t[1] >> 7; p->vib = (t[1] >> 6) & 1; p->egt = (t[1] >> 5) & 1; p->ksr = (t[1] >> 4) & 1; p->mult = t[1] & 15;
            m->ksl = t[2] >> 6; m->tl = t[2] & 63; p->ksl = t[3] >> 6; p->onda = (t[3] >> 4) & 1; m->onda = (t[3] >> 3) & 1;
            m->ar = t[4] >> 4; m->dr = t[4] & 15; p->ar = t[5] >> 4; p->dr = t[5] & 15;
            m->sl = t[6] >> 4; m->rr = t[6] & 15; p->sl = t[7] >> 4; p->rr = t[7] & 15;
        } else {
            opll_patch(c, ch, ins, m, p);
        }
        int kc = (bloque << 1) | (fnum >> 8);
        Op *ops[2] = {m, p};
        for (int k = 0; k < 2; k++) {
            Op *o = ops[k];
            int rks = o->ksr ? kc : kc >> 2;
            int suelta = o->egt ? o->rr : 7;
            if (sus) suelta = 5;
            if (rit) suelta = o->rr;
            env_paso(o, c->cuenta, rks, 127, o->sl * 8, suelta);
            if (k == 1 && p->reinicia) m->fase = p->fase = 0;   /* el portador arrastra al modulador */
            o->reinicia = 0;
            double inc = fase_inc(fnum, bloque, o->mult, 0);
            if (o->vib) inc *= pm;
            o->fase += inc;
            o->fase -= floor(o->fase);
        }
        if (ch == 7) pg_hh = (uint32_t)(m->fase * 1024) & 1023;
        if (ch == 8) pg_cym = (uint32_t)(p->fase * 1024) & 1023;
        double ksm = ksl_db(m->ksl, fnum >> 5, bloque, 0), ksp = ksl_db(p->ksl, fnum >> 5, bloque, 0);
        if (!rit) {
            if (m->estado == CALLADO && p->estado == CALLADO) continue;
            int fb = opll_fb(c, ins);
            double fbm = fb ? (m->sal[0] + m->sal[1]) * ldexp(1.0, fb - 9) * K_FB : 0;
            double om = op_sal(m, fbm, opll_att(m, m->tl * 0.75, ksm, 0.375, am));
            m->sal[1] = m->sal[0]; m->sal[0] = om;
            double op = op_sal(p, om * K_MOD, opll_att(p, vol * 3.0, ksp, 0.375, am));
            total += op;
            canal_opll[ch] = op;
        }
    }
    if (ritmo) {
        /* bombo: canal 6, los dos operadores, volumen en 0x36 */
        Op *m = &c->op[6][0], *p = &c->op[6][1];
        int fnum = c->r[0x16] | ((c->r[0x26] & 1) << 8), bloque = (c->r[0x26] >> 1) & 7;
        double ksm = ksl_db(m->ksl, fnum >> 5, bloque, 0), ksp = ksl_db(p->ksl, fnum >> 5, bloque, 0);
        int fb = OPLL_ROM[16][3] & 7;
        double fbm = fb ? (m->sal[0] + m->sal[1]) * ldexp(1.0, fb - 9) * K_FB : 0;
        double om = op_sal(m, fbm, opll_att(m, m->tl * 0.75, ksm, 0.375, am));
        m->sal[1] = m->sal[0]; m->sal[0] = om;
        canal_opll[9] = 2 * op_sal(p, om * K_MOD, opll_att(p, (c->r[0x36] & 15) * 3.0, ksp, 0.375, am));
        total += canal_opll[9];
        /* el ruido "corto" sale de bits de las fases del charles (7 mod) y el platillo (8 port) */
        int hb2 = (pg_hh >> 2) & 1, hb7 = (pg_hh >> 7) & 1, hb3 = (pg_hh >> 3) & 1;
        int cb3 = (pg_cym >> 3) & 1, cb5 = (pg_cym >> 5) & 1;
        int corto = ((hb2 ^ hb7) | hb3) | (cb3 ^ cb5);
        int nb = c->ruido & 1;
        Op *hh = &c->op[7][0], *sd = &c->op[7][1], *tom = &c->op[8][0], *cym = &c->op[8][1];
        int ph;
        /* charles */
        if (hh->estado != CALLADO) {
            ph = corto ? (nb ? 0x2d0 : 0x234) : (nb ? 0x34 : 0xd0);
            canal_opll[13] = 2 * seno_tab[ph] * db_a_lineal((c->r[0x37] >> 4) * 3.0 + hh->env * 0.375);
            total += canal_opll[13];
        }
        /* caja */
        if (sd->estado != CALLADO) {
            int b8 = ((uint32_t)(hh->fase * 1024) >> 8) & 1;
            ph = b8 ? (nb ? 0x300 : 0x200) : (nb ? 0x0 : 0x100);
            canal_opll[10] = 2 * seno_tab[ph] * db_a_lineal((c->r[0x37] & 15) * 3.0 + sd->env * 0.375);
            total += canal_opll[10];
        }
        /* tom */
        if (tom->estado != CALLADO) {
            int fn8 = c->r[0x18] | ((c->r[0x28] & 1) << 8), bl8 = (c->r[0x28] >> 1) & 7;
            canal_opll[11] = 2 * op_sal(tom, 0, (c->r[0x38] >> 4) * 3.0 + ksl_db(tom->ksl, fn8 >> 5, bl8, 0) + tom->env * 0.375);
            total += canal_opll[11];
        }
        /* platillo */
        if (cym->estado != CALLADO) {
            ph = corto ? 0x300 : 0x100;
            canal_opll[12] = 2 * seno_tab[ph] * db_a_lineal((c->r[0x38] & 15) * 3.0 + cym->env * 0.375);
            total += canal_opll[12];
        }
    }
    return total;
}

/* ------------------------------------------------------------------ Y8950 (parte FM, la del OPL) */
static const int OPL_RANURA[32] = {0, 1, 2, 3, 4, 5, -1, -1, 6, 7, 8, 9, 10, 11, -1, -1,
                                   12, 13, 14, 15, 16, 17, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1};
typedef struct {
    uint8_t r[0x100];
    Op op[9][2];
    uint32_t cuenta, ruido;
    double am_fase, pm_fase;
} Opl;

static Op *opl_op(Opl *c, int ranura) {
    /* ranuras 0-17: canal = (r % 3) + 3 * (r / 6), modulador si (r % 6) < 3 */
    int ch = (ranura % 3) + 3 * (ranura / 6);
    return &c->op[ch][(ranura % 6) >= 3];
}

static void opl_escribe(Opl *c, int reg, int v) {
    reg &= 0xFF;
    int antes = c->r[reg];
    c->r[reg] = v;
    int grupo = reg & 0xE0;
    if (grupo >= 0x20 && grupo <= 0x80 && grupo != 0xA0) {
        int r = OPL_RANURA[reg & 0x1F];
        if (r < 0) return;
        Op *o = opl_op(c, r);
        switch (grupo) {
        case 0x20: o->am = v >> 7; o->vib = (v >> 6) & 1; o->egt = (v >> 5) & 1; o->ksr = (v >> 4) & 1; o->mult = v & 15; break;
        case 0x40: o->ksl = v >> 6; o->tl = v & 63; break;
        case 0x60: o->ar = v >> 4; o->dr = v & 15; break;
        case 0x80: o->sl = v >> 4; o->rr = v & 15; break;
        }
        return;
    }
    if (reg >= 0xB0 && reg <= 0xB8) {
        int ch = reg - 0xB0;
        if (ch >= 6 && (c->r[0xBD] & 0x20)) return;
        int on = (v >> 5) & 1;
        opl_llave(&c->op[ch][0], on);
        opl_llave(&c->op[ch][1], on);
        return;
    }
    if (reg == 0xBD) {
        if (v & 0x20) {
            opl_llave(&c->op[6][0], v & 0x10); opl_llave(&c->op[6][1], v & 0x10);
            opl_llave(&c->op[7][0], v & 0x01); opl_llave(&c->op[7][1], v & 0x08);
            opl_llave(&c->op[8][0], v & 0x04); opl_llave(&c->op[8][1], v & 0x02);
        } else if (antes & 0x20) {
            for (int k = 6; k < 9; k++) { opl_llave(&c->op[k][0], 0); opl_llave(&c->op[k][1], 0); }
        }
    }
}

static double opl_muestra(Opl *c) {
    c->am_fase += 3.7 / FS; if (c->am_fase >= 1) c->am_fase -= 1;
    c->pm_fase += 1.0 / 8192; if (c->pm_fase >= 1) c->pm_fase -= 1;     /* OPL: vibrato a FS/8192 = 6,07 Hz */
    double amdb = (c->r[0xBD] & 0x80) ? 4.8 : 1.0;
    double am = amdb * (0.5 - 0.5 * cos(2 * PI * c->am_fase));
    double cents = (c->r[0xBD] & 0x40) ? 14.0 : 7.0;
    double pm = pow(2.0, (cents / 1200.0) * sin(2 * PI * c->pm_fase));
    c->cuenta++;
    if (c->ruido & 1) c->ruido ^= 0x800200;
    c->ruido >>= 1;
    int ritmo = c->r[0xBD] & 0x20;
    double total = 0;
    for (int k = 0; k < 14; k++) canal_opl[k] = 0;
    for (int ch = 0; ch < 9; ch++) {
        int fnum = c->r[0xA0 + ch] | ((c->r[0xB0 + ch] & 3) << 8);
        int bloque = (c->r[0xB0 + ch] >> 2) & 7;
        Op *m = &c->op[ch][0], *p = &c->op[ch][1];
        int nts = (c->r[0x08] >> 6) & 1;
        int kc = (bloque << 1) | ((fnum >> (nts ? 8 : 9)) & 1);
        Op *ops[2] = {m, p};
        for (int k = 0; k < 2; k++) {
            Op *o = ops[k];
            int rks = o->ksr ? kc : kc >> 2;
            env_paso(o, c->cuenta, rks, 511, o->sl == 15 ? 31 * 16 : o->sl * 16, o->rr);
            double inc = fase_inc(fnum, bloque, o->mult, 1);
            if (o->vib) inc *= pm;
            o->fase += inc;
            o->fase -= floor(o->fase);
        }
        if (ritmo && ch >= 6) continue;
        if (m->estado == CALLADO && p->estado == CALLADO) continue;
        double ksm = ksl_db(m->ksl, fnum >> 6, bloque, 1), ksp = ksl_db(p->ksl, fnum >> 6, bloque, 1);
        int fb = (c->r[0xC0 + ch] >> 1) & 7, con = c->r[0xC0 + ch] & 1;
        double fbm = fb ? (m->sal[0] + m->sal[1]) * ldexp(1.0, fb - 9) * K_FB : 0;
        double om = op_sal(m, fbm, m->tl * 0.75 + ksm + m->env * 0.1875 + (m->am ? am : 0));
        m->sal[1] = m->sal[0]; m->sal[0] = om;
        double op = op_sal(p, con ? 0 : om * K_MOD, p->tl * 0.75 + ksp + p->env * 0.1875 + (p->am ? am : 0));
        total += con ? (om + op) : op;
        canal_opl[ch] = con ? (om + op) : op;
    }
    if (ritmo) {
        Op *m = &c->op[6][0], *p = &c->op[6][1];
        int fnum = c->r[0xA6] | ((c->r[0xB6] & 3) << 8), bloque = (c->r[0xB6] >> 2) & 7;
        int fb = (c->r[0xC6] >> 1) & 7, con = c->r[0xC6] & 1;
        double fbm = fb ? (m->sal[0] + m->sal[1]) * ldexp(1.0, fb - 9) * K_FB : 0;
        double om = op_sal(m, fbm, m->tl * 0.75 + ksl_db(m->ksl, fnum >> 6, bloque, 1) + m->env * 0.1875);
        m->sal[1] = m->sal[0]; m->sal[0] = om;
        double op = op_sal(p, con ? 0 : om * K_MOD, p->tl * 0.75 + ksl_db(p->ksl, fnum >> 6, bloque, 1) + p->env * 0.1875);
        total += 2 * op; canal_opl[9] = 2 * op;
        Op *hh = &c->op[7][0], *sd = &c->op[7][1], *tom = &c->op[8][0], *cym = &c->op[8][1];
        uint32_t pg_hh = (uint32_t)(hh->fase * 1024) & 1023, pg_cym = (uint32_t)(cym->fase * 1024) & 1023;
        int hb2 = (pg_hh >> 2) & 1, hb7 = (pg_hh >> 7) & 1, hb3 = (pg_hh >> 3) & 1;
        int cb3 = (pg_cym >> 3) & 1, cb5 = (pg_cym >> 5) & 1;
        int corto = ((hb2 ^ hb7) | hb3) | (cb3 ^ cb5);
        int nb = c->ruido & 1, ph;
        if (hh->estado != CALLADO) {
            ph = corto ? (nb ? 0x2d0 : 0x234) : (nb ? 0x34 : 0xd0);
            canal_opl[13] = 2 * seno_tab[ph] * db_a_lineal(hh->tl * 0.75 + hh->env * 0.1875); total += canal_opl[13];
        }
        if (sd->estado != CALLADO) {
            int b8 = (pg_hh >> 8) & 1;
            ph = b8 ? (nb ? 0x300 : 0x200) : (nb ? 0x0 : 0x100);
            canal_opl[10] = 2 * seno_tab[ph] * db_a_lineal(sd->tl * 0.75 + sd->env * 0.1875); total += canal_opl[10];
        }
        if (tom->estado != CALLADO)
        { canal_opl[11] = 2 * op_sal(tom, 0, tom->tl * 0.75 + tom->env * 0.1875); total += canal_opl[11]; }
        if (cym->estado != CALLADO) {
            ph = corto ? 0x300 : 0x100;
            canal_opl[12] = 2 * seno_tab[ph] * db_a_lineal(cym->tl * 0.75 + cym->env * 0.1875); total += canal_opl[12];
        }
    }
    return total;
}

/* ------------------------------------------------------------------ PSG (AY-3-8910) */
static const double PSG_VOL[16] = {0.0, 0.0137, 0.0205, 0.0291, 0.0423, 0.0618, 0.0847, 0.1369,
                                   0.1691, 0.2647, 0.3527, 0.4499, 0.5704, 0.6873, 0.8482, 1.0};
typedef struct {
    uint8_t r[16];
    double cont[3], ruido_cont, env_cont;
    int salida[3], ruido_bit;
    uint32_t lfsr;
    int env_paso, env_ciclo, env_quieta;
} Psg;

static void psg_escribe(Psg *p, int reg, int v) {
    reg &= 15;
    p->r[reg] = v;
    if (reg == 13) { p->env_paso = 0; p->env_ciclo = 0; p->env_quieta = 0; p->env_cont = 0; }
}

static int psg_env(Psg *p) {
    int f = p->r[13] & 15;
    int sube = (f & 4) != 0;
    if (f < 8) {
        if (p->env_ciclo > 0) return 0;
        return sube ? p->env_paso : 15 - p->env_paso;
    }
    int alterna = (f & 2) != 0, sostiene = (f & 1) != 0;
    if (sostiene && p->env_ciclo > 0) {
        int fin = sube ? 15 : 0;
        if (alterna) fin ^= 15;
        return fin;
    }
    int dir = sube;
    if (alterna && (p->env_ciclo & 1)) dir = !dir;
    return dir ? p->env_paso : 15 - p->env_paso;
}

static double psg_muestra(Psg *p) {
    /* el PSG cuenta a reloj/8 (223721,6 Hz): unos 4,5 pasos por muestra de 49716 Hz */
    double pasos = 1789772.5 / 8.0 / FS;
    for (int c = 0; c < 3; c++) {
        int tp = p->r[2 * c] | ((p->r[2 * c + 1] & 15) << 8);
        if (!tp) tp = 1;
        p->cont[c] += pasos;
        while (p->cont[c] >= tp) { p->cont[c] -= tp; p->salida[c] ^= 1; }
    }
    int np = p->r[6] & 31; if (!np) np = 1;
    p->ruido_cont += pasos / 2.0;
    while (p->ruido_cont >= np) {
        p->ruido_cont -= np;
        int nuevo = (p->lfsr ^ (p->lfsr >> 3)) & 1;
        p->lfsr = (p->lfsr >> 1) | (nuevo << 16);
        p->ruido_bit = p->lfsr & 1;
    }
    int ep = p->r[11] | (p->r[12] << 8); if (!ep) ep = 1;
    p->env_cont += pasos / 2.0;
    while (p->env_cont >= ep) {
        p->env_cont -= ep;
        p->env_paso++;
        if (p->env_paso >= 16) { p->env_paso = 0; p->env_ciclo++; }
    }
    double t = 0;
    for (int c = 0; c < 3; c++) {
        int tono_off = (p->r[7] >> c) & 1, ruido_off = (p->r[7] >> (c + 3)) & 1;
        int tp = p->r[2 * c] | ((p->r[2 * c + 1] & 15) << 8);
        int ton = tono_off || p->salida[c] || tp < 3;
        int rui = ruido_off || p->ruido_bit;
        int v = p->r[8 + c];
        double nivel = (v & 0x10) ? PSG_VOL[psg_env(p)] : PSG_VOL[v & 15];
        t += (ton && rui) ? nivel : 0;
    }
    return t;
}

/* ------------------------------------------------------------------ principal */
typedef struct { uint32_t t; uint8_t chip, reg, val, pad; } Ev;

int main(int argc, char **argv) {
    if (getenv("FM_KFB")) K_FB = atof(getenv("FM_KFB"));
    if (getenv("FM_KMOD")) K_MOD = atof(getenv("FM_KMOD"));
    if (argc < 4) { fprintf(stderr, "uso: fmsynth entrada.bin salida.raw muestras\n"); return 2; }
    tablas();
    FILE *f = fopen(argv[1], "rb");
    if (!f) { perror(argv[1]); return 1; }
    fseek(f, 0, SEEK_END); long n = ftell(f) / 8; fseek(f, 0, SEEK_SET);
    Ev *ev = malloc(n * sizeof(Ev) + 8);
    for (long i = 0; i < n; i++) {
        uint8_t b[8];
        if (fread(b, 1, 8, f) != 8) break;
        ev[i].t = b[0] | b[1] << 8 | b[2] << 16 | (uint32_t)b[3] << 24;
        ev[i].chip = b[4]; ev[i].reg = b[5]; ev[i].val = b[6];
    }
    fclose(f);
    long total = atol(argv[3]);
    static Opll opll; static Opl opl; static Psg psg;
    memset(&opll, 0, sizeof opll); memset(&opl, 0, sizeof opl); memset(&psg, 0, sizeof psg);
    opll.ruido = 1; opl.ruido = 1; psg.lfsr = 1;
    for (int ch = 0; ch < 9; ch++) for (int k = 0; k < 2; k++) {
        opll.op[ch][k].estado = CALLADO; opll.op[ch][k].env = 127;
        opl.op[ch][k].estado = CALLADO; opl.op[ch][k].env = 511;
    }
    psg.r[7] = 0xB8;
    int dir_opll = 0, dir_opl = 0, dir_psg = 0;
    (void)dir_opll; (void)dir_opl; (void)dir_psg;
    FILE *o = fopen(argv[2], "wb");
    long e = 0;
    if (argc > 4) {                      /* un canal solo, a 49716 Hz: "1:3" = OPLL canal 3 */
        int sc = atoi(argv[4]), sk = atoi(strchr(argv[4], ':') + 1);
        for (long t = 0; t < total; t++) {
            while (e < n && ev[e].t <= (uint32_t)t) {
                switch (ev[e].chip) {
                case 0: psg_escribe(&psg, ev[e].reg, ev[e].val); break;
                case 1: if (ev[e].reg < 0x40) opll_escribe(&opll, ev[e].reg, ev[e].val); break;
                case 2: opl_escribe(&opl, ev[e].reg, ev[e].val); break;
                }
                e++;
            }
            psg_muestra(&psg); opll_muestra(&opll); opl_muestra(&opl);
            double y = sc == 1 ? canal_opll[sk] : canal_opl[sk];
            int v = (int)(y * 4095.0);
            int16_t w = (int16_t)(v > 32767 ? 32767 : v < -32768 ? -32768 : v);
            fwrite(&w, 2, 1, o);
        }
        fclose(o);
        return 0;
    }
    double paso_sal = FS / SALIDA, pos = 0;
    double ant = 0, act = 0;
    long nat = 0;
    /* la mezcla: cotejada con openMSX (work/omsx): la cancion 1 por PSG da RMS 849 y por FM-PAC 1130, y canal a
     * canal openMSX da 7,9 veces nuestro YM2413 y 6,9 veces nuestro Y8950 (de ahi el 0,87). Cada version del
     * MP3 lleva luego su ganancia (FM_GPSG / FM_GFM desde tools/musica.py). */
    double G_PSG = 0.42, G_FM = 0.90;
    if (getenv("FM_GPSG")) G_PSG = atof(getenv("FM_GPSG"));
    if (getenv("FM_GFM")) G_FM = atof(getenv("FM_GFM"));
    for (long s = 0; s < (long)(total * SALIDA / FS) + 1; s++) {
        double donde = s * paso_sal;
        while (nat <= (long)donde + 1) {
            while (e < n && ev[e].t <= (uint32_t)nat) {
                switch (ev[e].chip) {
                case 0: psg_escribe(&psg, ev[e].reg, ev[e].val); break;
                case 1: if (ev[e].reg < 0x40) opll_escribe(&opll, ev[e].reg, ev[e].val); break;
                case 2: opl_escribe(&opl, ev[e].reg, ev[e].val); break;
                }
                e++;
            }
            ant = act;
            act = G_PSG * psg_muestra(&psg) + G_FM * (opll_muestra(&opll) + 0.87 * opl_muestra(&opl));
            nat++;
        }
        double fr = donde - floor(donde);
        double y = ant + (act - ant) * fr;
        int v = (int)(y * 12000.0);
        if (v > 32767) v = 32767;
        if (v < -32768) v = -32768;
        int16_t w = (int16_t)v;
        fwrite(&w, 2, 1, o);
        (void)pos;
    }
    fclose(o);
    free(ev);
    return 0;
}
