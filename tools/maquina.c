/* Un MSX minimo para ejecutar SHM: Z80 por ciclos, tres ranuras (BIOS 0, MSX-MUSIC 2, RAM 3), disquete por las funciones
   del BDOS con sus errores, la VRAM y los registros del VDP en los modos del MSX1, y registro de lo que se escribe al PSG y al
   YM2413. La BIOS no esta: sus entradas se atrapan por direccion y la que falte para. Lo usa tools/shm_run.py con ctypes. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef int64_t i64;
#define EXP __declspec(dllexport)
#define CICLOS_LINEA 228
#define LINEAS 262
EXP u8 ram[65536], vram[131072], vr[64], pal[16][3], psg[16], teclas[16];
EXP int stick[3], boton[5], con_fm = 0, con_v9958 = 0;
EXP u8 disco[737280];
EXP int malo = -1, malo_codigo = 4;                 /* un sector que da error, y cual (4 = CRC de los datos) */
EXP char dicho[4096]; EXP int n_dicho;               /* lo escrito con la funcion 9 del BDOS */
EXP int tms = 0;                                    /* 1: un TMS9918, que solo mira 3 bits del numero de registro */
static u8 fila_t;
EXP int leidos[1024], n_leidos;                     /* sector << 8 | cuantos, de cada lectura */
EXP i64 reloj, cuadro;
EXP u32 sonido[1 << 20]; EXP int n_sonido;          /* cuadro << 16 | chip << 15.. : ver apunta() */
EXP u32 sonido_t[1 << 20];
EXP int paradas[64], n_paradas, parado, desconocida = -1;
EXP u8 fue[65536];                                   /* RAM ejecutada */
EXP struct { u16 pc, sp, ix, iy; u8 a, f, b, c, d, e, h, l; u8 a2, f2, b2, c2, d2, e2, h2, l2; u8 iff, im, halt, r; } z;
static u8 a8 = 0, psgr, fmr, opr;
static u8 med, hay_med, palm, hay_palm; static u32 vdir; static u8 vf; static i64 libre;
static int hm, hx, hy, hnx, hny, hi_, hix, hiy;      /* HMMC / LMMC en marcha */

static void apunta(int chip, int reg, int v) {
    if (n_sonido < (1 << 20)) { sonido_t[n_sonido] = (u32)reloj; sonido[n_sonido++] = chip << 16 | reg << 8 | v; }
}
static int pag(u16 d) { return a8 >> (d >> 14) * 2 & 3; }
static u8 lee_r(int s, u16 d) {
    s &= 3;
    if (s == 3) return ram[d];
    if (s == 2 && con_fm && d >= 0x4018 && d < 0x4020) return "APRLOPLL"[d - 0x4018];
    if (s == 0 && (d == 6 || d == 7)) return 0x98;
    return 0xFF;
}
static void pon_r(int s, u16 d, u8 v) {
    s &= 3;
    if (s == 3) ram[d] = v;
}
static u8 rd(u16 d) { return lee_r(pag(d), d); }
static void wr(u16 d, u8 v) { pon_r(pag(d), d, v); }
static u16 rd16(u16 d) { return rd(d) | rd(d + 1) << 8; }
static void wr16(u16 d, u16 v) { wr(d, v); wr(d + 1, v >> 8); }

/* ---------------------------------------------------------------- V9938 */
static int R2(int a) { return vr[a] | vr[a + 1] << 8; }
static u8 punto(int x, int y) { u8 b = vram[((y & 1023) * 128 + ((x & 255) >> 1)) & 0x1FFFF]; return x & 1 ? b & 15 : b >> 4; }
static void ponp(int x, int y, u8 c, int op) {
    if ((op & 8) && !c) return;
    u8 *p = &vram[((y & 1023) * 128 + ((x & 255) >> 1)) & 0x1FFFF], d = x & 1 ? *p & 15 : *p >> 4;
    switch (op & 7) { case 1: c &= d; break; case 2: c |= d; break; case 3: c ^= d; break; case 4: c = ~c & 15; }
    *p = x & 1 ? (*p & 0xF0) | (c & 15) : (*p & 15) | c << 4;
}
static void hbyte(u8 v) {
    int paso = hm == 0xF ? 2 : 1, pf = (hnx + paso - 1) / paso, j = hi_ / pf, k = hi_ % pf;
    if (paso == 2) { int x = hx + hix * 2 * k; vram[((hy + hiy * j & 1023) * 128 + ((x & 255) >> 1)) & 0x1FFFF] = v; }
    else ponp(hx + hix * k, hy + hiy * j, v & 15, vr[46] & 15);
    if (++hi_ >= pf * hny) hm = 0;
}
static void orden(u8 v) {
    int cmd = v >> 4, op = v & 15, sx = R2(32) & 511, sy = R2(34) & 1023, dx = R2(36) & 511, dy = R2(38) & 1023;
    int nx = R2(40) & 511, ny = R2(42) & 1023, ix = vr[45] & 4 ? -1 : 1, iy = vr[45] & 8 ? -1 : 1, i, j; double t = 0;
    if (!nx) nx = 512; if (!ny) ny = 1024;
    int tope = ix > 0 ? 256 - (dx & 255) : (dx & 255) + 1;
    if (cmd >= 8 && nx > tope) nx = tope;
    if (cmd == 9 || cmd == 13) { tope = ix > 0 ? 256 - (sx & 255) : (sx & 255) + 1; if (nx > tope) nx = tope; }
    hm = 0;
    switch (cmd) {
    case 13: for (j = 0; j < ny; j++) for (i = 0; i < nx; i += 2)
                 vram[((dy + iy * j & 1023) * 128 + ((dx + ix * i & 255) >> 1)) & 0x1FFFF] = vram[((sy + iy * j & 1023) * 128 + ((sx + ix * i & 255) >> 1)) & 0x1FFFF];
             t = nx / 2 * ny * 14.0; break;
    case 12: for (j = 0; j < ny; j++) for (i = 0; i < nx; i += 2) vram[((dy + iy * j & 1023) * 128 + ((dx + ix * i & 255) >> 1)) & 0x1FFFF] = vr[44];
             t = nx / 2 * ny * 8.5; break;
    case 14: { int n = ix > 0 ? 256 - (dx & 255) : (dx & 255) + 1;
             for (j = 0; j < ny; j++) for (i = 0; i < n; i += 2)
                 vram[((dy + iy * j & 1023) * 128 + ((dx + ix * i & 255) >> 1)) & 0x1FFFF] = vram[((sy + iy * j & 1023) * 128 + ((dx + ix * i & 255) >> 1)) & 0x1FFFF];
             t = n / 2 * ny * 12.0; } break;
    case 9: for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) ponp(dx + ix * i, dy + iy * j, punto(sx + ix * i, sy + iy * j), op); t = nx * ny * 20.0; break;
    case 8: for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) ponp(dx + ix * i, dy + iy * j, vr[44] & 15, op); t = nx * ny * 15.0; break;
    case 15: case 11: hm = cmd; hx = dx; hy = dy; hnx = nx; hny = ny; hi_ = 0; hix = ix; hiy = iy; hbyte(vr[44]); break;
    case 0: break;
    default: desconocida = 0x10000 | v;
    }
    libre = reloj + (i64)t;
}
static void vreg(int n, u8 v) { vr[n] = v; if (n == 44 && hm) hbyte(v); else if (n == 46) orden(v); }
static void sale(u8 p, u8 v) {
    switch (p) {
    case 0x98: hay_med = 0; vram[vdir++ & 0x3FFF] = v; break;
    case 0x99: if (!hay_med) { med = v; hay_med = 1; break; } hay_med = 0;
               if (v & 0x80) vreg(v & (tms ? 7 : 63), med); else vdir = (v & 63) << 8 | med; break;
    case 0x9A: if (!hay_palm) { palm = v; hay_palm = 1; break; } hay_palm = 0;
               { u8 *q = pal[vr[16] & 15]; q[0] = palm >> 4 & 7; q[1] = v & 7; q[2] = palm & 7; vr[16] = (vr[16] + 1) & 15; } break;
    case 0x9B: { int n = vr[17] & 63; if (!(vr[17] & 0x80)) vr[17] = (vr[17] & 0xC0) | ((n + 1) & 63); if (n != 17) vreg(n, v); } break;
    case 0xA0: psgr = v & 15; break;
    case 0xA1: psg[psgr] = v; apunta(0, psgr, v); break;
    case 0xA8: a8 = v; break;
    case 0xAA: fila_t = v; break;
    case 0xC0: opr = v; break;
    case 0xC1: apunta(2, opr, v); break;
    case 0x7C: fmr = v; break;
    case 0x7D: apunta(1, fmr, v); break;
    }
}
static u8 entra(u8 p) {
    u8 v;
    switch (p) {
    case 0x98: hay_med = 0; v = vram[vdir++ & 0x3FFF]; return v;
    case 0xA9: return teclas[fila_t & 15];
    case 0xAA: return fila_t;
    case 0x99: hay_med = 0; switch (vr[15] & 15) {
        case 0: v = vf; vf = 0; return v;
        case 1: return con_v9958 ? 4 : 0;
        case 2: { int l = (int)(reloj % (CICLOS_LINEA * LINEAS) / CICLOS_LINEA), h = (int)(reloj % CICLOS_LINEA);
                  return 0x0C | (hm ? 0x80 : 0) | (l < LINEAS - 212 ? 0x40 : 0) | (h > 170 ? 0x20 : 0) | (hm || reloj < libre ? 1 : 0); }
        default: return 0; }
    case 0xA2: return psgr == 14 ? 0x7F : psg[psgr];
    case 0xA8: return a8;
    }
    return 0xFF;
}

/* ---------------------------------------------------------------- Z80 */
#define SF 128
#define ZF 64
#define YF 32
#define HF 16
#define XF 8
#define PF 4
#define NF 2
#define CF 1
static u8 szp[256], sz[256];
#define BC (z.b << 8 | z.c)
#define DE (z.d << 8 | z.e)
#define HL (z.h << 8 | z.l)
static void sBC(u16 v) { z.b = v >> 8; z.c = v; }
static void sDE(u16 v) { z.d = v >> 8; z.e = v; }
static void sHL(u16 v) { z.h = v >> 8; z.l = v; }
static u8 sig(void) { return rd(z.pc++); }
static u16 sig16(void) { u16 v = rd16(z.pc); z.pc += 2; return v; }
static void push(u16 v) { z.sp -= 2; wr16(z.sp, v); }
static u16 pop(void) { u16 v = rd16(z.sp); z.sp += 2; return v; }
static void add8(u8 v, int c) { int r = z.a + v + c; z.f = sz[r & 255] | (r >> 8 & 1) | ((z.a ^ v ^ r) & HF) | (((z.a ^ ~v) & (z.a ^ r) & 0x80) >> 5); z.a = r; }
static u8 sub8(u8 v, int c) { int r = z.a - v - c; z.f = sz[r & 255] | NF | (r >> 8 & 1) | ((z.a ^ v ^ r) & HF) | (((z.a ^ v) & (z.a ^ r) & 0x80) >> 5); return r; }
static u8 inc8(u8 v) { v++; z.f = (z.f & CF) | sz[v] | (v == 0x80 ? PF : 0) | ((v & 15) ? 0 : HF); return v; }
static u8 dec8(u8 v) { v--; z.f = (z.f & CF) | NF | sz[v] | (v == 0x7F ? PF : 0) | ((v & 15) == 15 ? HF : 0); return v; }
static u16 add16(u16 a, u16 b) { u32 r = a + b; z.f = (z.f & (SF | ZF | PF)) | (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (XF | YF)); return r; }
static void adc16(u16 b) { u32 a = HL, r = a + b + (z.f & 1); z.f = (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (SF | XF | YF)) | ((r & 0xFFFF) ? 0 : ZF) | (((a ^ ~b) & (a ^ r) & 0x8000) >> 13); sHL(r); }
static void sbc16(u16 b) { u32 a = HL, r = a - b - (z.f & 1); z.f = NF | (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (SF | XF | YF)) | ((r & 0xFFFF) ? 0 : ZF) | (((a ^ b) & (a ^ r) & 0x8000) >> 13); sHL(r); }
static void alu(int o, u8 v) {
    switch (o) {
    case 0: add8(v, 0); break; case 1: add8(v, z.f & 1); break; case 2: z.a = sub8(v, 0); break; case 3: z.a = sub8(v, z.f & 1); break;
    case 4: z.a &= v; z.f = szp[z.a] | HF; break; case 5: z.a ^= v; z.f = szp[z.a]; break; case 6: z.a |= v; z.f = szp[z.a]; break;
    case 7: sub8(v, 0); z.f = (z.f & ~(XF | YF)) | (v & (XF | YF)); }
}
static u8 rota(int o, u8 v) {
    u8 c, r;
    switch (o) {
    case 0: c = v >> 7; r = v << 1 | c; break; case 1: c = v & 1; r = v >> 1 | c << 7; break;
    case 2: c = v >> 7; r = v << 1 | (z.f & 1); break; case 3: c = v & 1; r = v >> 1 | (z.f & 1) << 7; break;
    case 4: c = v >> 7; r = v << 1; break; case 5: c = v & 1; r = v >> 1 | (v & 0x80); break;
    case 6: c = v >> 7; r = v << 1 | 1; break; default: c = v & 1; r = v >> 1; }
    z.f = szp[r] | c; return r;
}
static int cond(int n) { static const u8 m[4] = {ZF, CF, PF, SF}; int s = (z.f & m[n >> 1]) != 0; return n & 1 ? s : !s; }
static u8 *reg8(int n) { switch (n) { case 0: return &z.b; case 1: return &z.c; case 2: return &z.d; case 3: return &z.e; case 4: return &z.h; case 5: return &z.l; case 7: return &z.a; } return 0; }
static u16 rp(int n, u16 *ii) { return n == 0 ? BC : n == 1 ? DE : n == 2 ? (ii ? *ii : HL) : z.sp; }
static void srp(int n, u16 *ii, u16 v) { if (n == 0) sBC(v); else if (n == 1) sDE(v); else if (n == 2) { if (ii) *ii = v; else sHL(v); } else z.sp = v; }

static int ed(void) {
    u8 op = sig(); int x = op >> 6, y = op >> 3 & 7, zz = op & 7, p = y >> 1, q = y & 1; u16 a; u8 v;
    if (x == 1) switch (zz) {
        case 0: v = entra(z.c); if (y != 6) *reg8(y) = v; z.f = (z.f & CF) | szp[v]; return 12;
        case 1: sale(z.c, y == 6 ? 0 : *reg8(y)); return 12;
        case 2: if (q) adc16(rp(p, 0)); else sbc16(rp(p, 0)); return 15;
        case 3: a = sig16(); if (q) srp(p, 0, rd16(a)); else wr16(a, rp(p, 0)); return 20;
        case 4: v = z.a; z.a = 0; z.a = sub8(v, 0); return 8;
        case 5: z.pc = pop(); return 14;
        case 6: z.im = y > 2 ? y - 1 : y > 1 ? 1 : 0; if (op == 0x5E) z.im = 2; if (op == 0x56) z.im = 1; return 8;
        case 7: switch (y) {
            case 0: case 1: return 9;
            case 2: z.a = 0; z.f = (z.f & CF) | sz[0]; return 9; case 3: z.a = (u8)reloj & 127; z.f = (z.f & CF) | sz[z.a] | (z.iff ? PF : 0); return 9;
            case 4: v = rd(HL); wr(HL, z.a << 4 | v >> 4); z.a = (z.a & 0xF0) | (v & 15); z.f = (z.f & CF) | szp[z.a]; return 18;
            case 5: v = rd(HL); wr(HL, v << 4 | (z.a & 15)); z.a = (z.a & 0xF0) | v >> 4; z.f = (z.f & CF) | szp[z.a]; return 18; } return 8; }
    if (x == 2 && y >= 4 && zz < 4) {
        int d = y & 1 ? -1 : 1, rep = y >= 6, r = 0;
        switch (zz) {
        case 0: v = rd(HL); wr(DE, v); sHL(HL + d); sDE(DE + d); sBC(BC - 1); z.f = (z.f & (SF | ZF | CF)) | (BC ? PF : 0); r = BC != 0; break;
        case 1: v = rd(HL); { u8 c = z.f & CF, k = z.a - v; sHL(HL + d); sBC(BC - 1); z.f = c | NF | (sz[k] & (SF | ZF)) | ((z.a ^ v ^ k) & HF) | (BC ? PF : 0); r = BC && k; } break;
        case 2: v = entra(z.c); wr(HL, v); sHL(HL + d); z.b--; z.f = sz[z.b] | NF; r = z.b != 0; break;
        case 3: v = rd(HL); z.b--; sale(z.c, v); sHL(HL + d); z.f = sz[z.b] | NF; r = z.b != 0; break; }
        if (rep && r) { z.pc -= 2; return 21; } return 16;
    }
    desconocida = 0xED00 | op; return 8;
}
static int cb(u16 *ii) {
    u16 a = HL; int t = 8; if (ii) { a = *ii + (int8_t)sig(); t = 23; }
    u8 op = sig(); int x = op >> 6, y = op >> 3 & 7, n = op & 7; int m = ii || n == 6; u8 v = m ? rd(a) : *reg8(n);
    if (m && !ii) t = 15;
    if (x == 1) { u8 k = v & 1 << y; z.f = (z.f & CF) | HF | (k ? k & SF : ZF | PF) | (v & (XF | YF)); return ii ? 20 : m ? 12 : 8; }
    v = x == 0 ? rota(y, v) : x == 2 ? v & ~(1 << y) : v | 1 << y;
    if (m) wr(a, v); if (!ii || n != 6) if (n != 6) *reg8(n) = v;
    return t;
}
static int una(u16 *ii) {
    u8 op = sig(); int x = op >> 6, y = op >> 3 & 7, n = op & 7, p = y >> 1, q = y & 1, t; u16 a, w; u8 v;
#define M() (ii ? (u16)(*ii + (int8_t)sig()) : (u16)HL)
#define TI (ii ? 12 : 0)
    if (op == 0xCB) return cb(ii); if (op == 0xED) return ed();
    if (op == 0xDD) return 4 + una(&z.ix); if (op == 0xFD) return 4 + una(&z.iy);
#define IH ((u8 *)ii + 1)
#define IL ((u8 *)ii)
#define RG(k) (ii && (k) == 4 ? IH : ii && (k) == 5 ? IL : reg8(k))
    if (x == 1) {
        if (op == 0x76) { z.halt = 1; z.pc--; return 4; }
        if (n == 6) { a = M(); *reg8(y) = rd(a); return 7 + (ii ? 8 : 0); }
        if (y == 6) { a = M(); wr(a, *reg8(n)); return 7 + (ii ? 8 : 0); }
        *RG(y) = *RG(n); return 4;
    }
    if (x == 2) { if (n == 6) { alu(y, rd(M())); return 7 + (ii ? 8 : 0); } alu(y, *RG(n)); return 4; }
    if (x == 0) switch (n) {
        case 0: if (y == 0) return 4;
                if (y == 1) { v = z.a; z.a = z.a2; z.a2 = v; v = z.f; z.f = z.f2; z.f2 = v; return 4; }
                v = sig(); if (y == 2) { if (--z.b) { z.pc += (int8_t)v; return 13; } return 8; }
                if (y == 3 || cond(y - 4)) { z.pc += (int8_t)v; return 12; } return 7;
        case 1: if (!q) { srp(p, ii, sig16()); return 10; } if (ii) *ii = add16(*ii, rp(p, ii)); else sHL(add16(HL, rp(p, 0))); return 11;
        case 2: switch (y) {
            case 0: wr(BC, z.a); return 7; case 1: z.a = rd(BC); return 7; case 2: wr(DE, z.a); return 7; case 3: z.a = rd(DE); return 7;
            case 4: a = sig16(); wr16(a, rp(2, ii)); return 16; case 5: a = sig16(); srp(2, ii, rd16(a)); return 16;
            case 6: a = sig16(); wr(a, z.a); return 13; default: a = sig16(); z.a = rd(a); return 13; }
        case 3: srp(p, ii, rp(p, ii) + (q ? -1 : 1)); return 6;
        case 4: if (y == 6) { a = M(); wr(a, inc8(rd(a))); return 11 + (ii ? 8 : 0); } *RG(y) = inc8(*RG(y)); return 4;
        case 5: if (y == 6) { a = M(); wr(a, dec8(rd(a))); return 11 + (ii ? 8 : 0); } *RG(y) = dec8(*RG(y)); return 4;
        case 6: if (y == 6) { a = M(); v = sig(); wr(a, v); return 10 + (ii ? 5 : 0); } *RG(y) = sig(); return 7;
        case 7: switch (y) {
            case 0: case 1: case 2: case 3: { u8 k = z.f & (SF | ZF | PF); z.a = rota(y, z.a); z.f = k | (z.f & CF) | (z.a & (XF | YF)); return 4; }
            case 4: { int c = z.f & CF, d = 0; if ((z.a & 15) > 9 || (z.f & HF)) d = 6; if (z.a > 0x99 || c) { d |= 0x60; c = 1; }
                      if (z.f & NF) z.a -= d; else z.a += d; z.f = (z.f & NF) | szp[z.a] | c; return 4; }
            case 5: z.a = ~z.a; z.f |= HF | NF; return 4;
            case 6: z.f = (z.f & (SF | ZF | PF)) | CF; return 4; default: z.f = (z.f & (SF | ZF | PF)) | (z.f & CF ? HF : CF); return 4; } }
    switch (n) {
    case 0: if (cond(y)) { z.pc = pop(); return 11; } return 5;
    case 1: if (!q) { w = pop(); if (p == 3) { z.a = w >> 8; z.f = w; } else srp(p, ii, w); return 10; }
            if (p == 0) { z.pc = pop(); return 10; }
            if (p == 1) { u8 k[6] = {z.b, z.c, z.d, z.e, z.h, z.l}; z.b = z.b2; z.c = z.c2; z.d = z.d2; z.e = z.e2; z.h = z.h2; z.l = z.l2;
                          z.b2 = k[0]; z.c2 = k[1]; z.d2 = k[2]; z.e2 = k[3]; z.h2 = k[4]; z.l2 = k[5]; return 4; }
            if (p == 2) { z.pc = rp(2, ii); return 4; } z.sp = rp(2, ii); return 6;
    case 2: a = sig16(); if (cond(y)) z.pc = a; return 10;
    case 3: switch (y) {
        case 0: z.pc = sig16(); return 10; case 2: sale(sig(), z.a); return 11; case 3: z.a = entra(sig()); return 11;
        case 4: w = rd16(z.sp); wr16(z.sp, rp(2, ii)); srp(2, ii, w); return 19;
        case 5: w = DE; sDE(HL); sHL(w); return 4; case 6: z.iff = 0; return 4; default: z.iff = 2; return 4; }
    case 4: a = sig16(); if (cond(y)) { push(z.pc); z.pc = a; return 17; } return 10;
    case 5: if (!q) { if (p == 3) push(z.a << 8 | z.f); else push(rp(p, ii)); return 11; } a = sig16(); push(z.pc); z.pc = a; return 17;
    case 6: alu(y, sig()); return 7;
    default: push(z.pc); z.pc = y * 8; return 11; }
}

/* ---------------------------------------------------------------- BIOS (WRTPSG y SNSMAT salen con las interrupciones puestas; el juego cuenta con ello) */
static int bdos(void) {                      /* -1: ha saltado a la rutina de error, que vuelve por 0x2FFC */
    static u16 dma; int i, n, k;
    switch (z.c) {
    case 0x09: for (i = DE; rd(i) != '$' && n_dicho < 4095; i++) dicho[n_dicho++] = rd(i); z.a = 0; return 2000;
    case 0x1A: dma = DE; z.a = 0; return 200;
    case 0x2F: k = DE; n = z.h;                 /* n sectores desde el k: unos 22 ms cada uno */
        if (n_leidos < 1024) leidos[n_leidos++] = k << 8 | n;
        for (i = 0; i < n * 512; i++) wr(dma + i, disco[k * 512 + i]);
        z.a = 0;
        if (malo >= k && malo < k + n) { push(0x2FFC); z.c = malo_codigo; z.pc = rd16(rd16(0xF323)); return -1; }
        return n * 79500;
    }
    desconocida = 0xBD000 | z.c; return 500;
}
static int bios(int pc, int slot) {          /* hace la funcion; ciclos que cuesta */
    switch (pc) {
    case 0x000C: z.iff = 0; z.a = lee_r(z.a, HL); return 200;
    case 0x0014: z.iff = 0; pon_r(z.a, HL, z.e); return 200;
    case 0x0024: z.iff = 0; { int g = z.h >> 6; a8 = (a8 & ~(3 << g * 2)) | (z.a & 3) << g * 2; } return 250;
    case 0x001C: { int s = z.iy >> 8 & 3; u16 d = z.ix; z.iff = 0;
        if (s == 0) return 200 + bios(d, 0);
        /* al cartucho: se pone en la pagina de IX, se llama y al volver se quita (0xFF00 es la vuelta) */
        int g = d >> 14; push(a8 << 8); a8 = (a8 & ~(3 << g * 2)) | s << g * 2; push(0x2FF0); z.pc = d; return -1; }
    case 0x0141: z.iff = 2; z.a = teclas[z.a & 15]; return 60;
    case 0x00D5: if (z.a == 0) { int t = ~teclas[8] >> 4 & 15; static const u8 r[16] = {0, 7, 1, 8, 5, 6, 0, 0, 3, 0, 2, 0, 4, 0, 0, 0}; z.a = r[t]; }
        else z.a = stick[z.a % 3]; return 150;
    case 0x00D8: z.a = boton[z.a % 5] ? 0xFF : 0; return 150;
    case 0x0038: {                              /* como la BIOS: guarda los dos juegos de registros y llama a H.KEYI */
        u8 k[6]; push(HL); push(DE); push(BC); push(z.a << 8 | z.f);
        push(z.h2 << 8 | z.l2); push(z.d2 << 8 | z.e2); push(z.b2 << 8 | z.c2); push(z.a2 << 8 | z.f2);
        k[0] = z.b; k[1] = z.c; k[2] = z.d; k[3] = z.e; k[4] = z.h; k[5] = z.l; z.b = z.b2; z.c = z.c2; z.d = z.d2; z.e = z.e2; z.h = z.h2; z.l = z.l2;
        z.b2 = k[0]; z.c2 = k[1]; z.d2 = k[2]; z.e2 = k[3]; z.h2 = k[4]; z.l2 = k[5]; k[0] = z.a; z.a = z.a2; z.a2 = k[0]; k[0] = z.f; z.f = z.f2; z.f2 = k[0];
        push(z.iy); push(z.ix); push(0x2FF8); z.pc = 0xFD9A; return -1; }
    case 0x0041: vr[1] &= 0xBF; ram[0xF3E0] = vr[1]; return 60;
    case 0x0044: vr[1] |= 0x40; ram[0xF3E0] = vr[1]; return 60;
    case 0x0047: vr[z.c & (tms ? 7 : 63)] = z.b; ram[(u16)(0xF3DF + z.c)] = z.b; z.iff = 2; return 70;
    case 0x004A: z.a = vram[HL & 0x3FFF]; z.iff = 2; return 90;
    case 0x004D: vram[HL & 0x3FFF] = z.a; z.iff = 2; return 90;
    case 0x0050: case 0x0053: vdir = HL & 0x3FFF; hay_med = 0; z.iff = 2; return 60;
    case 0x0056: { int i, n = BC ? BC : 65536; for (i = 0; i < n; i++) vram[(HL + i) & 0x3FFF] = z.a; sBC(0); z.iff = 2; return 100 + 27 * n; }
    case 0x0059: { int i, n = BC ? BC : 65536; for (i = 0; i < n; i++) wr(DE + i, vram[(HL + i) & 0x3FFF]); sBC(0); z.iff = 2; return 100 + 29 * n; }
    case 0x005C: { int i, n = BC ? BC : 65536; for (i = 0; i < n; i++) vram[(DE + i) & 0x3FFF] = rd(HL + i); sBC(0); z.iff = 2; return 100 + 29 * n; }
    case 0x0090: { int i; for (i = 0; i < 14; i++) { u8 v = i == 7 ? 0xB8 : 0; psg[i] = v; apunta(0, i, v); } return 900; }
    case 0x0156: return 200;
    case 0x013B: a8 = z.a; return 40;
    case 0x013E: z.a = vf; vf = 0; hay_med = 0; return 40;
    case 0x0138: z.a = a8; return 40;
    case 0x0093: z.iff = 2; psg[z.a & 15] = z.e; apunta(0, z.a & 15, z.e); return 70;
    case 0x0096: z.a = (z.a & 15) == 14 ? 0xFF : psg[z.a & 15]; return 60;
    }
    desconocida = pc; return 50;
}
static i64 aqui_ya = -1;                                /* en este ciclo ya se ha parado: que siga */
EXP void prepara(void) {
    int i, j; for (i = 0; i < 256; i++) { int p = 0; for (j = 0; j < 8; j++) p ^= i >> j & 1; sz[i] = (i & (SF | XF | YF)) | (i ? 0 : ZF); szp[i] = sz[i] | (p ? 0 : PF); }
    memset(&z, 0, sizeof z); memset(ram, 0, sizeof ram); memset(vram, 0, sizeof vram); memset(vr, 0, sizeof vr); memset(teclas, 255, sizeof teclas);
    n_leidos = 0; reloj = cuadro = 0; n_sonido = 0; hm = 0; libre = 0; vf = 0; hay_med = hay_palm = 0; aqui_ya = -1; desconocida = -1; n_paradas = 0; memset(fue, 0, sizeof fue);
    ram[0xFCC0] = 0; ram[0xFCC1] = 0; for (i = 0xFD9A; i < 0xFFCA; i++) ram[i] = 0xC9; a8 = 0xF0;             /* BIOS, nada, RAM, RAM */
    memcpy(ram + 0xC000, disco, 512);              /* como la BIOS del disco: el sector 0 en C000 y una llamada con acarreo */
    for (i = 0xF380; i < 0xFD9A; i++) ram[i] = 0; wr16(0xF323, 0xF325); wr16(0xF325, 0xF327); ram[0xF327] = 0x0E; ram[0xF328] = 2; ram[0xF329] = 0xC9;   /* error: abortar */
    ram[6] = ram[7] = 0x98; n_dicho = 0; memset(dicho, 0, sizeof dicho);
    z.sp = 0xF300; z.f = CF; z.h = 0xF3; z.l = 0x23; z.d = 0x2F; z.e = 0xFC; z.pc = 0xC01E; z.im = 1; z.iff = 0;
}
/* corre hasta que acaben n cuadros o pase por una parada; devuelve los cuadros que ha hecho */
EXP int corre(int n) {
    i64 fin = cuadro + n; int hechos = 0; parado = 0;
    while (cuadro < fin && desconocida < 0) {
        int t = 0;
        if (z.pc < 0x4000 && pag(z.pc) == 0) {
            if (z.pc == 0x2FF0) { u16 v = pop(); a8 = v >> 8; z.pc = pop(); t = 60; }
            else if (z.pc == 0x2FF8) { vf = 0; push(0x2FFA); z.pc = 0xFD9F; t = 40; }
            else if (z.pc == 0x2FFC) { z.a = z.c ? 1 : 0; z.pc = pop(); t = 60; }
            else if (z.pc == 0x2FFA) { z.ix = pop(); z.iy = pop(); int j; u16 v = pop(); z.a = v >> 8; z.f = v; sBC(pop()); sDE(pop()); sHL(pop());
                u8 k[8] = {z.a, z.f, z.b, z.c, z.d, z.e, z.h, z.l}; v = pop(); z.a = v >> 8; z.f = v; sBC(pop()); sDE(pop()); sHL(pop()); j = 0;
                z.a2 = k[j++]; z.f2 = k[j++]; z.b2 = k[j++]; z.c2 = k[j++]; z.d2 = k[j++]; z.e2 = k[j++]; z.h2 = k[j++]; z.l2 = k[j]; vf = 0; z.iff = 2; z.pc = pop(); t = 200; }
            else { int k = bios(z.pc, 0); if (k < 0) t = 250; else { t = k; z.pc = pop(); } }
        } else if (z.pc == 0xF37D) { t = bdos(); if (t < 0) t = 200; else z.pc = pop();
        } else {
            if (n_paradas) { int i, aqui = z.pc; for (i = 0; i < n_paradas; i++) if (paradas[i] == aqui && parado != -1) { parado = aqui; }
                if (parado > 0 && reloj != aqui_ya) { aqui_ya = reloj; return hechos; } parado = 0; }
            if (pag(z.pc) == 3) fue[z.pc] = 1;
            int ei = z.iff; t = una(0) + 1;
            if (ei == 0 && z.iff == 2) { z.iff = 1; reloj += t; goto linea; }
            if (z.iff) z.iff = 2;
        }
        reloj += t;
        if (z.iff == 2 && (vf & 0x80) && (vr[1] & 0x20)) { z.iff = 0; if (z.halt) { z.halt = 0; z.pc++; } push(z.pc); z.pc = 0x38; reloj += 13; }
linea:
        if (reloj / (CICLOS_LINEA * LINEAS) != cuadro) { cuadro++; hechos++; vf |= 0x80; }
    }
    return hechos;
}
/* la pantalla: 256 x 212 indices de color, con los sprites de modo 2 */
EXP void pantalla(u8 *out, int sprites) {
    int y, x, i, pagv = vr[2] >> 5 & 3; static u8 sp[256];
    u32 at = (vr[11] & 3) << 15 | (vr[5] & 0xF8) << 7, col = at, pt = (vr[6] & 0x3F) << 11; at = (at & ~0x3FF) | 0x200;
    if (!(vr[1] & 0x40)) { memset(out, vr[7] & 15, 256 * 212); return; }      /* pantalla apagada: solo el borde */
    int lineas = vr[9] & 0x80 ? 212 : 192;                /* con 192, diez de borde arriba y abajo */
    if (lineas == 192) { memset(out, vr[7] & 15, 256 * 212); out += 256 * 10; }
    for (y = 0; y < lineas; y++) {
        int l = (y + vr[23]) & 255; memset(sp, 0, 256);
        for (x = 0; x < 256; x++) {
            if (con_v9958 && (vr[25] & 1)) { int q = ((vr[26] & 63) * 8 - (vr[27] & 7) + x) & 511;
                out[y * 256 + x] = (vr[25] & 2) && x < 8 ? vr[7] & 15 : punto(q & 255, ((pagv & 2) | q >> 8) * 256 + l); }
            else out[y * 256 + x] = punto(x, pagv * 256 + l); }
        if (!sprites || (vr[8] & 2)) continue;
        int vistos = 0; static u8 lin[8][3][256]; int ng = -1; static u8 tapa[256]; memset(tapa, 0, 256); u8 gr[256]; memset(gr, 0, 256);
        for (i = 0; i < 32; i++) {
            u8 sy = vram[at + 4 * i]; if (sy == 216) break;
            int f = (l - sy - 1) & 255, alto = vr[1] & 2 ? 16 : 8, amp = vr[1] & 1; if (amp) f >>= 1; if (f >= alto) continue;
            if (vistos++ >= 8) break;
            u8 c = vram[col + 16 * i + f]; int px = vram[at + 4 * i + 1] - (c & 0x80 ? 32 : 0); int d = vram[at + 4 * i + 2]; if (alto == 16) d &= 0xFC;
            if (!(c & 0x40)) { for (x = 0; x < 256; x++) if (gr[x] && !tapa[x]) { sp[x] = gr[x]; tapa[x] = 1; } memset(gr, 0, 256); ng = i; }
            else if (ng < 0) continue;
            for (x = 0; x < alto << amp; x++) { int k = x >> amp; u8 b = vram[pt + 8 * d + (k >> 3) * 16 + f]; if (b >> (7 - (k & 7)) & 1) { int q = px + x; if (q >= 0 && q < 256) gr[q] |= c & 15; } }
        }
        for (x = 0; x < 256; x++) if (gr[x] && !tapa[x]) sp[x] = gr[x];
        for (x = 0; x < 256; x++) if (sp[x]) out[y * 256 + x] = sp[x];
    }
}
/* guardar y recuperar la maquina entera */
EXP int estado(u8 *b, int pone) {
    int n = 0;
#define E(v) { if (b) { if (pone) memcpy(&v, b + n, sizeof v); else memcpy(b + n, &v, sizeof v); } n += sizeof v; }
    E(ram) E(vram) E(vr) E(pal) E(psg) E(teclas) E(reloj) E(cuadro) E(z) E(a8) E(psgr) E(fmr) E(opr) E(med) E(hay_med) E(palm) E(hay_palm) E(vdir) E(vf) E(libre)
    if (pone) aqui_ya = -1;
    E(fila_t) E(n_dicho) E(dicho) E(hm) E(hx) E(hy) E(hnx) E(hny) E(hi_) E(hix) E(hiy) E(n_leidos) E(n_sonido)
    return n;
}
EXP int tam_z(void) { return sizeof z; }
/* el juego ya cargado en la RAM: a correr desde pc */
EXP void arranca(int pc) { a8 = 0xFC; ram[0xF3E0] = 0xE0; z.pc = pc; z.sp = 0xF380; z.f = 0; z.iff = 1; z.im = 1; }
