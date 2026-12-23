; ==========================================================================
; SHM - 34 KB, del Disk NG 2
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera de cartucho: AB, INIT 0x4010
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x4074  (100 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
arranque:		; INIT: las variables a cero, la interrupcion propia, la pantalla y al titulo
	di			;4010   ; sin interrupciones
	ld sp,0f000h		;4011   ; la pila, debajo de las variables del sistema
	ld hl,0c800h		;4014   ; desde 0xC800
	ld d,h			;4017
	ld e,l			;4018
	inc de			;4019
	ld bc,017ffh		;401a   ; 6 KB
	ld (hl),000h		;401d
	ldir		;401f   ; a cero
	ld hl,(0fd9ah)		;4021   ; lo que hubiera en H.KEYI, que nadie vuelve a poner
	ld (0cd13h),hl		;4024   ; lo que habia en H.KEYI
	ld hl,(0fd9ch)		;4027   ; H.KEYI, direccion
	ld (0cd15h),hl		;402a   ; y su direccion
	ld hl,0c3f1h		;402d   ; 0xF1 0xC3: `pop af` y `jp`
	ld (0fd9ah),hl		;4030   ; en H.KEYI
	ld hl,07141h		;4033   ; la interrupcion
	ld (0fd9ch),hl		;4036   ; y su direccion: `jp interrupcion`
	ei			;4039
	call prepara_pantalla		;403a   ; los registros del VDP, los mandos, las letras y la pantalla vacia
	jp juego		;403d   ; al titulo
prepara_pantalla:		; Los registros del VDP, los mandos, las letras y la pantalla vacia
	ld a,0a2h		;4040   ; R#1 = 0xA2: apagada
	ld (0f3e0h),a		;4042   ; en la copia de la BIOS
	ld hl,04074h		;4045   ; los ocho valores
	ld bc,00800h		;4048   ; B = 8, C = desde el 0
prepara_pantalla_404B:
	push bc			;404b   ; se guarda
	ld b,(hl)			;404c   ; el valor
	call 00047h		;404d   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;4050
	inc hl			;4051   ; el siguiente valor
	inc c			;4052   ; el siguiente registro
	djnz prepara_pantalla_404B		;4053   ; los ocho
	ld hl,04420h		;4055   ; los retrasos de la repeticion de los mandos
	ld (0c81dh),hl		;4058   ; los retrasos de la repeticion
	call repeticion_empieza		;405b   ; las cuentas de la repeticion, a su valor
	ld a,0e0h		;405e   ; disparos y pausa solo al pulsar, con repeticion
	call mandos_al_pulsar		;4060   ; A = los bits que se repiten en vez de valer siempre
	call sube_letras		;4063   ; las 48 letras en los tres tercios, en blanco, y las piezas del marcado
borra_nombres:		; La tabla de nombres con el caracter vacio
	call sprites_fuera		;4066   ; los 32 sprites de las dos tablas
	ld hl,01800h		;4069   ; nombres: fila 0, columna 0
	ld a,02bh		;406c
	ld bc,00300h		;406e
	jp 00056h		;4071   ; BIOS FILVRM - Fills VRAM with value | FILVRM

; ----------------------------------------------------------------------
; DATOS registros_vdp: R#0-R#7: SCREEN 2, nombres en 0x1800, colores en
;   0x2000, formas en 0x0000, sprites en 0x1C00 y sus formas en 0x3800
;   0x4074..0x407c  (8 bytes)
DATA_registros_vdp:
	defb 002h,0a2h,006h,0ffh,003h,038h,007h,000h	; 4074  .....8..

; ======================================================================
; CODIGO 0x407c..0x419a  (286 bytes)
; ======================================================================


sube_letras:		; Las 48 letras en los tres tercios, en blanco, y las piezas del marcador en cada uno
	ld hl,09e4eh		;407c   ; las 48 letras
	ld bc,00180h		;407f
	ld de,00000h		;4082   ; desde el caracter 0
	push hl			;4085
	push bc			;4086
	call 0005ch		;4087   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM, primer tercio
	pop bc			;408a
	pop hl			;408b
	ld de,00800h		;408c   ; el segundo
	push hl			;408f
	push bc			;4090
	call 0005ch		;4091   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4094
	pop hl			;4095
	ld de,01000h		;4096   ; el tercero
	call 0005ch		;4099   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,02000h		;409c   ; colores: tercio 1, caracter 00
	ld a,0f0h		;409f
	ld bc,01800h		;40a1
	call 00056h		;40a4   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	jr sube_marcador		;40a7
sube_marcador:		; Las piezas del marcador, con sus colores comprimidos, en cada tercio
	ld hl,0a8b6h		;40a9   ; las piezas de los marcos, los avisos, los nombres y las barras
	ld bc,00050h		;40ac
	ld de,00180h		;40af
	push bc			;40b2
	call 0005ch		;40b3   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;40b6
	ld hl,02180h		;40b7   ; colores: tercio 1, caracter 30
	ld a,0e0h		;40ba
	push bc			;40bc
	call 00056h		;40bd   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop bc			;40c0
	ld hl,0a906h		;40c1   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x50
	ld bc,00108h		;40c4
	ld de,001d0h		;40c7
	call 0005ch		;40ca   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,0ab1eh		;40cd   ; los colores del marcador, primer tercio
	ld hl,021d0h		;40d0   ; colores: tercio 1, caracter 3A
	call colores_rle		;40d3   ; colores comprimidos de DE a la VRAM en HL
	ld hl,0a8b6h		;40d6   ; las piezas de los marcos, los avisos, los nombres y las barras
	ld bc,00050h		;40d9
	ld de,00980h		;40dc   ; formas: tercio 2, caracter 30
	push bc			;40df
	call 0005ch		;40e0   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;40e3
	ld hl,02980h		;40e4   ; colores: tercio 2, caracter 30
	ld a,0e0h		;40e7
	push bc			;40e9
	call 00056h		;40ea   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop bc			;40ed
	ld hl,0a906h		;40ee   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x50
	ld bc,00108h		;40f1
	ld de,009d0h		;40f4   ; formas: tercio 2, caracter 3A
	call 0005ch		;40f7   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,0ab37h		;40fa   ; segundo tercio
	ld hl,029d0h		;40fd   ; colores: tercio 2, caracter 3A
	call colores_rle		;4100   ; colores comprimidos de DE a la VRAM en HL
	ld hl,0aa0eh		;4103   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x158
	ld bc,00050h		;4106
	ld de,01180h		;4109   ; formas: tercio 3, caracter 30
	push bc			;410c
	call 0005ch		;410d   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4110
	ld hl,03180h		;4111   ; colores: tercio 3, caracter 30
	ld a,0e0h		;4114
	push bc			;4116
	call 00056h		;4117   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop bc			;411a
	ld hl,0aa5eh		;411b   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x1A8
	ld bc,00020h		;411e
	ld de,011d0h		;4121   ; formas: tercio 3, caracter 3A
	call 0005ch		;4124   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,0ab5ch		;4127   ; tercer tercio
	ld hl,031d0h		;412a   ; colores: tercio 3, caracter 3A
	call colores_rle		;412d   ; colores comprimidos de DE a la VRAM en HL
	ret			;4130
pantalla_segun:		; Enciende o apaga la pantalla, segun 0xC88C
	ld a,(0c88ch)		;4131   ; 1: pantalla encendida
	dec a			;4134   ; 1: encendida
	jr nz,pantalla_segun_413C		;4135
	call 00044h		;4137   ; BIOS ENASCR - Displays the screen | ENASCR: la enciende
	jr pantalla_segun_413F		;413a
pantalla_segun_413C:
	call 00041h		;413c   ; BIOS DISSCR - Inhibits the screen display | DISSCR: apaga la pantalla
pantalla_segun_413F:
	ret			;413f

; ----------------------------------------------------------------------
; ===== ESCRIBIR EN PANTALLA =====
; ----------------------------------------------------------------------
pon_color:		; El color de las letras grandes: el byte de detras del call
	ex (sp),hl			;4140
	push af			;4141
	ld a,(hl)			;4142
	inc hl			;4143
	ld (0c804h),a		;4144   ; color de la letra grande
	pop af			;4147
	ex (sp),hl			;4148
	ret			;4149
situa:		; Fila y columna, en los dos bytes de detras del call
	ex (sp),hl			;414a   ; HL = lo que sigue al call
	push de			;414b
	ld e,(hl)			;414c   ; la fila
	inc hl			;414d
	ld d,(hl)			;414e   ; la columna
	inc hl			;414f
	ld (0c805h),de		;4150   ; 0xC805: la fila donde se escribe
	pop de			;4154
	ex (sp),hl			;4155   ; vuelve detras de los dos bytes
	ret			;4156
letra:		; Escribe la letra A y pasa a la columna siguiente
	ld c,000h		;4157
	jr cifra_415F		;4159
caracter:		; Escribe el caracter A tal cual
	ld c,000h		;415b
cifra:		; Escribe la cifra A (0-9)
	add a,030h		;415d
cifra_415F:
	push af			;415f   ; se guarda
	push hl			;4160
	push de			;4161
	ld hl,(0c805h)		;4162   ; 0xC805: la fila donde se escribe
	ld h,000h		;4165   ; la fila
	call por_32		;4167   ; por 32
	ld de,01800h		;416a   ; la tabla de nombres
	add hl,de			;416d
	ld de,(0c806h)		;416e   ; 0xC806: la columna donde se escribe
	ld d,000h		;4172   ; la columna
	add hl,de			;4174
	cp 020h		;4175
	jr nz,cifra_417F		;4177
	inc c			;4179   ; solo mira si es 0
	dec c			;417a
	jr nz,cifra_417F		;417b
	ld a,05bh		;417d
cifra_417F:
	sub 030h		;417f
	call 0004dh		;4181   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld hl,0c806h		;4184   ; 0xC806: la columna donde se escribe
	inc (hl)			;4187   ; una columna mas
	pop de			;4188
	pop hl			;4189
	pop af			;418a
	ret			;418b
hexadecimal:		; Sin llamar: escribe la mitad baja de A en hexadecimal
	and 00fh		;418c
	cp 00ah		;418e   ; pasa de nueve?
	jr c,hexadecimal_4194		;4190
	add a,007h		;4192   ; de la A a la F
hexadecimal_4194:
	add a,030h		;4194   ; en ASCII
	call letra		;4196   ; escribe la letra A y pasa a la columna siguiente
	ret			;4199

; ----------------------------------------------------------------------
; DATOS mejores_de_salida: Los cinco mejores: "NAMCOT  " y 5000, 4000, 3000,
;   2000 y 1000
;   0x419a..0x41cc  (50 bytes)
DATA_mejores_de_salida:
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h,088h,013h,04eh,041h,04dh,043h,04fh,054h	; 419a  NAMCOT  ..NAMCOT
	defb 020h,020h,0a0h,00fh,04eh,041h,04dh,043h,04fh,054h,020h,020h,0b8h,00bh,04eh,041h	; 41aa    ..NAMCOT  ..NA
	defb 04dh,043h,04fh,054h,020h,020h,0d0h,007h,04eh,041h,04dh,043h,04fh,054h,020h,020h	; 41ba  MCOT  ..NAMCOT  
	defb 0e8h,003h	; 41ca

; ----------------------------------------------------------------------
; DATOS invencible: Un 0. Con un 1 aqui, choca_nave se vuelve sin mirar nada:
;   la nave no recibe golpes
;   0x41cc..0x41cd  (1 bytes)
DATA_invencible:
	defb 000h	; 41cc

; ======================================================================
; CODIGO 0x41cd..0x43c5  (504 bytes)
; ======================================================================


escribe_cifras:		; B cifras de HL, con espacios en vez de los ceros de delante
	push af			;41cd   ; se guarda
	push bc			;41ce
	push de			;41cf
	push hl			;41d0
	ld c,000h		;41d1   ; todavia no ha salido ninguna cifra
escribe_cifras_41D3:
	ld a,(hl)			;41d3
	inc hl			;41d4
	cp 030h		;41d5   ; un cero?
	jr z,escribe_cifras_41DB		;41d7
	ld c,001h		;41d9   ; ya hay una cifra
escribe_cifras_41DB:
	cp 030h		;41db
	jr nz,escribe_cifras_41E5		;41dd
	inc c			;41df   ; C es cero?
	dec c			;41e0
	jr nz,escribe_cifras_41E5		;41e1
	ld a,020h		;41e3   ; cero a la izquierda: en blanco
escribe_cifras_41E5:
	cp 020h		;41e5
	jr nz,escribe_cifras_41EB		;41e7
	ld c,000h		;41e9
escribe_cifras_41EB:
	call cifra_415F		;41eb   ; tal cual, sin sumar 0x20
	djnz escribe_cifras_41D3		;41ee
	jp recupera		;41f0   ; recupera los registros y vuelve
escribe_guardado:		; B caracteres guardados de HL
	push af			;41f3   ; se guarda
	push bc			;41f4
	push de			;41f5
	push hl			;41f6
	ld c,000h		;41f7   ; todavia no ha salido ninguna cifra
escribe_guardado_41F9:
	ld a,(hl)			;41f9
	inc hl			;41fa
	cp 030h		;41fb   ; un cero?
	jr z,escribe_guardado_4201		;41fd
	ld c,001h		;41ff   ; ya hay una cifra
escribe_guardado_4201:
	cp 030h		;4201
	jr nz,escribe_guardado_420B		;4203
	inc c			;4205   ; C es cero?
	dec c			;4206
	jr nz,escribe_guardado_420B		;4207
	ld a,020h		;4209   ; cero a la izquierda: en blanco
escribe_guardado_420B:
	call cifra		;420b   ; escribe la cifra A
	djnz escribe_guardado_41F9		;420e
	jp recupera		;4210   ; recupera los registros y vuelve
escribe_cifras_grandes:		; B cifras de HL en letra grande, desde el caracter A
	push af			;4213   ; se guarda
	push bc			;4214
	push de			;4215
	push hl			;4216
	ld d,000h		;4217   ; todavia no ha salido ninguna cifra
	ld e,a			;4219   ; E = el caracter libre
escribe_cifras_grandes_421A:
	push bc			;421a   ; se guarda
	ld a,(hl)			;421b
	inc hl			;421c
	cp 030h		;421d   ; un cero?
	jr z,escribe_cifras_grandes_4223		;421f
	ld d,001h		;4221   ; ya hay una cifra
escribe_cifras_grandes_4223:
	cp 030h		;4223
	jr nz,escribe_cifras_grandes_422D		;4225
	inc d			;4227   ; D es cero?
	dec d			;4228
	jr nz,escribe_cifras_grandes_422D		;4229
	ld a,020h		;422b   ; cero a la izquierda: en blanco
escribe_cifras_grandes_422D:
	ld b,e			;422d   ; el caracter que se estrena
	call letra_grande		;422e   ; la letra A en letra grande, en el caracter B
	inc e			;4231   ; el siguiente
	pop bc			;4232
	djnz escribe_cifras_grandes_421A		;4233
	jp recupera		;4235   ; recupera los registros y vuelve
texto_grande:		; El texto de detras del call, en letra grande, desde el caracter A
	ex (sp),hl			;4238
	push af			;4239
	push bc			;423a
texto_grande_423B:
	ld b,a			;423b   ; B = el caracter libre
texto_grande_423C:
	ld a,(hl)			;423c
	inc hl			;423d
	or a			;423e   ; el 0 acaba
	jr nz,texto_grande_4245		;423f
	pop bc			;4241
	pop af			;4242
	ex (sp),hl			;4243   ; vuelve detras del texto
	ret			;4244
texto_grande_4245:
	call letra_grande		;4245   ; la letra A en letra grande, en el caracter B
	inc b			;4248   ; el siguiente caracter
	jr texto_grande_423C		;4249
rotulo:		; Texto en letra grande: alto en casillas, tercios, fila, columna, color, primer caracter y texto, detras del call
	ex (sp),hl			;424b   ; HL = lo que sigue al call
	push af			;424c
	push bc			;424d
	ld a,(hl)			;424e
	inc hl			;424f
	ld (0c836h),a		;4250   ; alto de la letra grande
	ld a,(hl)			;4253
	inc hl			;4254
	ld (0c837h),a		;4255   ; cuantos tercios
	ld e,(hl)			;4258   ; la fila
	inc hl			;4259
	ld d,(hl)			;425a   ; la columna
	inc hl			;425b
	ld (0c805h),de		;425c   ; 0xC805: la fila donde se escribe
	ld a,(hl)			;4260   ; el color
	inc hl			;4261
	ld (0c804h),a		;4262   ; 0xC804: el color de la letra grande
	ld a,(hl)			;4265   ; el primer caracter
	inc hl			;4266
	jr texto_grande_423B		;4267
letra_grande:		; La letra A en letra grande, en el caracter B
	push af			;4269   ; se guarda
	push bc			;426a
	push de			;426b
	push hl			;426c
	cp 020h		;426d   ; un espacio?
	jr nz,letra_grande_4273		;426f
	ld a,05bh		;4271   ; el hueco del juego de letras
letra_grande_4273:
	sub 030h		;4273   ; la primera es el "0"
	ld h,000h		;4275
	ld l,a			;4277
	call por_8		;4278   ; por 8
	ld de,09e4eh		;427b   ; el juego de letras
	add hl,de			;427e
	ld a,b			;427f   ; en el caracter B
	call sube_letra_grande		;4280   ; las formas y el color de una letra grande, en los tercios que toque
	add a,030h		;4283
	call letra		;4285   ; y se escribe
	jp recupera		;4288   ; recupera los registros y vuelve
sube_letra_grande:		; Las formas y el color de una letra grande, en los tercios que toque
	push af			;428b   ; se guarda
	push bc			;428c
	push de			;428d
	push hl			;428e
	push hl			;428f
	ld h,000h		;4290
	ld l,a			;4292
	call por_8		;4293   ; por 8
	ld de,00000h		;4296   ; la tabla de patrones
	add hl,de			;4299
	ex de,hl			;429a
	pop hl			;429b
	ld a,(0c837h)		;429c   ; cuantos tercios
	dec a			;429f   ; cuantos tercios: 1?
	jr z,sube_letra_grande_42AD		;42a0
	ld b,a			;42a2
sube_letra_grande_42A3:
	ex de,hl			;42a3
	push de			;42a4
	ld de,00800h		;42a5   ; formas: tercio 2, caracter 00
	add hl,de			;42a8
	pop de			;42a9
	ex de,hl			;42aa
	djnz sube_letra_grande_42A3		;42ab
sube_letra_grande_42AD:
	ld a,(0c836h)		;42ad   ; alto de la letra grande
	ld b,a			;42b0
sube_letra_grande_42B1:
	push bc			;42b1   ; se guarda
	push de			;42b2
	push hl			;42b3
	ld bc,00008h		;42b4   ; 8 bytes
	push de			;42b7
	call 0005ch		;42b8   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;42bb
	ex de,hl			;42bc
	ld bc,02000h		;42bd   ; la tabla de colores
	add hl,bc			;42c0
	ld a,(0c804h)		;42c1   ; 0xC804: el color de la letra grande
	ld bc,00008h		;42c4   ; 8 bytes
	call 00056h		;42c7   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;42ca
	pop de			;42cb
	ex de,hl			;42cc
	ld bc,00800h		;42cd   ; el siguiente tercio
	add hl,bc			;42d0
	ex de,hl			;42d1
	pop bc			;42d2
	djnz sube_letra_grande_42B1		;42d3
	jr recupera		;42d5
texto:		; El texto de detras del call, hasta un 0
	ex (sp),hl			;42d7   ; HL = lo que sigue al call
	push af			;42d8
texto_42D9:
	ld a,(hl)			;42d9   ; la letra
	inc hl			;42da
	or a			;42db   ; el 0 acaba
	jr nz,texto_42E1		;42dc
	pop af			;42de
	ex (sp),hl			;42df   ; vuelve detras del texto
	ret			;42e0
texto_42E1:
	call letra		;42e1   ; la letra
	jr texto_42D9		;42e4   ; y otra
texto_en:		; Fila, columna y texto, detras del call
	ex (sp),hl			;42e6
	push af			;42e7
	ld a,(hl)			;42e8
	inc hl			;42e9
	ld (0c805h),a		;42ea   ; fila donde se escribe
	ld a,(hl)			;42ed
	inc hl			;42ee
	ld (0c806h),a		;42ef   ; columna donde se escribe
	jr texto_42D9		;42f2
caracteres:		; Los caracteres de detras del call, tal cual
	ex (sp),hl			;42f4
	push af			;42f5
caracteres_42F6:
	ld a,(hl)			;42f6
	inc hl			;42f7
	or a			;42f8   ; el 0 acaba
	jr nz,caracteres_42FE		;42f9
	pop af			;42fb
	ex (sp),hl			;42fc   ; vuelve detras del texto
	ret			;42fd
caracteres_42FE:
	add a,030h		;42fe
	call letra		;4300   ; FILVRM
	jr caracteres_42F6		;4303
caracteres_en:		; Fila, columna y caracteres, detras del call
	ex (sp),hl			;4305
	push af			;4306
	ld a,(hl)			;4307
	inc hl			;4308
	ld (0c805h),a		;4309   ; 0xC805: la fila donde se escribe
	ld a,(hl)			;430c
	inc hl			;430d
	ld (0c806h),a		;430e   ; 0xC806: la columna donde se escribe
	jr caracteres_42F6		;4311
copia_vram:		; BC bytes de la VRAM en HL a la VRAM en DE
	push af			;4313   ; se guarda
	push bc			;4314
	push de			;4315
	push hl			;4316
copia_vram_4317:
	call 0004ah		;4317   ; BIOS RDVRM - Reads the content of VRAM | RDVRM
	ex de,hl			;431a
	call 0004dh		;431b   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ex de,hl			;431e
	inc hl			;431f
	inc de			;4320
	dec bc			;4321   ; uno menos
	ld a,c			;4322   ; quedan?
	or b			;4323
	jr nz,copia_vram_4317		;4324
recupera:		; Los registros guardados, y vuelve
	pop hl			;4326
	pop de			;4327
	pop bc			;4328
	pop af			;4329
	ret			;432a
a_vram:		; A por el puerto de datos del VDP
	push bc			;432b   ; se guarda
	ld bc,(00007h)		;432c   ; el puerto de datos, de la BIOS
	out (c),a		;4330   ; escrito
	pop bc			;4332
	ret			;4333
de_vram:		; A = el byte siguiente de la VRAM
	push bc			;4334   ; se guarda
	ld bc,(00006h)		;4335   ; el puerto de datos, de la BIOS
	in a,(c)		;4339
	pop bc			;433b
	ret			;433c

; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
mandos_al_pulsar:		; A = los bits que se repiten en vez de valer siempre
	push af			;433d   ; se guarda
	push bc			;433e
	push de			;433f
	push hl			;4340
	ld (0c813h),a		;4341   ; 0xC813: que bits del mando solo valen al pulsar
	xor a			;4344
	ld (0f3dbh),a		;4345   ; CLIKSW: sin clic
	ld hl,0c80eh		;4348   ; 0xC80E: lo ultimo leido de los mandos
	ld b,006h		;434b   ; los tres mandos y sus copias
mandos_al_pulsar_434D:
	ld (hl),a			;434d   ; a mando 1, antes
	inc hl			;434e
	djnz mandos_al_pulsar_434D		;434f
	jr recupera		;4351
lee_mando_1:		; El mando 1: 0 izquierda, 1 arriba, 2 derecha, 3 abajo, 4 disparo y 5 bomba
	push bc			;4353   ; se guarda
	push de			;4354
	push hl			;4355
	ld a,001h		;4356   ; el mando 1
	call 000d5h		;4358   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	call rumbo_a_bits		;435b   ; de rumbo a bits
	ld d,a			;435e
	ld a,001h		;435f   ; el boton A del mando 1
	call 000d8h		;4361   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;4364   ; 0xFF si esta pulsado
	jr nz,lee_mando_1_4369		;4365
	set 4,d		;4367   ; dispara
lee_mando_1_4369:
	ld a,003h		;4369   ; el boton B del mando 1
	call 000d8h		;436b   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;436e   ; 0xFF si esta pulsado
	jr nz,lee_mando_1_4373		;436f
	set 5,d		;4371   ; bomba
lee_mando_1_4373:
	ld a,d			;4373
	ld hl,0c80eh		;4374   ; 0xC80E: lo ultimo del mando 2
	call repeticion		;4377   ; solo lo que cambia
	pop hl			;437a
	pop de			;437b
	pop bc			;437c
	ret			;437d
lee_teclado:		; Los cursores; espacio o X, disparo; Z, bomba; ESC, pausa
	push bc			;437e   ; se guarda
	push de			;437f
	push hl			;4380
	ld a,000h		;4381   ; los cursores
	call 000d5h		;4383   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	call rumbo_a_bits		;4386   ; de rumbo a bits
	ld d,a			;4389
	ld a,008h		;438a   ; la fila 8
	call 00141h		;438c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 0,a		;438f   ; el espacio
	jr nz,lee_teclado_4395		;4391
	set 4,d		;4393   ; dispara
lee_teclado_4395:
	ld a,005h		;4395   ; la fila 5
	call 00141h		;4397   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 5,a		;439a   ; la X
	jr nz,lee_teclado_43A0		;439c
	set 4,d		;439e   ; dispara
lee_teclado_43A0:
	bit 7,a		;43a0   ; la Z
	jr nz,lee_teclado_43A6		;43a2
	set 5,d		;43a4   ; bomba
lee_teclado_43A6:
	ld a,007h		;43a6   ; la fila 7
	call 00141h		;43a8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 2,a		;43ab   ; ESC
	jr nz,lee_teclado_43B1		;43ad
	set 6,d		;43af   ; pausa
lee_teclado_43B1:
	ld a,d			;43b1
	ld hl,0c80fh		;43b2   ; 0xC80F: lo ultimo del teclado
	call repeticion		;43b5   ; solo lo que cambia
	pop hl			;43b8
	pop de			;43b9
	pop bc			;43ba
	ret			;43bb
rumbo_a_bits:		; El rumbo de GTSTCK en bits
	ld h,000h		;43bc
	ld l,a			;43be   ; HL = el rumbo
	ld de,043c5h		;43bf   ; la tabla
	add hl,de			;43c2
	ld a,(hl)			;43c3   ; sus bits
	ret			;43c4

; ----------------------------------------------------------------------
; DATOS rumbos: Los bits de los nueve rumbos
;   0x43c5..0x43ce  (9 bytes)
DATA_rumbos:
	defb 000h,002h,006h,004h,00ch,008h,009h,001h,003h	; 43c5  .........

; ======================================================================
; CODIGO 0x43ce..0x4420  (82 bytes)
; ======================================================================


repeticion:		; De los bits de 0xC813, solo los que acaban de pulsarse o les toca repetirse
	ld b,a			;43ce   ; B = lo de ahora
	xor (hl)			;43cf   ; lo que ha cambiado
	and b			;43d0   ; y ahora esta pulsado
	ld (hl),b			;43d1   ; se guarda para la proxima
	ld b,a			;43d2
	push bc			;43d3
	push hl			;43d4
	ld a,(0c813h)		;43d5   ; botones que se repiten
	cpl			;43d8
	and (hl)			;43d9
	ld hl,0c81dh		;43da   ; los retrasos de la repeticion
	ld e,(hl)			;43dd   ; los retrasos
	inc hl			;43de
	ld d,(hl)			;43df
	ld hl,0c81fh		;43e0   ; la cuenta de cada bit
	ld c,000h		;43e3
	ld b,007h		;43e5   ; siete botones
repeticion_43E7:
	srl a		;43e7
	push af			;43e9
	jr nc,repeticion_43F5		;43ea
	dec (hl)			;43ec   ; un cuadro menos
	jr nz,repeticion_43F5		;43ed
	ld a,c			;43ef
	add a,080h		;43f0
	ld c,a			;43f2
	ld a,(de)			;43f3   ; otra vez el retraso
	ld (hl),a			;43f4   ; a cuentas de la repeticion
repeticion_43F5:
	pop af			;43f5
	inc de			;43f6
	inc hl			;43f7
	srl c		;43f8
	djnz repeticion_43E7		;43fa
	ld a,c			;43fc
	pop hl			;43fd
	pop bc			;43fe
	push af			;43ff
	ld a,b			;4400
	ld hl,0c813h		;4401   ; botones que se repiten
	and (hl)			;4404
	ld c,a			;4405
	pop af			;4406
	ld b,a			;4407
	ld a,(hl)			;4408   ; botones que se repiten
	cpl			;4409
	and b			;440a
	or c			;440b
	ret			;440c
repeticion_empieza:		; Las cuentas de la repeticion, a su valor
	ld hl,0c81dh		;440d   ; los retrasos de la repeticion
	ld a,(hl)			;4410   ; los retrasos de la repeticion
	inc hl			;4411
	ld h,(hl)			;4412
	ld l,a			;4413   ; en HL
	ld de,0c81fh		;4414   ; cuentas de la repeticion
	ld b,007h		;4417   ; 7 veces
repeticion_empieza_4419:
	ld a,(hl)			;4419
	inc hl			;441a
	ld (de),a			;441b
	inc de			;441c
	djnz repeticion_empieza_4419		;441d   ; las 7
	ret			;441f

; ----------------------------------------------------------------------
; DATOS retrasos_menu: Los retrasos de la repeticion: 1 para todo...
;   0x4420..0x4427  (7 bytes)
DATA_retrasos_menu:
	defb 001h,001h,001h,001h,001h,001h,001h	; 4420

; ----------------------------------------------------------------------
; DATOS retrasos_otros: ...y otros mas lentos, que nadie usa
;   0x4427..0x442e  (7 bytes)
DATA_retrasos_otros:
	defb 030h,030h,030h,030h,030h,030h,030h	; 4427

; ======================================================================
; CODIGO 0x442e..0x4471  (67 bytes)
; ======================================================================


por_64:		; HL por 64
	add hl,hl			;442e   ; x2
por_32:		; HL por 32
	add hl,hl			;442f   ; x4
	add hl,hl			;4430
por_8:		; HL por 8
	add hl,hl			;4431
	add hl,hl			;4432
	add hl,hl			;4433
	ret			;4434
espera:		; 0x1000 vueltas
	push af			;4435   ; se guarda
	push bc			;4436
	ld bc,01000h		;4437   ; 4.096
espera_443A:
	ex (sp),hl			;443a   ; dos `ex (sp),hl` que solo gastan tiempo
	ex (sp),hl			;443b   ; y otra vez
	dec bc			;443c   ; una menos
	ld a,c			;443d   ; ha llegado a cero?
	or b			;443e
	jr nz,espera_443A		;443f
	pop bc			;4441
	pop af			;4442
	ret			;4443
espera_larga:		; Sin llamar: 255 veces 255 vueltas
	push bc			;4444   ; se guarda
	ld b,0ffh		;4445
espera_larga_4447:
	push bc			;4447   ; se guarda
	ld b,0ffh		;4448   ; 255 veces
espera_larga_444A:
	djnz espera_larga_444A		;444a   ; las 255
	pop bc			;444c
	djnz espera_larga_4447		;444d
	pop bc			;444f
	ret			;4450

; ----------------------------------------------------------------------
; ===== NUMEROS =====
; ----------------------------------------------------------------------
a_cinco_cifras:		; La palabra de (HL), en cinco cifras en 0xC93E
	push af			;4451   ; se guarda
	push bc			;4452
	push de			;4453
	push hl			;4454
	ld a,005h		;4455   ; cinco cifras
	ld e,(hl)			;4457   ; DE = la palabra de (HL)
	inc hl			;4458
	ld d,(hl)			;4459
a_cinco_cifras_445A:
	ld bc,00000h		;445a   ; 32 bits: los altos a cero
	ld hl,0c93eh		;445d   ; 0xC93E: las cifras de un numero
	call a_cifras		;4460   ; BC
	jp recupera		;4463   ; los registros guardados, y vuelve
a_dos_cifras:		; El byte de (HL), en dos cifras en 0xC93E
	push af			;4466   ; se guarda
	push bc			;4467
	push de			;4468
	push hl			;4469
	ld a,002h		;446a   ; dos cifras
	ld d,000h		;446c   ; el byte alto a cero
	ld e,(hl)			;446e
	jr a_cinco_cifras_445A		;446f

; ----------------------------------------------------------------------
; DATOS potencias: Las potencias de diez, de 1 a 1.000.000.000
;   0x4471..0x4499  (40 bytes)
DATA_potencias:
	defb 001h,000h,000h,000h,00ah,000h,000h,000h,064h,000h,000h,000h,0e8h,003h,000h,000h	; 4471  ........d.......
	defb 010h,027h,000h,000h,0a0h,086h,001h,000h,040h,042h,00fh,000h,080h,096h,098h,000h	; 4481  .'......@B......
	defb 000h,0e1h,0f5h,005h,000h,0cah,09ah,03bh	; 4491  .......;

; ======================================================================
; CODIGO 0x4499..0x48a4  (1035 bytes)
; ======================================================================


a_cifras:		; BC:DE en A cifras en HL
	ld (0c807h),a		;4499   ; 0xC807: cuantas cifras
	ld (0c808h),hl		;449c   ; 0xC808: donde van las cifras
	ld (0c80ah),de		;449f   ; 0xC80A: el numero, 16 bits bajos
	ld (0c80ch),bc		;44a3   ; 0xC80C: el numero, 16 bits altos
	ld a,00ah		;44a7   ; diez potencias, de la mayor a la menor
a_cifras_44A9:
	push af			;44a9   ; se guarda
	ld hl,0446dh		;44aa   ; cuatro bytes antes de la tabla
	add a,a			;44ad   ; cuatro bytes por potencia
	add a,a			;44ae
	ld d,000h		;44af
	ld e,a			;44b1
	add hl,de			;44b2
	xor a			;44b3   ; ninguna resta todavia
a_cifras_44B4:
	call resta_potencia		;44b4   ; cabe otra vez?
	jr c,a_cifras_44C5		;44b7
	add a,001h		;44b9   ; una mas
	ld (0c80ah),de		;44bb   ; lo que queda
	ld (0c80ch),bc		;44bf   ; 0xC80C: el numero, 16 bits altos
	jr a_cifras_44B4		;44c3
a_cifras_44C5:
	ld b,a			;44c5   ; la cifra
	pop af			;44c6
	ld c,a			;44c7
	ld a,(0c807h)		;44c8   ; 0xC807: cuantas cifras
	cp c			;44cb   ; se piden tantas cifras?
	jr c,a_cifras_44DA		;44cc
	sub c			;44ce   ; su sitio
	ld e,a			;44cf
	ld d,000h		;44d0
	ld hl,(0c808h)		;44d2   ; 0xC808: donde van las cifras
	add hl,de			;44d5
	ld a,030h		;44d6   ; en ASCII
	or b			;44d8
	ld (hl),a			;44d9
a_cifras_44DA:
	ld a,c			;44da
	dec a			;44db   ; la potencia siguiente
	jr nz,a_cifras_44A9		;44dc
	ret			;44de
resta_potencia:		; BC:DE menos la potencia de HL; acarreo si no cabe
	push hl			;44df   ; se guarda
	ld e,(hl)			;44e0   ; DE = la palabra de (HL)
	inc hl			;44e1
	ld d,(hl)			;44e2
	inc hl			;44e3
	ld c,(hl)			;44e4
	inc hl			;44e5
	ld b,(hl)			;44e6
	ld hl,(0c80ah)		;44e7   ; 0xC80A: el numero, 16 bits bajos
	or a			;44ea
	sbc hl,de		;44eb   ; los 16 bits bajos
	ex de,hl			;44ed
	ld hl,(0c80ch)		;44ee   ; 0xC80C: el numero, 16 bits altos
	sbc hl,bc		;44f1   ; y los altos, con el acarreo
	ld b,h			;44f3
	ld c,l			;44f4
	pop hl			;44f5
	ret			;44f6
lee_mandos:		; El teclado y el mando 1, juntos
	push bc			;44f7   ; se guarda
	call lee_teclado		;44f8   ; el teclado
	ld b,a			;44fb   ; aparte
	call lee_mando_1		;44fc   ; el mando 1
	or b			;44ff   ; juntos
	pop bc			;4500
	ret			;4501

; ----------------------------------------------------------------------
; ===== SPRITES FUERA =====
; ----------------------------------------------------------------------
sprites_fuera:		; Los 32 sprites de las dos tablas (0x1C00 y 0x1E00), fuera
	ld hl,01c00h		;4502   ; sprites, tabla 0
	ld b,002h		;4505   ; dos tablas
sprites_fuera_4507:
	push hl			;4507   ; se guarda
	push bc			;4508
	ld b,020h		;4509   ; 32 veces
sprites_fuera_450B:
	call 00053h		;450b   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;450e   ; sin que la interrupcion toque el VDP
	ld a,0dch		;450f   ; linea 220
	call a_vram		;4511   ; A por el puerto de datos del VDP
	ei			;4514
	ld de,00004h		;4515
	add hl,de			;4518
	djnz sprites_fuera_450B		;4519   ; las 32
	pop bc			;451b
	pop hl			;451c
	ld de,00200h		;451d
	add hl,de			;4520
	djnz sprites_fuera_4507		;4521
	ret			;4523
objetos_fuera:		; Los sprites de los objetos y sus sombras, en las dos tablas
	ld hl,01c08h		;4524   ; sprites, tabla 0
	ld b,002h		;4527
objetos_fuera_4529:
	push hl			;4529   ; se guarda
	push bc			;452a
	ld b,002h		;452b
objetos_fuera_452D:
	push bc			;452d   ; se guarda
	push hl			;452e
	ld b,00eh		;452f   ; 14 veces
objetos_fuera_4531:
	call 00053h		;4531   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;4534   ; sin que la interrupcion toque el VDP
	ld a,0dch		;4535
	call a_vram		;4537   ; A por el puerto de datos del VDP
	ei			;453a
	ld de,00004h		;453b
	add hl,de			;453e
	djnz objetos_fuera_4531		;453f   ; las 14
	pop hl			;4541
	pop bc			;4542
	ld de,00040h		;4543
	add hl,de			;4546
	djnz objetos_fuera_452D		;4547
	pop bc			;4549
	pop hl			;454a
	ld de,00200h		;454b
	add hl,de			;454e
	djnz objetos_fuera_4529		;454f
	ret			;4551
nave_fuera:		; Los dos sprites de la nave y los de su sombra
	ld hl,01c00h		;4552   ; sprites, tabla 0
	ld b,002h		;4555
nave_fuera_4557:
	push hl			;4557   ; se guarda
	push bc			;4558
	ld b,002h		;4559
nave_fuera_455B:
	push bc			;455b   ; se guarda
	push hl			;455c
	ld b,002h		;455d   ; 2 veces
nave_fuera_455F:
	call 00053h		;455f   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;4562   ; sin que la interrupcion toque el VDP
	ld a,0dch		;4563
	call a_vram		;4565   ; A por el puerto de datos del VDP
	ei			;4568
	ld de,00004h		;4569
	add hl,de			;456c
	djnz nave_fuera_455F		;456d   ; las 2
	pop hl			;456f
	pop bc			;4570
	ld de,00040h		;4571
	add hl,de			;4574
	djnz nave_fuera_455B		;4575
	pop bc			;4577
	pop hl			;4578
	ld de,00200h		;4579
	add hl,de			;457c
	djnz nave_fuera_4557		;457d
	ret			;457f
explosion_fuera:		; Los sprites de la explosion de la nave
	ld hl,01c0ch		;4580   ; sprites, tabla 0
	ld b,002h		;4583
explosion_fuera_4585:
	push hl			;4585   ; se guarda
	push bc			;4586
	ld b,002h		;4587
explosion_fuera_4589:
	push bc			;4589   ; se guarda
	push hl			;458a
	ld b,005h		;458b   ; 5 veces
explosion_fuera_458D:
	call 00053h		;458d   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;4590   ; sin que la interrupcion toque el VDP
	ld a,0dch		;4591
	call a_vram		;4593   ; A por el puerto de datos del VDP
	ei			;4596
	ld de,00004h		;4597
	add hl,de			;459a
	djnz explosion_fuera_458D		;459b   ; las 5
	pop hl			;459d
	pop bc			;459e
	ld de,00040h		;459f
	add hl,de			;45a2
	djnz explosion_fuera_4589		;45a3
	pop bc			;45a5
	pop hl			;45a6
	ld de,00200h		;45a7
	add hl,de			;45aa
	djnz explosion_fuera_4585		;45ab
	ret			;45ad

; ----------------------------------------------------------------------
; ===== CUENTAS =====
; ----------------------------------------------------------------------
divide:		; Sin llamar: HL entre BC, con signo
	bit 7,h		;45ae
	jr z,divide_45BB		;45b0
	call cambia_signo		;45b2   ; HL = -HL
	call divide_45BB		;45b5
	neg		;45b8
	ret			;45ba
divide_45BB:
	ld de,00000h		;45bb
	ld c,a			;45be
	ld b,010h		;45bf
divide_45C1:
	push bc			;45c1   ; se guarda
	add hl,hl			;45c2
	rl e		;45c3
	rl d		;45c5
	ex de,hl			;45c7
	ld b,000h		;45c8   ; 256 veces
	or a			;45ca
	sbc hl,bc		;45cb
	jr c,divide_45D0		;45cd
	inc de			;45cf
divide_45D0:
	ex de,hl			;45d0
	pop bc			;45d1
	djnz divide_45C1		;45d2   ; las 256
	ld a,l			;45d4
	ret			;45d5
multiplica_signo:		; HL = A x B, con el signo de A
	or a			;45d6
	jp p,multiplica		;45d7   ; HL = A x B
	neg		;45da
	call multiplica		;45dc   ; HL = A x B
	call cambia_signo		;45df   ; HL = -HL
	ret			;45e2
multiplica:		; HL = A x B
	ld d,000h		;45e3
	ld e,b			;45e5
	ld b,000h		;45e6
	ld c,a			;45e8
	ld hl,00000h		;45e9
multiplica_45EC:
	ld a,c			;45ec   ; quedan?
	or b			;45ed
	ret z			;45ee
	srl b		;45ef   ; de bit en bit
	rr c		;45f1
	jr nc,multiplica_45F6		;45f3
	add hl,de			;45f5
multiplica_45F6:
	sla e		;45f6
	rl d		;45f8
	jr multiplica_45EC		;45fa
cambia_signo:		; HL = -HL
	push de			;45fc   ; se guarda
	ld de,00000h		;45fd
	ex de,hl			;4600
	or a			;4601
	sbc hl,de		;4602
	pop de			;4604
	ret			;4605
reloj_guion:		; Un paso del reloj del guion: cada 0xC899 cuadros, 0xC896 = 1
	ld hl,0c895h		;4606   ; reloj del guion
	dec (hl)			;4609   ; reloj del guion: uno menos
	jr nz,reloj_guion_4615		;460a
	ld a,(0c899h)		;460c   ; cuadros por paso del guion
	ld (hl),a			;460f   ; a reloj del guion
	ld a,001h		;4610
	ld (0c896h),a		;4612   ; 1: toca un paso del guion
reloj_guion_4615:
	ret			;4615

; ----------------------------------------------------------------------
; ===== DIBUJOS A LA VRAM =====
; ----------------------------------------------------------------------
sube_nave:		; Los sprites de la nave en sus cinco posturas, y su sombra
	ld hl,08665h		;4616   ; la nave en sus cinco posturas, de 16x16 y dos colores
	ld de,03800h		;4619   ; formas de sprite, la 00
	ld bc,00140h		;461c
	call 0005ch		;461f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,087a5h		;4622   ; la sombra, en cuatro tamanos
	ld de,039e0h		;4625   ; formas de sprite, la 3C
	ld bc,00080h		;4628
	call 0005ch		;462b   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;462e
sube_figura:		; Los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
	push de			;462f   ; se guarda
	push hl			;4630
	push af			;4631
	xor a			;4632
	ld b,003h		;4633   ; 3 veces
sube_figura_4635:
	sla a		;4635
	sla c		;4637
	jr nc,sube_figura_463C		;4639
	inc a			;463b
sube_figura_463C:
	djnz sube_figura_4635		;463c   ; las 3
	ld b,a			;463e
	pop af			;463f
	ld hl,03800h		;4640   ; formas de sprite, la 00
	add hl,bc			;4643
	ld d,h			;4644
	ld e,l			;4645
	pop hl			;4646
	ld c,a			;4647
	xor a			;4648
	ld b,005h		;4649   ; 5 veces
sube_figura_464B:
	sla a		;464b
	sla c		;464d
	jr nc,sube_figura_4652		;464f
	inc a			;4651
sube_figura_4652:
	djnz sube_figura_464B		;4652   ; las 5
	ld b,a			;4654
	add hl,bc			;4655
	ld bc,00020h		;4656
	di			;4659   ; sin que la interrupcion toque el VDP
	call 0005ch		;465a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ei			;465d
	pop de			;465e
	ret			;465f
pinta_suelo:		; El cielo y el horizonte del mapa en RAM, y la tabla de casillas del suelo
	ld hl,0dc10h		;4660   ; el mapa del cielo
	ld de,01800h		;4663   ; desde arriba
	ld b,00eh		;4666   ; 14 filas
pinta_suelo_4668:
	call fila_mapa		;4668   ; 22 casillas del mapa a la pantalla
	djnz pinta_suelo_4668		;466b
	ld hl,0dc10h		;466d   ; y otra vez las dos primeras
	ld b,002h		;4670   ; 2 veces
pinta_suelo_4672:
	call fila_mapa		;4672   ; 22 casillas del mapa a la pantalla
	push de			;4675
	ld de,00016h		;4676
	add hl,de			;4679
	pop de			;467a
	djnz pinta_suelo_4672		;467b   ; las 2
	ld hl,01a00h		;467d   ; nombres: fila 16, columna 0
	ld a,050h		;4680   ; las ocho filas del suelo, con caracteres seguidos
	ld b,008h		;4682
pinta_suelo_4684:
	push bc			;4684   ; se guarda
	push af			;4685
	push af			;4686
	call 00053h		;4687   ; BIOS SETWRT - Enables VDP to write | SETWRT
	pop af			;468a
	di			;468b   ; sin que la interrupcion toque el VDP
	ld b,016h		;468c   ; 22 veces
pinta_suelo_468E:
	call a_vram		;468e   ; A por el puerto de datos del VDP
	add a,008h		;4691
	djnz pinta_suelo_468E		;4693   ; las 22
	ei			;4695
	pop af			;4696
	inc a			;4697
	ld bc,00020h		;4698
	push de			;469b
	ld de,00020h		;469c   ; una fila
	add hl,de			;469f   ; la fila siguiente
	pop de			;46a0
	pop bc			;46a1
	djnz pinta_suelo_4684		;46a2
pinta_suelo_46A4:
	ld hl,0dc10h		;46a4   ; las dos filas del horizonte, guardadas
	ld de,0c84ah		;46a7   ; horizonte, fila de arriba
	ld b,002h		;46aa
pinta_suelo_46AC:
	push bc			;46ac   ; se guarda
	ld b,016h		;46ad   ; 22 veces
pinta_suelo_46AF:
	ld a,(hl)			;46af   ; el mapa del cielo
	inc hl			;46b0
	ex de,hl			;46b1
	ld (hl),a			;46b2
	inc hl			;46b3
	ex de,hl			;46b4
	djnz pinta_suelo_46AF		;46b5   ; las 22
	ld de,0c860h		;46b7   ; horizonte, fila de abajo
	pop bc			;46ba
	djnz pinta_suelo_46AC		;46bb
	ret			;46bd
fila_mapa:		; 22 casillas del mapa a la pantalla
	push bc			;46be   ; se guarda
	ld bc,00016h		;46bf
	push hl			;46c2
	push de			;46c3
	call 0005ch		;46c4   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;46c7
	pop hl			;46c8
	ld a,e			;46c9
	add a,020h		;46ca
	ld e,a			;46cc
	jr nc,fila_mapa_46D0		;46cd
	inc d			;46cf
fila_mapa_46D0:
	pop bc			;46d0
	ret			;46d1
pinta_panel:		; El panel de la derecha, 10 columnas y 24 filas
	ld hl,09d11h		;46d2   ; el panel de la derecha, 24 filas de 10, comprimido
	ld de,0db20h		;46d5   ; el panel descomprimido
	call descomprime		;46d8   ; de HL a DE
	ld de,01816h		;46db   ; nombres: fila 0, columna 22
	ld hl,0db20h		;46de   ; el panel descomprimido
	ld b,018h		;46e1   ; 24 veces
pinta_panel_46E3:
	push bc			;46e3   ; se guarda
	push hl			;46e4
	call fila_panel		;46e5   ; diez casillas del panel
	pop hl			;46e8
	pop bc			;46e9
	push de			;46ea
	ld de,0000ah		;46eb
	add hl,de			;46ee
	pop de			;46ef
	djnz pinta_panel_46E3		;46f0   ; las 24
	ret			;46f2
fila_panel:		; Diez casillas del panel
	ld bc,0000ah		;46f3   ; diez casillas
	push de			;46f6
	call 0005ch		;46f7   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;46fa
	or a			;46fb
	ld a,e			;46fc
	add a,020h		;46fd   ; 32 mas alla
	ld e,a			;46ff
	jr nc,fila_panel_4704		;4700
	inc d			;4702   ; la fila siguiente
	or a			;4703
fila_panel_4704:
	ret			;4704
sube_jefe:		; Las formas del jefe, en los dos primeros tercios
	ld bc,001e8h		;4705
	ld de,00610h		;4708   ; formas: tercio 1, caracter C2
	push hl			;470b
	push bc			;470c
	call 0005ch		;470d   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4710
	pop hl			;4711
	ld de,00e10h		;4712   ; formas: tercio 2, caracter C2
	call 0005ch		;4715   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;4718
escenario:		; Las formas y los colores del fondo de la fase A (0-5)
	push af			;4719   ; se guarda
	ld hl,0c8fbh		;471a   ; fase, 0 a 5
	ld a,(hl)			;471d   ; la fase
	or a			;471e   ; fase, 0 a 5: 0?
	jr nz,escenario_4727		;471f
	ld hl,0a892h		;4721   ; sus tres dibujos
	ld de,0ab63h		;4724   ; sus colores
escenario_4727:
	cp 001h		;4727
	jr nz,escenario_4731		;4729
	ld hl,0a898h		;472b   ; los tres trozos de cada fase, +0x6
	ld de,0ab76h		;472e   ; los de la fase 2, que siguen en los del jefe 1
escenario_4731:
	cp 002h		;4731
	jr nz,escenario_473B		;4733
	ld hl,0a89eh		;4735   ; los tres trozos de cada fase, +0xC
	ld de,0ac12h		;4738   ; los de la fase 3
escenario_473B:
	cp 003h		;473b
	jr nz,escenario_4745		;473d
	ld hl,0a8a4h		;473f   ; los tres trozos de cada fase, +0x12
	ld de,0ac25h		;4742   ; los de la fase 4, que siguen en los del jefe 2
escenario_4745:
	cp 004h		;4745
	jr nz,escenario_474F		;4747
	ld hl,0a8aah		;4749   ; los tres trozos de cada fase, +0x18
	ld de,0acf0h		;474c   ; los de la fase 5
escenario_474F:
	cp 005h		;474f
	jr nz,escenario_4759		;4751
	ld hl,0a8b0h		;4753   ; los tres trozos de cada fase, +0x1E
	ld de,0ad03h		;4756   ; los de la fase 6, que siguen en los del jefe 3
escenario_4759:
	push de			;4759   ; se guarda
	ld c,(hl)			;475a   ; el primer trozo
	inc hl			;475b
	ld b,(hl)			;475c
	inc hl			;475d
	push hl			;475e
	ld h,b			;475f
	ld l,c			;4760
	ld bc,00080h		;4761
	ld de,00c10h		;4764   ; formas: tercio 2, caracter 82
	call 0005ch		;4767   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;476a
	ld c,(hl)			;476b   ; el segundo
	inc hl			;476c
	ld b,(hl)			;476d
	inc hl			;476e
	push hl			;476f
	ld h,b			;4770
	ld l,c			;4771
	ld bc,00080h		;4772
	ld de,00c90h		;4775   ; formas: tercio 2, caracter 92
	call 0005ch		;4778   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;477b
	ld c,(hl)			;477c   ; el tercero
	inc hl			;477d
	ld b,(hl)			;477e
	inc hl			;477f
	ld h,b			;4780
	ld l,c			;4781
	ld bc,00080h		;4782
	ld de,00d10h		;4785   ; formas: tercio 2, caracter A2
	call 0005ch		;4788   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;478b
	pop af			;478c
	ld bc,00190h		;478d   ; las formas
	ld hl,02400h		;4790   ; los colores del primer tercio
	push af			;4793
	push de			;4794
	call colores_fondo		;4795   ; colores comprimidos con el fondo cambiado
	pop de			;4798
	pop af			;4799
	ld hl,02c00h		;479a   ; y del segundo
	call colores_fondo		;479d   ; colores comprimidos con el fondo cambiado
	ret			;47a0
sube_fondo:		; Las piezas comunes del fondo, el suelo y sus colores
	ld hl,0a282h		;47a1   ; las piezas del horizonte y del cielo de las seis fases
	ld bc,00190h		;47a4
	ld de,00400h		;47a7   ; formas: tercio 1, caracter 80
	push hl			;47aa
	push bc			;47ab
	call 0005ch		;47ac   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;47af
	pop hl			;47b0
	ld de,00c00h		;47b1   ; formas: tercio 2, caracter 80
	push hl			;47b4
	push bc			;47b5
	call 0005ch		;47b6   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;47b9
	pop hl			;47ba
	ld de,01400h		;47bb   ; formas: tercio 3, caracter 80
	call 0005ch		;47be   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,00d90h		;47c1   ; formas: tercio 2, caracter B2
	ld a,000h		;47c4
	ld bc,00080h		;47c6
	call 00056h		;47c9   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0aa9eh		;47cc   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x1E8
	ld bc,00080h		;47cf
	ld de,00b80h		;47d2   ; formas: tercio 2, caracter 70
	call 0005ch		;47d5   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld bc,00400h		;47d8
	ld de,0ab63h		;47db   ; los colores del fondo de la fase 1
	ld hl,02400h		;47de   ; colores: tercio 1, caracter 80
	push de			;47e1
	call colores_rle		;47e2   ; colores comprimidos de DE a la VRAM en HL
	pop de			;47e5
	ld hl,02c00h		;47e6   ; colores: tercio 2, caracter 80
	push de			;47e9
	call colores_rle		;47ea   ; colores comprimidos de DE a la VRAM en HL
	pop de			;47ed
	ld hl,03400h		;47ee   ; colores: tercio 3, caracter 80
	call colores_rle		;47f1   ; colores comprimidos de DE a la VRAM en HL
	ld bc,00080h		;47f4
	ld hl,02b80h		;47f7   ; colores: tercio 2, caracter 70
	ld a,070h		;47fa
	call 00056h		;47fc   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0ce17h		;47ff   ; el suelo descomprimido
	ld bc,00580h		;4802
	ld de,01280h		;4805   ; formas: tercio 3, caracter 50
	push hl			;4808
	push bc			;4809
	call 0005ch		;480a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;480d
	pop hl			;480e
	ld hl,03280h		;480f   ; colores: tercio 3, caracter 50
	ld a,0e6h		;4812
	call 00056h		;4814   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ret			;4817
colores_rle:		; Colores comprimidos de DE a la VRAM en HL: 1 n v repite, 0 acaba
	call 00053h		;4818   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;481b   ; sin que la interrupcion toque el VDP
colores_rle_481C:
	ld a,(de)			;481c
	inc de			;481d
	or a			;481e
	jr nz,colores_rle_4823		;481f   ; un 0 acaba
	ei			;4821
	ret			;4822
colores_rle_4823:
	cp 001h		;4823   ; un 1: repetido
	jr nz,colores_rle_482C		;4825
	call colores_repite		;4827   ; el byte de DE, repetido
	jr colores_rle_482F		;482a
colores_rle_482C:
	call a_vram		;482c   ; si no, uno solo
colores_rle_482F:
	jr colores_rle_481C		;482f
colores_repite:		; El byte de DE, repetido
	ld a,(de)			;4831   ; el color
	inc de			;4832
	push af			;4833
	ld a,(de)			;4834   ; cuantas veces
	inc de			;4835
	ld b,a			;4836
	pop af			;4837
colores_repite_4838:
	call a_vram		;4838   ; cada uno
	djnz colores_repite_4838		;483b
	ret			;483d

; ----------------------------------------------------------------------
; ===== LA PAUSA =====
; ----------------------------------------------------------------------
pausa_abre:		; Guarda lo que hay debajo de la ventana y los sprites, y pinta el marco
	push af			;483e   ; se guarda
	push bc			;483f
	push hl			;4840
	ld hl,01902h		;4841   ; fila 8, columna 2
	call 00050h		;4844   ; BIOS SETRD - Enables VDP to read | SETRD
	ld hl,0c94ah		;4847   ; aqui
	ld b,008h		;484a   ; ocho filas
pausa_abre_484C:
	push bc			;484c   ; se guarda
	ld b,012h		;484d   ; de 18 casillas
pausa_abre_484F:
	di			;484f   ; sin que la interrupcion toque el VDP
	call de_vram		;4850   ; A = el byte siguiente de la VRAM
	ld (hl),a			;4853
	inc hl			;4854
	ei			;4855
	djnz pausa_abre_484F		;4856
	ld b,00eh		;4858   ; 14 veces
pausa_abre_485A:
	di			;485a   ; sin que la interrupcion toque el VDP
	call de_vram		;485b   ; A = el byte siguiente de la VRAM
	ei			;485e
	djnz pausa_abre_485A		;485f   ; las 14
	pop bc			;4861
	djnz pausa_abre_484C		;4862
	ld hl,01c00h		;4864   ; las alturas de los sprites, tabla 0
	call 00050h		;4867   ; BIOS SETRD - Enables VDP to read | SETRD
	ld de,0c9dah		;486a   ; alturas de los sprites, tabla 0
	ld b,020h		;486d   ; 32 veces
pausa_abre_486F:
	di			;486f   ; sin que la interrupcion toque el VDP
	call de_vram		;4870   ; A = el byte siguiente de la VRAM
	ld (de),a			;4873
	inc de			;4874
	call de_vram		;4875   ; A = el byte siguiente de la VRAM
	call de_vram		;4878   ; A = el byte siguiente de la VRAM
	call de_vram		;487b   ; A = el byte siguiente de la VRAM
	ei			;487e
	djnz pausa_abre_486F		;487f   ; las 32
	ld hl,01e00h		;4881   ; y tabla 1
	call 00050h		;4884   ; BIOS SETRD - Enables VDP to read | SETRD
	ld de,0c9fah		;4887   ; alturas de los sprites, tabla 1
	ld b,020h		;488a   ; 32 veces
pausa_abre_488C:
	di			;488c   ; sin que la interrupcion toque el VDP
	call de_vram		;488d   ; A = el byte siguiente de la VRAM
	ld (de),a			;4890
	inc de			;4891
	call de_vram		;4892   ; A = el byte siguiente de la VRAM
	call de_vram		;4895   ; A = el byte siguiente de la VRAM
	call de_vram		;4898   ; A = el byte siguiente de la VRAM
	ei			;489b
	djnz pausa_abre_488C		;489c   ; las 32
	call sprites_fuera		;489e   ; los 32 sprites de las dos tablas
	call caracteres_en		;48a1   ; en la fila 8, columna 2

; ----------------------------------------------------------------------
; DATOS pegado_48a4: detras del call: "//0/"
;   0x48a4..0x48a8  (4 bytes)
DATA_pegado_48a4:
	defb 008h,002h,030h,000h	; 48a4

; ======================================================================
; CODIGO 0x48a8..0x48b4  (12 bytes)
; ======================================================================


	ld b,010h		;48a8   ; 16 veces
pausa_abre_48AA:
	ld a,037h		;48aa
	call caracter		;48ac   ; escribe el caracter A tal cual
	djnz pausa_abre_48AA		;48af   ; las 16
	call caracteres		;48b1   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_48b4: detras del call: "6/"
;   0x48b4..0x48b6  (2 bytes)
DATA_pegado_48b4:
	defb 036h,000h	; 48b4

; ======================================================================
; CODIGO 0x48b6..0x48c2  (12 bytes)
; ======================================================================


	ld hl,00209h		;48b6
	ld b,006h		;48b9
pausa_abre_48BB:
	push bc			;48bb   ; se guarda
	ld (0c805h),hl		;48bc   ; fila donde se escribe
	call caracteres		;48bf   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_48c2: detras del call: "1/"
;   0x48c2..0x48c4  (2 bytes)
DATA_pegado_48c2:
	defb 031h,000h	; 48c2

; ======================================================================
; CODIGO 0x48c4..0x48d0  (12 bytes)
; ======================================================================


	ld b,010h		;48c4   ; 16 veces
pausa_abre_48C6:
	ld a,05bh		;48c6
	call letra		;48c8   ; escribe la letra A y pasa a la columna siguiente
	djnz pausa_abre_48C6		;48cb   ; las 16
	call caracteres		;48cd   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_48d0: detras del call: "5/"
;   0x48d0..0x48d2  (2 bytes)
DATA_pegado_48d0:
	defb 035h,000h	; 48d0

; ======================================================================
; CODIGO 0x48d2..0x48d9  (7 bytes)
; ======================================================================


	inc l			;48d2
	pop bc			;48d3
	djnz $-25		;48d4
	call caracteres_en		;48d6   ; en la fila 15, columna 2

; ----------------------------------------------------------------------
; DATOS pegado_48d9: detras del call: "//2/"
;   0x48d9..0x48dd  (4 bytes)
DATA_pegado_48d9:
	defb 00fh,002h,032h,000h	; 48d9

; ======================================================================
; CODIGO 0x48dd..0x48e9  (12 bytes)
; ======================================================================


	ld b,010h		;48dd   ; 16 veces
pausa_abre_48DF:
	ld a,033h		;48df
	call caracter		;48e1   ; escribe el caracter A tal cual
	djnz pausa_abre_48DF		;48e4   ; las 16
	call caracteres		;48e6   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_48e9: detras del call: "4/"
;   0x48e9..0x48eb  (2 bytes)
DATA_pegado_48e9:
	defb 034h,000h	; 48e9

; ======================================================================
; CODIGO 0x48eb..0x48f5  (10 bytes)
; ======================================================================


	pop hl			;48eb
	pop bc			;48ec
	pop af			;48ed
	ret			;48ee
pausa_cierra:		; Devuelve lo que habia debajo
	push bc			;48ef   ; se guarda
	push de			;48f0
	push hl			;48f1
	call situa		;48f2   ; fila 8, columna 2

; ----------------------------------------------------------------------
; DATOS pegado_48f5: detras del call: "//"
;   0x48f5..0x48f7  (2 bytes)
DATA_pegado_48f5:
	defb 008h,002h	; 48f5

; ======================================================================
; CODIGO 0x48f7..0x4a6a  (371 bytes)
; ======================================================================


	ld de,(0c805h)		;48f7   ; fila donde se escribe
	ld hl,0c94ah		;48fb   ; lo que habia debajo de la ventana
	ld b,008h		;48fe
pausa_cierra_4900:
	push bc			;4900   ; se guarda
	di			;4901   ; sin que la interrupcion toque el VDP
	ld b,012h		;4902   ; 18 veces
	call escribe_guardado		;4904   ; B caracteres guardados de HL
	ld bc,00012h		;4907
	add hl,bc			;490a
	inc e			;490b
	ld (0c805h),de		;490c   ; fila donde se escribe
	ei			;4910
	pop bc			;4911
	djnz pausa_cierra_4900		;4912   ; las 18
	ld hl,01c00h		;4914   ; sprites, tabla 0
	call 00053h		;4917   ; BIOS SETWRT - Enables VDP to write | SETWRT
	ld de,0c9dah		;491a   ; alturas de los sprites, tabla 0
	ld b,020h		;491d   ; 32 veces
pausa_cierra_491F:
	push bc			;491f   ; se guarda
	di			;4920   ; sin que la interrupcion toque el VDP
	ld a,(de)			;4921
	inc de			;4922
	call a_vram		;4923   ; A por el puerto de datos del VDP
	ei			;4926
	ld bc,00004h		;4927
	add hl,bc			;492a
	pop bc			;492b
	djnz pausa_cierra_491F		;492c   ; las 32
	ld hl,01e00h		;492e   ; sprites, tabla 1
	call 00053h		;4931   ; BIOS SETWRT - Enables VDP to write | SETWRT
	ld de,0c9fah		;4934   ; alturas de los sprites, tabla 1
	ld b,020h		;4937   ; 32 veces
pausa_cierra_4939:
	push bc			;4939   ; se guarda
	di			;493a   ; sin que la interrupcion toque el VDP
	ld a,(de)			;493b
	inc de			;493c
	call a_vram		;493d   ; A por el puerto de datos del VDP
	ei			;4940
	ld bc,00004h		;4941
	add hl,bc			;4944
	pop bc			;4945
	djnz pausa_cierra_4939		;4946   ; las 32
	pop hl			;4948
	pop de			;4949
	pop bc			;494a
	ret			;494b
borra_objetos:		; Las fichas de los enemigos, el objeto y los disparos, a cero
	ld hl,0cc7ah		;494c   ; las ocho fichas de los enemigos
	ld d,h			;494f
	ld e,l			;4950
	inc de			;4951
	ld (hl),000h		;4952
	ld bc,00087h		;4954
	ldir		;4957   ; copiado
	ld hl,0cc14h		;4959   ; la ficha del objeto
	ld d,h			;495c
	ld e,l			;495d
	inc de			;495e
	ld (hl),000h		;495f
	ld bc,00010h		;4961
	ldir		;4964   ; copiado
borra_disparos:		; Las cinco fichas de los disparos, a cero
	ld hl,0cc25h		;4966   ; las cinco fichas de los disparos
	ld d,h			;4969
	ld e,l			;496a
	inc de			;496b
	ld (hl),000h		;496c
	ld bc,00054h		;496e
	ldir		;4971   ; copiado
	ret			;4973

; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
juego:		; El mapa del cielo, los dibujos que van comprimidos, los mejores y al titulo
	ld hl,09d0bh		;4974   ; el mapa del cielo
	ld de,0dc10h		;4977   ; el mapa del cielo
	call descomprime		;497a   ; descomprimido
	ld hl,098a5h		;497d   ; la explosion
	ld de,0d578h		;4980   ; la explosion descomprimida
	call descomprime		;4983   ; de HL a DE
	ld hl,09a59h		;4986   ; la explosion de la nave
	ld de,0d778h		;4989   ; la explosion de la nave, descomprimida
	call descomprime		;498c   ; de HL a DE
	xor a			;498f
	ld (0c88ah),a		;4990   ; no se continua
	ld (0d397h),a		;4993   ; en que tabla de sprites se escribe
	ld hl,0419ah		;4996   ; los cinco mejores de salida
	ld de,0c906h		;4999   ; el nombre del mejor
	ld bc,00032h		;499c
	ldir		;499f   ; copiado
	ld a,0e0h		;49a1
	call mandos_al_pulsar		;49a3   ; A = los bits que se repiten en vez de valer siempre
	ld hl,04420h		;49a6   ; los retrasos de la repeticion
	ld (0c81dh),hl		;49a9   ; los retrasos de la repeticion
	call repeticion_empieza		;49ac   ; las cuentas de la repeticion, a su valor
	ld hl,01388h		;49af   ; la puntuacion mas alta, 5000
	ld (0c826h),hl		;49b2   ; la puntuacion mas alta
	call calla		;49b5   ; callado
	call empieza_sonido		;49b8   ; el motor de sonido, en marcha
	ld hl,0c8fbh		;49bb   ; fase, 0 a 5
	xor a			;49be
	ld (hl),a			;49bf   ; a fase, 0 a 5
	ld hl,0c8fdh		;49c0   ; vuelta
	ld a,001h		;49c3
	ld (hl),a			;49c5   ; a vuelta
titulo:		; El titulo, hasta que se pulse algo o pase el rato: entonces, la demostracion
	xor a			;49c6
	ld (0c88ch),a		;49c7   ; 1: pantalla encendida
	call pantalla_segun		;49ca   ; enciende o apaga la pantalla, segun 0xC88C
	xor a			;49cd
	ld (0c835h),a		;49ce   ; 1: demostracion
	call borra_objetos		;49d1   ; las fichas de los enemigos, el objeto y los disparos, a cero
	call sube_letras		;49d4   ; las 48 letras en los tres tercios, en blanco, y las piezas del marcado
	call sprites_fuera		;49d7   ; los 32 sprites de las dos tablas
	call borra_nombres		;49da   ; la tabla de nombres con el caracter vacio
	ld hl,0b21ch		;49dd   ; las formas del titulo
	ld de,0d878h		;49e0   ; formas del titulo descomprimidas
	call descomprime		;49e3   ; de HL a DE
	ld hl,0d878h		;49e6   ; formas del titulo descomprimidas
	ld bc,002a8h		;49e9
	ld de,00400h		;49ec   ; formas: tercio 1, caracter 80
	push hl			;49ef
	push bc			;49f0
	call 0005ch		;49f1   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;49f4
	pop hl			;49f5
	ld de,00c00h		;49f6   ; formas: tercio 2, caracter 80
	push hl			;49f9
	push bc			;49fa
	call 0005ch		;49fb   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;49fe
	pop hl			;49ff
	ld hl,09fceh		;4a00   ; el logotipo de namcot, nueve casillas
	ld bc,00048h		;4a03
	ld de,01400h		;4a06   ; formas: tercio 3, caracter 80
	call 0005ch		;4a09   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,03400h		;4a0c   ; colores: tercio 3, caracter 80
	ld a,080h		;4a0f
	ld bc,00048h		;4a11
	call 00056h		;4a14   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0b424h		;4a17   ; sus colores
	ld de,0d878h		;4a1a   ; formas del titulo descomprimidas
	call descomprime		;4a1d   ; de HL a DE
	ld hl,0d878h		;4a20   ; formas del titulo descomprimidas
	ld bc,002a8h		;4a23
	ld de,02400h		;4a26   ; colores: tercio 1, caracter 80
	push hl			;4a29
	push bc			;4a2a
	call 0005ch		;4a2b   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4a2e
	pop hl			;4a2f
	ld de,02c00h		;4a30   ; colores: tercio 2, caracter 80
	call 0005ch		;4a33   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0b3b1h		;4a36   ; sus casillas
	ld de,0dc3ch		;4a39   ; las casillas del titulo
	call descomprime		;4a3c   ; de HL a DE
	ld de,0dc3ch		;4a3f   ; las casillas del titulo
	ld hl,00202h		;4a42   ; fila 2, columna 2
	ld b,008h		;4a45   ; ocho filas
titulo_4A47:
	push bc			;4a47   ; se guarda
	push hl			;4a48
	ld (0c805h),hl		;4a49   ; fila donde se escribe
	ld b,01bh		;4a4c   ; de 27
titulo_4A4E:
	ld a,(de)			;4a4e
	inc de			;4a4f
	cp 0ffh		;4a50
	jr z,titulo_4A5B		;4a52
	add a,080h		;4a54   ; los caracteres, desde el 0x80
	call caracter		;4a56   ; escribe el caracter A tal cual
	jr titulo_4A60		;4a59
titulo_4A5B:
	ld a,05bh		;4a5b
	call letra		;4a5d   ; escribe la letra A y pasa a la columna siguiente
titulo_4A60:
	djnz titulo_4A4E		;4a60
	pop hl			;4a62
	inc l			;4a63
	pop bc			;4a64
	djnz titulo_4A47		;4a65
	call caracteres_en		;4a67   ; el logotipo de namcot

; ----------------------------------------------------------------------
; DATOS pegado_4a6a: detras del call: "////////////"
;   0x4a6a..0x4a76  (12 bytes)
DATA_pegado_4a6a:
	defb 013h,00bh,080h,081h,082h,083h,084h,085h,086h,087h,088h,000h	; 4a6a  ............

; ======================================================================
; CODIGO 0x4a76..0x4a79  (3 bytes)
; ======================================================================


	call texto_en		;4a76   ; en la fila 21, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4a79: detras del call: "//@ 1989 NAMCO LTD]/"
;   0x4a79..0x4a8d  (20 bytes)
DATA_pegado_4a79:
	defb 015h,007h,040h,020h,031h,039h,038h,039h,020h,04eh,041h,04dh,043h,04fh,020h,04ch	; 4a79  ..@ 1989 NAMCO L
	defb 054h,044h,05dh,000h	; 4a89

; ======================================================================
; CODIGO 0x4a8d..0x4a90  (3 bytes)
; ======================================================================


	call texto_en		;4a8d   ; en la fila 22, columna 6

; ----------------------------------------------------------------------
; DATOS pegado_4a90: detras del call: "//ALL RIGHTS RESERVED/"
;   0x4a90..0x4aa6  (22 bytes)
DATA_pegado_4a90:
	defb 016h,006h,041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h	; 4a90  ..ALL RIGHTS RES
	defb 045h,052h,056h,045h,044h,000h	; 4aa0

; ======================================================================
; CODIGO 0x4aa6..0x4aa9  (3 bytes)
; ======================================================================


	call rotulo		;4aa6   ; en la fila 15, columna 8, color 90

; ----------------------------------------------------------------------
; DATOS pegado_4aa9: detras del call: "/////PPUSH SPACE KEY/"
;   0x4aa9..0x4abe  (21 bytes)
DATA_pegado_4aa9:
	defb 001h,002h,00fh,008h,090h,050h,050h,055h,053h,048h,020h,053h,050h,041h,043h,045h	; 4aa9  .....PPUSH SPACE
	defb 020h,04bh,045h,059h,000h	; 4ab9

; ======================================================================
; CODIGO 0x4abe..0x4afc  (62 bytes)
; ======================================================================


	ld a,0ffh		;4abe
	ld (0c813h),a		;4ac0   ; botones que se repiten
	ld a,001h		;4ac3
	ld (0c88ch),a		;4ac5   ; 1: pantalla encendida
	call pantalla_segun		;4ac8   ; enciende o apaga la pantalla, segun 0xC88C
	ld a,0ffh		;4acb
	ld (0c813h),a		;4acd   ; botones que se repiten
	xor a			;4ad0
	ld (0c832h),a		;4ad1   ; MODE: 0 normal, 1 al reves
	call espera_mandos		;4ad4   ; espera a que se pulse algo
	or a			;4ad7
	jr z,titulo_4AE0		;4ad8
	xor a			;4ada   ; se juega
	ld (0c835h),a		;4adb   ; 1: demostracion
	jr titulo_4AE5		;4ade
titulo_4AE0:
	ld a,001h		;4ae0   ; demostracion
	ld (0c835h),a		;4ae2   ; 1: demostracion
titulo_4AE5:
	ld a,(0c835h)		;4ae5   ; 1: demostracion
	or a			;4ae8   ; 1: demostracion: 0?
	jp nz,partida		;4ae9   ; tres vidas, la primera fase y todo a su valor
	xor a			;4aec
	ld (0c88ch),a		;4aed   ; 1: pantalla encendida
	call pantalla_segun		;4af0   ; enciende o apaga la pantalla, segun 0xC88C
elige_modo:		; MODE 1, arriba es arriba; MODE 2, al reves, como un avion
	call borra_nombres		;4af3   ; la tabla de nombres con el caracter vacio
	call sube_fondo		;4af6   ; las piezas comunes del fondo, el suelo y sus colores
	call rotulo		;4af9   ; en la fila 2, columna 8, color 90

; ----------------------------------------------------------------------
; DATOS pegado_4afc: detras del call: "//////  MODE SELECT /"
;   0x4afc..0x4b11  (21 bytes)
DATA_pegado_4afc:
	defb 001h,001h,002h,008h,090h,0a0h,020h,020h,04dh,04fh,044h,045h,020h,053h,045h,04ch	; 4afc  ......  MODE SEL
	defb 045h,043h,054h,020h,000h	; 4b0c

; ======================================================================
; CODIGO 0x4b11..0x4b14  (3 bytes)
; ======================================================================


	call caracteres_en		;4b11   ; en la fila 8, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b14: detras del call: "//pq/"
;   0x4b14..0x4b19  (5 bytes)
DATA_pegado_4b14:
	defb 008h,007h,070h,071h,000h	; 4b14

; ======================================================================
; CODIGO 0x4b19..0x4b1c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b19   ; en la fila 9, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b1c: detras del call: "//rs/"
;   0x4b1c..0x4b21  (5 bytes)
DATA_pegado_4b1c:
	defb 009h,007h,072h,073h,000h	; 4b1c

; ======================================================================
; CODIGO 0x4b21..0x4b24  (3 bytes)
; ======================================================================


	call caracteres_en		;4b21   ; en la fila 14, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b24: detras del call: "//tu/"
;   0x4b24..0x4b29  (5 bytes)
DATA_pegado_4b24:
	defb 00eh,007h,074h,075h,000h	; 4b24

; ======================================================================
; CODIGO 0x4b29..0x4b2c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b29   ; en la fila 15, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b2c: detras del call: "//vw/"
;   0x4b2c..0x4b31  (5 bytes)
DATA_pegado_4b2c:
	defb 00fh,007h,076h,077h,000h	; 4b2c

; ======================================================================
; CODIGO 0x4b31..0x4b34  (3 bytes)
; ======================================================================


	call caracteres_en		;4b31   ; en la fila 11, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b34: detras del call: "//CD/"
;   0x4b34..0x4b39  (5 bytes)
DATA_pegado_4b34:
	defb 00bh,007h,043h,044h,000h	; 4b34

; ======================================================================
; CODIGO 0x4b39..0x4b3c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b39   ; en la fila 12, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4b3c: detras del call: "//EF/"
;   0x4b3c..0x4b41  (5 bytes)
DATA_pegado_4b3c:
	defb 00ch,007h,045h,046h,000h	; 4b3c

; ======================================================================
; CODIGO 0x4b41..0x4b44  (3 bytes)
; ======================================================================


	call caracteres_en		;4b41   ; en la fila 11, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_4b44: detras del call: "//xy/"
;   0x4b44..0x4b49  (5 bytes)
DATA_pegado_4b44:
	defb 00bh,004h,078h,079h,000h	; 4b44

; ======================================================================
; CODIGO 0x4b49..0x4b4c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b49   ; en la fila 12, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_4b4c: detras del call: "//z{/"
;   0x4b4c..0x4b51  (5 bytes)
DATA_pegado_4b4c:
	defb 00ch,004h,07ah,07bh,000h	; 4b4c

; ======================================================================
; CODIGO 0x4b51..0x4b54  (3 bytes)
; ======================================================================


	call caracteres_en		;4b51   ; en la fila 11, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_4b54: detras del call: "//|}/"
;   0x4b54..0x4b59  (5 bytes)
DATA_pegado_4b54:
	defb 00bh,00ah,07ch,07dh,000h	; 4b54

; ======================================================================
; CODIGO 0x4b59..0x4b5c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b59   ; en la fila 12, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_4b5c: detras del call: "//~//"
;   0x4b5c..0x4b61  (5 bytes)
DATA_pegado_4b5c:
	defb 00ch,00ah,07eh,07fh,000h	; 4b5c

; ======================================================================
; CODIGO 0x4b61..0x4b64  (3 bytes)
; ======================================================================


	call caracteres_en		;4b61   ; en la fila 8, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4b64: detras del call: "//pq/"
;   0x4b64..0x4b69  (5 bytes)
DATA_pegado_4b64:
	defb 008h,016h,070h,071h,000h	; 4b64

; ======================================================================
; CODIGO 0x4b69..0x4b6c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b69   ; en la fila 9, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4b6c: detras del call: "//rs/"
;   0x4b6c..0x4b71  (5 bytes)
DATA_pegado_4b6c:
	defb 009h,016h,072h,073h,000h	; 4b6c

; ======================================================================
; CODIGO 0x4b71..0x4b74  (3 bytes)
; ======================================================================


	call caracteres_en		;4b71   ; en la fila 14, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4b74: detras del call: "//tu/"
;   0x4b74..0x4b79  (5 bytes)
DATA_pegado_4b74:
	defb 00eh,016h,074h,075h,000h	; 4b74

; ======================================================================
; CODIGO 0x4b79..0x4b7c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b79   ; en la fila 15, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4b7c: detras del call: "//vw/"
;   0x4b7c..0x4b81  (5 bytes)
DATA_pegado_4b7c:
	defb 00fh,016h,076h,077h,000h	; 4b7c

; ======================================================================
; CODIGO 0x4b81..0x4b84  (3 bytes)
; ======================================================================


	call caracteres_en		;4b81   ; en la fila 11, columna 19

; ----------------------------------------------------------------------
; DATOS pegado_4b84: detras del call: "//xy/"
;   0x4b84..0x4b89  (5 bytes)
DATA_pegado_4b84:
	defb 00bh,013h,078h,079h,000h	; 4b84

; ======================================================================
; CODIGO 0x4b89..0x4b8c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b89   ; en la fila 12, columna 19

; ----------------------------------------------------------------------
; DATOS pegado_4b8c: detras del call: "//z{/"
;   0x4b8c..0x4b91  (5 bytes)
DATA_pegado_4b8c:
	defb 00ch,013h,07ah,07bh,000h	; 4b8c

; ======================================================================
; CODIGO 0x4b91..0x4b94  (3 bytes)
; ======================================================================


	call caracteres_en		;4b91   ; en la fila 11, columna 25

; ----------------------------------------------------------------------
; DATOS pegado_4b94: detras del call: "//|}/"
;   0x4b94..0x4b99  (5 bytes)
DATA_pegado_4b94:
	defb 00bh,019h,07ch,07dh,000h	; 4b94

; ======================================================================
; CODIGO 0x4b99..0x4b9c  (3 bytes)
; ======================================================================


	call caracteres_en		;4b99   ; en la fila 12, columna 25

; ----------------------------------------------------------------------
; DATOS pegado_4b9c: detras del call: "//~//"
;   0x4b9c..0x4ba1  (5 bytes)
DATA_pegado_4b9c:
	defb 00ch,019h,07eh,07fh,000h	; 4b9c

; ======================================================================
; CODIGO 0x4ba1..0x4ba4  (3 bytes)
; ======================================================================


	call rotulo		;4ba1   ; en la fila 20, columna 5, color 90

; ----------------------------------------------------------------------
; DATOS pegado_4ba4: detras del call: "/////>MODE 1/"
;   0x4ba4..0x4bb1  (13 bytes)
DATA_pegado_4ba4:
	defb 001h,003h,014h,005h,090h,03eh,04dh,04fh,044h,045h,020h,031h,000h	; 4ba4  .....>MODE 1.

; ======================================================================
; CODIGO 0x4bb1..0x4bb4  (3 bytes)
; ======================================================================


	call rotulo		;4bb1   ; en la fila 20, columna 20, color 50

; ----------------------------------------------------------------------
; DATOS pegado_4bb4: detras del call: "////PDMODE 2/"
;   0x4bb4..0x4bc1  (13 bytes)
DATA_pegado_4bb4:
	defb 001h,003h,014h,014h,050h,044h,04dh,04fh,044h,045h,020h,032h,000h	; 4bb4  ....PDMODE 2.

; ======================================================================
; CODIGO 0x4bc1..0x4bc4  (3 bytes)
; ======================================================================


	call rotulo		;4bc1   ; en la fila 7, columna 6, color A0

; ----------------------------------------------------------------------
; DATOS pegado_4bc4: detras del call: "/////m UP /"
;   0x4bc4..0x4bcf  (11 bytes)
DATA_pegado_4bc4:
	defb 001h,001h,007h,006h,0a0h,06dh,020h,055h,050h,020h,000h	; 4bc4  .....m UP .

; ======================================================================
; CODIGO 0x4bcf..0x4bd2  (3 bytes)
; ======================================================================


	call rotulo		;4bcf   ; en la fila 16, columna 6, color A0

; ----------------------------------------------------------------------
; DATOS pegado_4bd2: detras del call: "/////PDOWN/"
;   0x4bd2..0x4bdd  (11 bytes)
DATA_pegado_4bd2:
	defb 001h,003h,010h,006h,0a0h,050h,044h,04fh,057h,04eh,000h	; 4bd2  .....PDOWN.

; ======================================================================
; CODIGO 0x4bdd..0x4be0  (3 bytes)
; ======================================================================


	call rotulo		;4bdd   ; en la fila 7, columna 21, color A0

; ----------------------------------------------------------------------
; DATOS pegado_4be0: detras del call: "/////qDOWN/"
;   0x4be0..0x4beb  (11 bytes)
DATA_pegado_4be0:
	defb 001h,001h,007h,015h,0a0h,071h,044h,04fh,057h,04eh,000h	; 4be0  .....qDOWN.

; ======================================================================
; CODIGO 0x4beb..0x4bee  (3 bytes)
; ======================================================================


	call rotulo		;4beb   ; en la fila 16, columna 21, color A0

; ----------------------------------------------------------------------
; DATOS pegado_4bee: detras del call: "/////T UP /"
;   0x4bee..0x4bf9  (11 bytes)
DATA_pegado_4bee:
	defb 001h,003h,010h,015h,0a0h,054h,020h,055h,050h,020h,000h	; 4bee  .....T UP .

; ======================================================================
; CODIGO 0x4bf9..0x4c3d  (68 bytes)
; ======================================================================


	ld a,080h		;4bf9   ; musica 0x80
	call suena		;4bfb   ; pide el sonido A, salvo en la demostracion
	ld a,001h		;4bfe
	ld (0c88ch),a		;4c00   ; 1: pantalla encendida
	call pantalla_segun		;4c03   ; enciende o apaga la pantalla, segun 0xC88C
elige_modo_4C06:
	call lee_mandos		;4c06   ; el teclado y el mando 1, juntos
	bit 0,a		;4c09   ; izquierda?
	jr z,elige_modo_4C13		;4c0b
	xor a			;4c0d   ; el modo 1
	ld (0c832h),a		;4c0e   ; MODE: 0 normal, 1 al reves
	jr elige_modo_pinta		;4c11
elige_modo_4C13:
	bit 2,a		;4c13
	jr z,elige_modo_4C1E		;4c15
	ld a,001h		;4c17   ; el modo 2
	ld (0c832h),a		;4c19   ; MODE: 0 normal, 1 al reves
	jr elige_modo_pinta		;4c1c
elige_modo_4C1E:
	bit 4,a		;4c1e
	jr z,elige_modo_4C28		;4c20
	call calla		;4c22   ; 0xFF
	jp elige_modo_pinta_4CBF		;4c25
elige_modo_4C28:
	bit 5,a		;4c28
	jr z,elige_modo_4C32		;4c2a
	call calla		;4c2c   ; 0xFF
	jp elige_modo_pinta_4CBF		;4c2f
elige_modo_4C32:
	jr elige_modo_4C06		;4c32
elige_modo_pinta:		; Los dos modos, marcando el elegido
	ld a,(0c832h)		;4c34   ; MODE: 0 normal, 1 al reves
	or a			;4c37   ; MODE: 0 normal, 1 al reves: 0?
	jr nz,$+68		;4c38
	call texto_en		;4c3a   ; en la fila 11, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4c3d: detras del call: "//  /"
;   0x4c3d..0x4c42  (5 bytes)
DATA_pegado_4c3d:
	defb 00bh,016h,020h,020h,000h	; 4c3d

; ======================================================================
; CODIGO 0x4c42..0x4c45  (3 bytes)
; ======================================================================


	call texto_en		;4c42   ; en la fila 12, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4c45: detras del call: "//  /"
;   0x4c45..0x4c4a  (5 bytes)
DATA_pegado_4c45:
	defb 00ch,016h,020h,020h,000h	; 4c45

; ======================================================================
; CODIGO 0x4c4a..0x4c4d  (3 bytes)
; ======================================================================


	call caracteres_en		;4c4a   ; en la fila 11, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4c4d: detras del call: "//CD/"
;   0x4c4d..0x4c52  (5 bytes)
DATA_pegado_4c4d:
	defb 00bh,007h,043h,044h,000h	; 4c4d

; ======================================================================
; CODIGO 0x4c52..0x4c55  (3 bytes)
; ======================================================================


	call caracteres_en		;4c52   ; en la fila 12, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4c55: detras del call: "//EF/"
;   0x4c55..0x4c5a  (5 bytes)
DATA_pegado_4c55:
	defb 00ch,007h,045h,046h,000h	; 4c55

; ======================================================================
; CODIGO 0x4c5a..0x4c5d  (3 bytes)
; ======================================================================


	call rotulo		;4c5a   ; en la fila 20, columna 20, color 50

; ----------------------------------------------------------------------
; DATOS pegado_4c5d: detras del call: "////PDMODE 2/"
;   0x4c5d..0x4c6a  (13 bytes)
DATA_pegado_4c5d:
	defb 001h,003h,014h,014h,050h,044h,04dh,04fh,044h,045h,020h,032h,000h	; 4c5d  ....PDMODE 2.

; ======================================================================
; CODIGO 0x4c6a..0x4c6d  (3 bytes)
; ======================================================================


	call rotulo		;4c6a   ; en la fila 20, columna 5, color 90

; ----------------------------------------------------------------------
; DATOS pegado_4c6d: detras del call: "/////>MODE 1/"
;   0x4c6d..0x4c7a  (13 bytes)
DATA_pegado_4c6d:
	defb 001h,003h,014h,005h,090h,03eh,04dh,04fh,044h,045h,020h,031h,000h	; 4c6d  .....>MODE 1.

; ======================================================================
; CODIGO 0x4c7a..0x4c7f  (5 bytes)
; ======================================================================


	jr $-116		;4c7a
elige_modo_pinta_4C7C:
	call caracteres_en		;4c7c   ; en la fila 11, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4c7f: detras del call: "//CD/"
;   0x4c7f..0x4c84  (5 bytes)
DATA_pegado_4c7f:
	defb 00bh,016h,043h,044h,000h	; 4c7f

; ======================================================================
; CODIGO 0x4c84..0x4c87  (3 bytes)
; ======================================================================


	call caracteres_en		;4c84   ; en la fila 12, columna 22

; ----------------------------------------------------------------------
; DATOS pegado_4c87: detras del call: "//EF/"
;   0x4c87..0x4c8c  (5 bytes)
DATA_pegado_4c87:
	defb 00ch,016h,045h,046h,000h	; 4c87

; ======================================================================
; CODIGO 0x4c8c..0x4c8f  (3 bytes)
; ======================================================================


	call texto_en		;4c8c   ; en la fila 11, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4c8f: detras del call: "//  /"
;   0x4c8f..0x4c94  (5 bytes)
DATA_pegado_4c8f:
	defb 00bh,007h,020h,020h,000h	; 4c8f

; ======================================================================
; CODIGO 0x4c94..0x4c97  (3 bytes)
; ======================================================================


	call texto_en		;4c94   ; en la fila 12, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_4c97: detras del call: "//  /"
;   0x4c97..0x4c9c  (5 bytes)
DATA_pegado_4c97:
	defb 00ch,007h,020h,020h,000h	; 4c97

; ======================================================================
; CODIGO 0x4c9c..0x4c9f  (3 bytes)
; ======================================================================


	call rotulo		;4c9c   ; en la fila 20, columna 20, color 90

; ----------------------------------------------------------------------
; DATOS pegado_4c9f: detras del call: "/////DMODE 2/"
;   0x4c9f..0x4cac  (13 bytes)
DATA_pegado_4c9f:
	defb 001h,003h,014h,014h,090h,044h,04dh,04fh,044h,045h,020h,032h,000h	; 4c9f  .....DMODE 2.

; ======================================================================
; CODIGO 0x4cac..0x4caf  (3 bytes)
; ======================================================================


	call rotulo		;4cac   ; en la fila 20, columna 5, color 50

; ----------------------------------------------------------------------
; DATOS pegado_4caf: detras del call: "////P>MODE 1/"
;   0x4caf..0x4cbc  (13 bytes)
DATA_pegado_4caf:
	defb 001h,003h,014h,005h,050h,03eh,04dh,04fh,044h,045h,020h,031h,000h	; 4caf  ....P>MODE 1.

; ======================================================================
; CODIGO 0x4cbc..0x4d4d  (145 bytes)
; ======================================================================


	jp elige_modo_4C06		;4cbc
elige_modo_pinta_4CBF:
	xor a			;4cbf
	ld (0c813h),a		;4cc0   ; botones que se repiten

; ----------------------------------------------------------------------
; ===== EMPIEZA LA PARTIDA =====
; ----------------------------------------------------------------------
partida:		; Tres vidas, la primera fase y todo a su valor
	ld a,003h		;4cc3   ; tres vidas
	ld (0c833h),a		;4cc5   ; vidas
	ld hl,00000h		;4cc8
	ld (0c938h),hl		;4ccb   ; puntuacion, entre 100
	xor a			;4cce
	ld (0c943h),a		;4ccf   ; el fin de las cifras
	ld hl,0c8fbh		;4cd2   ; fase, 0 a 5
	ld (hl),a			;4cd5   ; a fase, 0 a 5
	inc hl			;4cd6
	ld (hl),a			;4cd7
	inc a			;4cd8
	ld hl,0c8fdh		;4cd9   ; vuelta
	ld (hl),a			;4cdc   ; a vuelta
	inc hl			;4cdd
	ld (hl),a			;4cde
	ld hl,0b505h		;4cdf   ; el guion de la primera fase
	ld (0c828h),hl		;4ce2   ; por donde va el guion (sin uso)
	ld (0c82ch),hl		;4ce5   ; copia del anterior (sin uso)
	ld hl,0c839h		;4ce8   ; el guion de la fase
	ld de,0b505h		;4ceb   ; la fase 1
	ld a,e			;4cee
	ld (hl),a			;4cef   ; a el guion de la fase
	inc hl			;4cf0
	ld a,d			;4cf1
	ld (hl),a			;4cf2
	ld hl,0de36h		;4cf3   ; la grabacion de los mandos, desde el principio
	ld (0c8f9h),hl		;4cf6   ; por donde va la grabacion
	xor a			;4cf9
	ld (0c88ch),a		;4cfa   ; 1: pantalla encendida
	call pantalla_segun		;4cfd   ; enciende o apaga la pantalla, segun 0xC88C
	call borra_nombres		;4d00   ; la tabla de nombres con el caracter vacio
	call sube_nave		;4d03   ; la nave
	call sube_comprimidos		;4d06   ; los dibujos comprimidos de los objetos y del suelo
	call sube_fondo		;4d09   ; las piezas comunes del fondo, el suelo y sus colores
	ld a,(0c8fbh)		;4d0c   ; la fase
	call pon_fase		;4d0f   ; los colores y el guion de la fase A
	call sube_marcador		;4d12   ; las piezas del marcador, con sus colores comprimidos, en cada tercio
	call variables_partida		;4d15   ; las variables que duran toda la partida
	call pinta_suelo		;4d18   ; el cielo y el horizonte del mapa en RAM, y la tabla de casillas del su
	call pinta_panel		;4d1b   ; el panel de la derecha, 10 columnas y 24 filas
	ld a,001h		;4d1e
	ld (0c88ch),a		;4d20   ; 1: pantalla encendida
	call pantalla_segun		;4d23   ; enciende o apaga la pantalla, segun 0xC88C
	ld a,(0c835h)		;4d26   ; 1: demostracion
	or a			;4d29   ; 1: demostracion: 0?
	call z,rotulo_fase		;4d2a   ; STAGE y ROUND con sus numeros, y a contar 255 vueltas
partida_vida:		; Con cada vida: la nave y sus variables
	call variables_vida		;4d2d   ; las que vuelven a su valor con cada vida
	call escudo_lleno		;4d30   ; la barra, entera
partida_sigue:
	call borra_avisos		;4d33   ; ALART, ITEM y el nombre, en blanco
	call pinta_suelo_46A4		;4d36
	call nave_al_centro		;4d39   ; la nave a 0x40 de altura y en el centro
	call calla		;4d3c   ; 0xFF
	ld a,0c0h		;4d3f   ; el disparo y la pausa, con repeticion
	ld (0c813h),a		;4d41   ; botones que se repiten
	ld a,(0c835h)		;4d44   ; 1: demostracion
	or a			;4d47   ; 1: demostracion: 0?
	jr z,$+17		;4d48
	call rotulo		;4d4a   ; en la fila 15, columna 23, color 50

; ----------------------------------------------------------------------
; DATOS pegado_4d4d: detras del call: "////PlDEMO /"
;   0x4d4d..0x4d59  (12 bytes)
DATA_pegado_4d4d:
	defb 001h,002h,00fh,017h,050h,06ch,044h,045h,04dh,04fh,020h,000h	; 4d4d  ....PlDEMO .

; ======================================================================
; CODIGO 0x4d59..0x4d5c  (3 bytes)
; ======================================================================


partida_sigue_4D59:
	call rotulo		;4d59   ; en la fila 1, columna 23, color 0E

; ----------------------------------------------------------------------
; DATOS pegado_4d5c: detras del call: "/////`HI SCORE/"
;   0x4d5c..0x4d6b  (15 bytes)
DATA_pegado_4d5c:
	defb 001h,001h,001h,017h,00eh,060h,048h,049h,020h,053h,043h,04fh,052h,045h,000h	; 4d5c  .....`HI SCORE.

; ======================================================================
; CODIGO 0x4d6b..0x4d71  (6 bytes)
; ======================================================================


	call pinta_record		;4d6b   ; la mas alta, con dos ceros detras
	call rotulo		;4d6e   ; en la fila 4, columna 23, color 0E

; ----------------------------------------------------------------------
; DATOS pegado_4d71: detras del call: "/////hSCORE/"
;   0x4d71..0x4d7d  (12 bytes)
DATA_pegado_4d71:
	defb 001h,001h,004h,017h,00eh,068h,053h,043h,04fh,052h,045h,000h	; 4d71  .....hSCORE.

; ======================================================================
; CODIGO 0x4d7d..0x4e06  (137 bytes)
; ======================================================================


	call pinta_puntos		;4d7d   ; la puntuacion, con dos ceros detras
	call musica_fase		;4d80   ; la 0x85, o la 0x86 si esta el jefe
	ld hl,0c828h		;4d83   ; por donde va el guion (sin uso)
	ld c,(hl)			;4d86
	inc hl			;4d87
	ld b,(hl)			;4d88
	inc hl			;4d89
	inc hl			;4d8a
	inc hl			;4d8b
	ld (hl),c			;4d8c
	inc hl			;4d8d
	ld (hl),b			;4d8e

; ----------------------------------------------------------------------
; ===== UNA VUELTA DEL JUEGO =====
; ----------------------------------------------------------------------
bucle:		; Lee los mandos, la pausa, la nave, los disparos, los enemigos y el suelo; cada vuelta cambia de tabla de sprites
	ld a,(0c835h)		;4d8f   ; 1: demostracion
	or a			;4d92   ; 1: demostracion: 0?
	jp nz,bucle_demo		;4d93   ; en la demostracion, los mandos salen de la grabacion
bucle_4D96:
	ld a,(0c818h)		;4d96   ; en pausa?
	or a			;4d99   ; en pausa: 0?
	jr nz,bucle_4DA0		;4d9a
	ld a,0c0h		;4d9c
	jr bucle_4DA2		;4d9e
bucle_4DA0:
	ld a,0ffh		;4da0
bucle_4DA2:
	ld (0c813h),a		;4da2   ; botones que se repiten
	call lee_mandos		;4da5   ; el teclado y el mando 1, juntos
	push af			;4da8
	ld (0c8f4h),a		;4da9   ; mandos de la ventana
	push af			;4dac
	ld a,(0c819h)		;4dad   ; hay que abrir la ventana porque hay arma nueva?
	dec a			;4db0   ; hay que abrir la ventana de las armas: 1?
	jr nz,bucle_4DBB		;4db1
	ld b,040h		;4db3   ; como si se pulsara ESC
	xor a			;4db5
	ld (0c819h),a		;4db6   ; hay que abrir la ventana de las armas
	jr bucle_4DBD		;4db9
bucle_4DBB:
	ld b,000h		;4dbb
bucle_4DBD:
	pop af			;4dbd
	or b			;4dbe
	bit 6,a		;4dbf   ; ESC?
	jr nz,bucle_4DDF		;4dc1
	ld a,(0c818h)		;4dc3   ; en pausa
	or a			;4dc6   ; en pausa: 0?
	jr z,bucle_4DDC		;4dc7
	call pausa_mando		;4dc9   ; izquierda y derecha cambian el arma
	ld a,(0c818h)		;4dcc   ; en pausa
	or a			;4dcf   ; en pausa: 0?
	jr nz,bucle_4DD9		;4dd0
	ld a,001h		;4dd2
	ld (0c818h),a		;4dd4   ; en pausa
	jr bucle_4DDF		;4dd7
bucle_4DD9:
	pop af			;4dd9
	jr bucle_4D96		;4dda
bucle_4DDC:
	jp bucle_graba		;4ddc   ; graba los mandos de esta vuelta para la demostracion
bucle_4DDF:
	ld hl,0c818h		;4ddf   ; la pausa, al reves
	ld a,001h		;4de2
	xor (hl)			;4de4
	ld (hl),a			;4de5   ; a en pausa
	or a			;4de6
	jr nz,bucle_4DF8		;4de7
	call pausa_cierra		;4de9   ; se cierra
	call armas_elegidas		;4dec   ; hasta donde alcanza cada arma
	call musica_fase		;4def   ; las armas elegidas
	call rotulo_fase		;4df2   ; STAGE y ROUND con sus numeros, y a contar 255 vueltas
	jp bucle_graba		;4df5   ; graba los mandos de esta vuelta para la demostracion
bucle_4DF8:
	ld a,083h		;4df8   ; suena
	call suena		;4dfa   ; pide el sonido A, salvo en la demostracion
	call pausa_abre		;4dfd   ; guarda lo que hay debajo de la ventana y los sprites, y pinta el marco
	call borra_avisos		;4e00   ; borra los avisos
	call situa		;4e03   ; fila 9, columna 3

; ----------------------------------------------------------------------
; DATOS pegado_4e06: detras del call: "//"
;   0x4e06..0x4e08  (2 bytes)
DATA_pegado_4e06:
	defb 009h,003h	; 4e06

; ======================================================================
; CODIGO 0x4e08..0x4e0b  (3 bytes)
; ======================================================================


	call texto		;4e08   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4e0b: detras del call: "_WEAPON  SELECT_/"
;   0x4e0b..0x4e1c  (17 bytes)
DATA_pegado_4e0b:
	defb 05fh,057h,045h,041h,050h,04fh,04eh,020h,020h,053h,045h,04ch,045h,043h,054h,05fh	; 4e0b  _WEAPON  SELECT_
	defb 000h	; 4e1b

; ======================================================================
; CODIGO 0x4e1c..0x4e1f  (3 bytes)
; ======================================================================


	call situa		;4e1c   ; fila 11, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_4e1f: detras del call: "//"
;   0x4e1f..0x4e21  (2 bytes)
DATA_pegado_4e1f:
	defb 00bh,005h	; 4e1f

; ======================================================================
; CODIGO 0x4e21..0x4e24  (3 bytes)
; ======================================================================


	call texto		;4e21   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4e24: detras del call: " LEVEL  /"
;   0x4e24..0x4e2d  (9 bytes)
DATA_pegado_4e24:
	defb 020h,04ch,045h,056h,045h,04ch,020h,020h,000h	; 4e24   LEVEL  .

; ======================================================================
; CODIGO 0x4e2d..0x4e30  (3 bytes)
; ======================================================================


	call situa		;4e2d   ; fila 12, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_4e30: detras del call: "//"
;   0x4e30..0x4e32  (2 bytes)
DATA_pegado_4e30:
	defb 00ch,005h	; 4e30

; ======================================================================
; CODIGO 0x4e32..0x4e35  (3 bytes)
; ======================================================================


	call texto		;4e32   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4e35: detras del call: " SPEED  /"
;   0x4e35..0x4e3e  (9 bytes)
DATA_pegado_4e35:
	defb 020h,053h,050h,045h,045h,044h,020h,020h,000h	; 4e35   SPEED  .

; ======================================================================
; CODIGO 0x4e3e..0x4e41  (3 bytes)
; ======================================================================


	call situa		;4e3e   ; fila 13, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_4e41: detras del call: "//"
;   0x4e41..0x4e43  (2 bytes)
DATA_pegado_4e41:
	defb 00dh,005h	; 4e41

; ======================================================================
; CODIGO 0x4e43..0x4e46  (3 bytes)
; ======================================================================


	call texto		;4e43   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4e46: detras del call: "  A  /"
;   0x4e46..0x4e4c  (6 bytes)
DATA_pegado_4e46:
	defb 020h,020h,041h,020h,020h,000h	; 4e46

; ======================================================================
; CODIGO 0x4e4c..0x4e4f  (3 bytes)
; ======================================================================


	call situa		;4e4c   ; fila 14, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_4e4f: detras del call: "//"
;   0x4e4f..0x4e51  (2 bytes)
DATA_pegado_4e4f:
	defb 00eh,005h	; 4e4f

; ======================================================================
; CODIGO 0x4e51..0x4e54  (3 bytes)
; ======================================================================


	call texto		;4e51   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4e54: detras del call: "  B  /"
;   0x4e54..0x4e5a  (6 bytes)
DATA_pegado_4e54:
	defb 020h,020h,042h,020h,020h,000h	; 4e54

; ======================================================================
; CODIGO 0x4e5a..0x4ef5  (155 bytes)
; ======================================================================


	call pausa_niveles		;4e5a   ; los niveles
	ld a,00eh		;4e5d   ; las bombas
	ld (0c8f3h),a		;4e5f   ; fila de la ventana de armas
	ld a,(0c8f8h)		;4e62   ; arma del boton B, desde el 10
	call pausa_bomba		;4e65   ; la del boton B
	ld a,00dh		;4e68   ; las armas
	ld (0c8f3h),a		;4e6a   ; fila de la ventana de armas
	ld a,(0c8f7h)		;4e6d   ; arma del boton A
	call pausa_arma		;4e70   ; el arma del boton A
	call pausa_flecha		;4e73   ; la flecha, en la fila A
	pop af			;4e76
	jp bucle_4D96		;4e77
pausa_mando:		; Izquierda y derecha cambian el arma; arriba y abajo, la fila; la bomba cierra
	ld a,(0c8f4h)		;4e7a   ; mandos de la ventana
	bit 0,a		;4e7d   ; izquierda?
	jr z,pausa_mando_4E9A		;4e7f
	ld a,(0c8f3h)		;4e81   ; fila de la ventana de armas
	cp 00dh		;4e84   ; fila de la ventana de armas: es 0x0D?
	jr nz,pausa_mando_4E8F		;4e86
	ld a,(0c8f7h)		;4e88   ; arma del boton A
	dec a			;4e8b
	jp pausa_arma		;4e8c   ; el arma del boton A
pausa_mando_4E8F:
	cp 00eh		;4e8f
	jr nz,pausa_mando_4E9A		;4e91
	ld a,(0c8f8h)		;4e93   ; arma del boton B, desde el 10
	dec a			;4e96
	jp pausa_bomba		;4e97   ; la del boton B
pausa_mando_4E9A:
	bit 2,a		;4e9a
	jr z,pausa_mando_4EB6		;4e9c
	ld a,(0c8f3h)		;4e9e   ; fila de la ventana de armas
	cp 00dh		;4ea1   ; fila de la ventana de armas: es 0x0D?
	jr nz,pausa_mando_4EAB		;4ea3
	ld a,(0c8f7h)		;4ea5   ; arma del boton A
	inc a			;4ea8
	jr $+112		;4ea9
pausa_mando_4EAB:
	cp 00eh		;4eab
	jr nz,pausa_mando_4EB6		;4ead
	ld a,(0c8f8h)		;4eaf   ; arma del boton B, desde el 10
	inc a			;4eb2
	jp pausa_bomba		;4eb3   ; la del boton B
pausa_mando_4EB6:
	bit 1,a		;4eb6
	jr z,pausa_mando_4EC1		;4eb8
	ld a,(0c8f3h)		;4eba   ; fila de la ventana de armas
	dec a			;4ebd
	jp pausa_flecha		;4ebe   ; la flecha, en la fila A
pausa_mando_4EC1:
	bit 3,a		;4ec1
	jr z,pausa_mando_4ECC		;4ec3
	ld a,(0c8f3h)		;4ec5   ; fila de la ventana de armas
	inc a			;4ec8
	jp pausa_flecha		;4ec9   ; la flecha, en la fila A
pausa_mando_4ECC:
	bit 4,a		;4ecc
	jr z,pausa_mando_4EE8		;4ece
	ld a,(0c8f3h)		;4ed0   ; fila de la ventana de armas
	cp 00dh		;4ed3   ; fila de la ventana de armas: es 0x0D?
	jr nz,pausa_mando_4EDD		;4ed5
	ld a,(0c8f7h)		;4ed7   ; arma del boton A
	inc a			;4eda
	jr $+62		;4edb
pausa_mando_4EDD:
	cp 00eh		;4edd
	jr nz,pausa_mando_4EE8		;4edf
	ld a,(0c8f8h)		;4ee1   ; arma del boton B, desde el 10
	inc a			;4ee4
	jp pausa_bomba		;4ee5   ; la del boton B
pausa_mando_4EE8:
	bit 5,a		;4ee8
	jr z,pausa_mando_4EF1		;4eea
	xor a			;4eec
	ld (0c818h),a		;4eed   ; en pausa
	ret			;4ef0
pausa_mando_4EF1:
	ret			;4ef1
pausa_niveles:		; El nivel de armas y la velocidad
	call situa		;4ef2   ; fila 11, columna 12

; ----------------------------------------------------------------------
; DATOS pegado_4ef5: detras del call: "//"
;   0x4ef5..0x4ef7  (2 bytes)
DATA_pegado_4ef5:
	defb 00bh,00ch	; 4ef5

; ======================================================================
; CODIGO 0x4ef7..0x4f08  (17 bytes)
; ======================================================================


	ld hl,0c838h		;4ef7   ; nivel de armas
	call a_dos_cifras		;4efa   ; el byte de
	ld hl,0c93eh		;4efd   ; cifras
	ld b,002h		;4f00
	call escribe_cifras		;4f02   ; B cifras de HL, con espacios en vez de los ceros de delante
	call situa		;4f05   ; fila 12, columna 12

; ----------------------------------------------------------------------
; DATOS pegado_4f08: detras del call: "//"
;   0x4f08..0x4f0a  (2 bytes)
DATA_pegado_4f08:
	defb 00ch,00ch	; 4f08

; ======================================================================
; CODIGO 0x4f0a..0x4f1d  (19 bytes)
; ======================================================================


	ld hl,0cc06h		;4f0a   ; velocidad de la nave
	call a_dos_cifras		;4f0d   ; el byte de
	ld hl,0c93eh		;4f10   ; cifras
	ld b,002h		;4f13
	call escribe_cifras		;4f15   ; B cifras de HL, con espacios en vez de los ceros de delante
	ret			;4f18
pausa_arma:		; El arma del boton A: NORMAL, BEAM, LASER, LASER2 o MEGA, hasta el nivel que se tenga
	push af			;4f19   ; se guarda
	call situa		;4f1a   ; fila 13, columna 11

; ----------------------------------------------------------------------
; DATOS pegado_4f1d: detras del call: "//"
;   0x4f1d..0x4f1f  (2 bytes)
DATA_pegado_4f1d:
	defb 00dh,00bh	; 4f1d

; ======================================================================
; CODIGO 0x4f1f..0x4f3a  (27 bytes)
; ======================================================================


	ld a,(0c838h)		;4f1f   ; nivel de armas
	dec a			;4f22
	ld b,a			;4f23
	pop af			;4f24
	cp 0ffh		;4f25
	jr nz,pausa_arma_4F2C		;4f27
	ld a,b			;4f29
	jr pausa_arma_4F31		;4f2a
pausa_arma_4F2C:
	inc b			;4f2c
	cp b			;4f2d
	jr c,pausa_arma_4F31		;4f2e
	xor a			;4f30
pausa_arma_4F31:
	ld (0c8f7h),a		;4f31   ; arma del boton A
	or a			;4f34
	jr nz,$+14		;4f35
	call texto		;4f37   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4f3a: detras del call: "NORMAL /"
;   0x4f3a..0x4f42  (8 bytes)
DATA_pegado_4f3a:
	defb 04eh,04fh,052h,04dh,041h,04ch,020h,000h	; 4f3a  NORMAL .

; ======================================================================
; CODIGO 0x4f42..0x4f4a  (8 bytes)
; ======================================================================


	ret			;4f42
pausa_arma_4F43:
	cp 001h		;4f43
	jr nz,$+14		;4f45
	call texto		;4f47   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4f4a: detras del call: "BEAM   /"
;   0x4f4a..0x4f52  (8 bytes)
DATA_pegado_4f4a:
	defb 042h,045h,041h,04dh,020h,020h,020h,000h	; 4f4a  BEAM   .

; ======================================================================
; CODIGO 0x4f52..0x4f5a  (8 bytes)
; ======================================================================


	ret			;4f52
pausa_arma_4F53:
	cp 002h		;4f53
	jr nz,$+14		;4f55
	call texto		;4f57   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4f5a: detras del call: "LASER  /"
;   0x4f5a..0x4f62  (8 bytes)
DATA_pegado_4f5a:
	defb 04ch,041h,053h,045h,052h,020h,020h,000h	; 4f5a  LASER  .

; ======================================================================
; CODIGO 0x4f62..0x4f6a  (8 bytes)
; ======================================================================


	ret			;4f62
pausa_arma_4F63:
	cp 003h		;4f63
	jr nz,$+14		;4f65
	call texto		;4f67   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4f6a: detras del call: "LASER2 /"
;   0x4f6a..0x4f72  (8 bytes)
DATA_pegado_4f6a:
	defb 04ch,041h,053h,045h,052h,032h,020h,000h	; 4f6a  LASER2 .

; ======================================================================
; CODIGO 0x4f72..0x4f7a  (8 bytes)
; ======================================================================


	ret			;4f72
pausa_arma_4F73:
	cp 004h		;4f73
	jr nz,$+14		;4f75
	call texto		;4f77   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4f7a: detras del call: "MEGA   /"
;   0x4f7a..0x4f82  (8 bytes)
DATA_pegado_4f7a:
	defb 04dh,045h,047h,041h,020h,020h,020h,000h	; 4f7a  MEGA   .

; ======================================================================
; CODIGO 0x4f82..0x4f88  (6 bytes)
; ======================================================================


	ret			;4f82
pausa_arma_4F83:
	ret			;4f83
pausa_bomba:		; La del boton B: BOMB, BOMB2, BOMBZ, BOMBES o BOMBER
	push af			;4f84   ; se guarda
	call situa		;4f85   ; fila 14, columna 11

; ----------------------------------------------------------------------
; DATOS pegado_4f88: detras del call: "//"
;   0x4f88..0x4f8a  (2 bytes)
DATA_pegado_4f88:
	defb 00eh,00bh	; 4f88

; ======================================================================
; CODIGO 0x4f8a..0x4fa8  (30 bytes)
; ======================================================================


	ld a,(0c838h)		;4f8a   ; nivel de armas
	add a,009h		;4f8d
	ld b,a			;4f8f
	pop af			;4f90
	cp 009h		;4f91
	jr nz,pausa_bomba_4F98		;4f93
	ld a,b			;4f95
	jr pausa_bomba_4F9E		;4f96
pausa_bomba_4F98:
	inc b			;4f98
	cp b			;4f99
	jr c,pausa_bomba_4F9E		;4f9a
	ld a,00ah		;4f9c
pausa_bomba_4F9E:
	ld (0c8f8h),a		;4f9e   ; arma del boton B, desde el 10
	cp 00ah		;4fa1
	jr nz,$+14		;4fa3
	call texto		;4fa5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4fa8: detras del call: "BOMB   /"
;   0x4fa8..0x4fb0  (8 bytes)
DATA_pegado_4fa8:
	defb 042h,04fh,04dh,042h,020h,020h,020h,000h	; 4fa8  BOMB   .

; ======================================================================
; CODIGO 0x4fb0..0x4fb8  (8 bytes)
; ======================================================================


	ret			;4fb0
pausa_bomba_4FB1:
	cp 00bh		;4fb1
	jr nz,$+14		;4fb3
	call texto		;4fb5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4fb8: detras del call: "BOMB2  /"
;   0x4fb8..0x4fc0  (8 bytes)
DATA_pegado_4fb8:
	defb 042h,04fh,04dh,042h,032h,020h,020h,000h	; 4fb8  BOMB2  .

; ======================================================================
; CODIGO 0x4fc0..0x4fc8  (8 bytes)
; ======================================================================


	ret			;4fc0
pausa_bomba_4FC1:
	cp 00ch		;4fc1
	jr nz,$+14		;4fc3
	call texto		;4fc5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4fc8: detras del call: "BOMBZ  /"
;   0x4fc8..0x4fd0  (8 bytes)
DATA_pegado_4fc8:
	defb 042h,04fh,04dh,042h,05ah,020h,020h,000h	; 4fc8  BOMBZ  .

; ======================================================================
; CODIGO 0x4fd0..0x4fd8  (8 bytes)
; ======================================================================


	ret			;4fd0
pausa_bomba_4FD1:
	cp 00dh		;4fd1
	jr nz,$+14		;4fd3
	call texto		;4fd5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4fd8: detras del call: "BOMBES /"
;   0x4fd8..0x4fe0  (8 bytes)
DATA_pegado_4fd8:
	defb 042h,04fh,04dh,042h,045h,053h,020h,000h	; 4fd8  BOMBES .

; ======================================================================
; CODIGO 0x4fe0..0x4fe8  (8 bytes)
; ======================================================================


	ret			;4fe0
pausa_bomba_4FE1:
	cp 00eh		;4fe1
	jr nz,$+14		;4fe3
	call texto		;4fe5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_4fe8: detras del call: "BOMBER /"
;   0x4fe8..0x4ff0  (8 bytes)
DATA_pegado_4fe8:
	defb 042h,04fh,04dh,042h,045h,052h,020h,000h	; 4fe8  BOMBER .

; ======================================================================
; CODIGO 0x4ff0..0x5008  (24 bytes)
; ======================================================================


	ret			;4ff0
pausa_bomba_4FF1:
	ret			;4ff1
pausa_flecha:		; La flecha, en la fila A
	cp 00dh		;4ff2
	jr nc,pausa_flecha_4FF8		;4ff4
	ld a,00dh		;4ff6
pausa_flecha_4FF8:
	cp 00fh		;4ff8
	jr c,pausa_flecha_4FFE		;4ffa
	ld a,00eh		;4ffc
pausa_flecha_4FFE:
	ld (0c8f3h),a		;4ffe   ; fila de la ventana de armas
	cp 00dh		;5001
	jr nz,$+23		;5003
	call situa		;5005   ; fila 14, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_5008: detras del call: "//"
;   0x5008..0x500a  (2 bytes)
DATA_pegado_5008:
	defb 00eh,005h	; 5008

; ======================================================================
; CODIGO 0x500a..0x500d  (3 bytes)
; ======================================================================


	call texto		;500a   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_500d: detras del call: " /"
;   0x500d..0x500f  (2 bytes)
DATA_pegado_500d:
	defb 020h,000h	; 500d

; ======================================================================
; CODIGO 0x500f..0x5012  (3 bytes)
; ======================================================================


	call situa		;500f   ; fila 13, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_5012: detras del call: "//"
;   0x5012..0x5014  (2 bytes)
DATA_pegado_5012:
	defb 00dh,005h	; 5012

; ======================================================================
; CODIGO 0x5014..0x5017  (3 bytes)
; ======================================================================


	call texto		;5014   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_5017: detras del call: "^/"
;   0x5017..0x5019  (2 bytes)
DATA_pegado_5017:
	defb 05eh,000h	; 5017

; ======================================================================
; CODIGO 0x5019..0x5021  (8 bytes)
; ======================================================================


	ret			;5019
pausa_flecha_501A:
	cp 00eh		;501a
	jr nz,$+23		;501c
	call situa		;501e   ; fila 13, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_5021: detras del call: "//"
;   0x5021..0x5023  (2 bytes)
DATA_pegado_5021:
	defb 00dh,005h	; 5021

; ======================================================================
; CODIGO 0x5023..0x5026  (3 bytes)
; ======================================================================


	call texto		;5023   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_5026: detras del call: " /"
;   0x5026..0x5028  (2 bytes)
DATA_pegado_5026:
	defb 020h,000h	; 5026

; ======================================================================
; CODIGO 0x5028..0x502b  (3 bytes)
; ======================================================================


	call situa		;5028   ; fila 14, columna 5

; ----------------------------------------------------------------------
; DATOS pegado_502b: detras del call: "//"
;   0x502b..0x502d  (2 bytes)
DATA_pegado_502b:
	defb 00eh,005h	; 502b

; ======================================================================
; CODIGO 0x502d..0x5030  (3 bytes)
; ======================================================================


	call texto		;502d   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_5030: detras del call: "^/"
;   0x5030..0x5032  (2 bytes)
DATA_pegado_5030:
	defb 05eh,000h	; 5030

; ======================================================================
; CODIGO 0x5032..0x511b  (233 bytes)
; ======================================================================


	ret			;5032
pausa_flecha_5033:
	ret			;5033
bucle_graba:		; Graba los mandos de esta vuelta para la demostracion
	pop af			;5034
	and 03fh		;5035
	ld (0c81ch),a		;5037   ; mandos de esta vuelta
	call graba_mandos		;503a   ; apunta los mandos de esta vuelta, si caben
	jr bucle_vuelta		;503d
bucle_demo:		; En la demostracion, los mandos salen de la grabacion
	call lee_mandos		;503f   ; el teclado y el mando 1, juntos
	or a			;5042   ; han tocado algo
	jp nz,titulo		;5043   ; el titulo, hasta que se pulse algo o pase el rato
	call lee_grabacion		;5046   ; A = los mandos de la vuelta siguiente
	jr nc,bucle_demo_5051		;5049
	call ensena_mejores		;504b   ; los cinco mejores
	jp titulo		;504e   ; el titulo, hasta que se pulse algo o pase el rato
bucle_demo_5051:
	ld (0c81ch),a		;5051   ; mandos de esta vuelta
bucle_vuelta:		; Todo lo que se mueve en una vuelta
	ld a,(0c800h)		;5054   ; vuelta, de 0 a 4: decide que objeto sale
	inc a			;5057   ; que objeto tocara: del 1 al 5
	cp 005h		;5058   ; vuelta, de 0 a 4: decide que objeto sale: llega a 0x05?
	jr c,bucle_vuelta_505D		;505a
	xor a			;505c
bucle_vuelta_505D:
	ld (0c800h),a		;505d   ; vuelta, de 0 a 4: decide que objeto sale
	call cuenta_rotulo		;5060   ; el rotulo de la fase
	call pinta_carga		;5063   ; la barra del jefe
	call pinta_escudo		;5066   ; la del escudo
	call nave		;5069   ; mueve la nave y su sombra, y las pinta en su tabla
	ld a,(0c884h)		;506c   ; escudo que falta por dar
	or a			;506f   ; escudo que falta por dar: 0?
	jr z,bucle_vuelta_5079		;5070
	dec a			;5072
	ld (0c884h),a		;5073   ; escudo que falta por dar
	call escudo_sube		;5076   ; un punto mas
bucle_vuelta_5079:
	call carga		;5079   ; delante del jefe, la barra sube un paso cada dos vueltas
	call nave		;507c   ; la nave
	call suelo		;507f   ; el suelo
	call guion		;5082   ; el guion
	call jefe_entra		;5085   ; entra el jefe
	call choca_jefe		;5088   ; los disparos contra el jefe
	call jefe_estalla		;508b   ; el jefe estalla
	call jefe_dispara		;508e   ; el jefe dispara
	call enemigos		;5091   ; los enemigos
	call pinta_objetos		;5094   ; los pinta
	call sale_objeto		;5097   ; sale un objeto?
	call objeto		;509a   ; el objeto
	call nave		;509d   ; mueve la nave y su sombra, y las pinta en su tabla
	ld a,(0c848h)		;50a0   ; lo que falta para disparar
	cp 001h		;50a3   ; lo que falta para disparar: llega a 0x01?
	jr c,bucle_vuelta_50AB		;50a5
	dec a			;50a7
	ld (0c848h),a		;50a8   ; lo que falta para disparar
bucle_vuelta_50AB:
	ld a,(0c849h)		;50ab   ; lo que falta para otra bomba
	cp 001h		;50ae   ; y para soltar una bomba
	jr c,bucle_vuelta_50B6		;50b0
	dec a			;50b2
	ld (0c849h),a		;50b3   ; lo que falta para otra bomba
bucle_vuelta_50B6:
	call nave		;50b6   ; mueve la nave y su sombra, y las pinta en su tabla
	call suelo		;50b9   ; las bandas del suelo
	call guion		;50bc   ; un paso del guion
	call bombas		;50bf   ; las bombas
	call disparos		;50c2   ; los disparos
	call pinta_objetos		;50c5   ; los sprites de los disparos o, si la nave estalla, los de los enemigos
	call nave		;50c8   ; mueve la nave y su sombra, y las pinta en su tabla
	ld a,(0c8ffh)		;50cb   ; la nave ha caido?
	or a			;50ce   ; la nave ha caido: 0?
	jr z,$+84		;50cf
	ld a,(0c901h)		;50d1   ; cuenta desde que cae
	inc a			;50d4
	ld (0c901h),a		;50d5   ; cuenta desde que cae
	cp 028h		;50d8   ; 40 vueltas
	jr nz,$+73		;50da
	xor a			;50dc
	ld (0c901h),a		;50dd   ; cuenta desde que cae
	ld a,(0c835h)		;50e0   ; en la demostracion se acaba
	or a			;50e3   ; 1: demostracion: 0?
	jr z,bucle_vuelta_50EC		;50e4
	call ensena_mejores		;50e6   ; los cinco mejores, al acabar la demostracion
	jp titulo		;50e9   ; el titulo, hasta que se pulse algo o pase el rato
bucle_vuelta_50EC:
	call vida_menos		;50ec   ; una vida menos
	xor a			;50ef
	ld (0c89ah),a		;50f0   ; enemigos que hay
	ld (0c846h),a		;50f3   ; hay algun enemigo
	ld (0cc0fh),a		;50f6   ; enemigos derribados para el objeto
	ld (0c8f5h),a		;50f9   ; 1: ALART
	ld a,0c8h		;50fc
	ld (0c847h),a		;50fe   ; la distancia del mas cercano
	call borra_objetos		;5101   ; las fichas de los enemigos, el objeto y los disparos, a cero
	call objetos_fuera		;5104   ; los sprites de los objetos y sus sombras, en las dos tablas
	ld hl,0c833h		;5107   ; las vidas
	dec (hl)			;510a   ; vidas: uno menos
	ld a,(hl)			;510b   ; vidas
	inc a			;510c
	dec a			;510d   ; vidas: 1?
	jr nz,$+18		;510e
	call game_over		;5110   ; se continua?
	ld a,(0c88ah)		;5113   ; 1: se continua
	dec a			;5116   ; 1: se continua: 1?
	jr nz,$+6		;5117
	jr $+21		;5119

; ----------------------------------------------------------------------
; DATOS resto_511b: Un `jr` al que no se llega
;   0x511b..0x511d  (2 bytes)
DATA_resto_511b:
	defb 018h,003h	; 511b

; ======================================================================
; CODIGO 0x511d..0x5198  (123 bytes)
; ======================================================================


bucle_vuelta_511D:
	jp titulo		;511d   ; el titulo, hasta que se pulse algo o pase el rato
bucle_vuelta_5120:
	jp partida_vida		;5120   ; con cada vida
bucle_tabla:		; Cambia de tabla de sprites: se escribe en una mientras se ve la otra
	ld a,(0d397h)		;5123   ; en que tabla de sprites se escribe
	xor 001h		;5126
	ld (0d397h),a		;5128   ; en que tabla de sprites se escribe
	jp bucle		;512b   ; lee los mandos, la pausa, la nave, los disparos, los enemigos y el sue
continua:		; Sigue en la misma fase, con tres vidas y las armas del principio
	xor a			;512e
	ld (0c88ch),a		;512f   ; 1: pantalla encendida
	call pantalla_segun		;5132   ; enciende o apaga la pantalla, segun 0xC88C
	call sube_letras		;5135   ; las 48 letras en los tres tercios, en blanco, y las piezas del marcado
	call borra_nombres		;5138   ; la tabla de nombres con el caracter vacio
	call borra_objetos		;513b   ; las fichas de los enemigos, el objeto y los disparos, a cero
	call sprites_fuera		;513e   ; los 32 sprites de las dos tablas
	call sube_nave		;5141   ; los sprites de la nave en sus cinco posturas, y su sombra
	call sube_fondo		;5144   ; las piezas comunes del fondo, el suelo y sus colores
	call variables_partida		;5147   ; las variables que duran toda la partida
	call fase_siguiente		;514a   ; de la 0 a la 5, y otra vez la 0 con una vuelta mas
	call pinta_suelo		;514d   ; el cielo y el horizonte del mapa en RAM, y la tabla de casillas del su
	call pinta_panel		;5150   ; el panel de la derecha, 10 columnas y 24 filas
	call rotulo_fase		;5153   ; STAGE y ROUND con sus numeros, y a contar 255 vueltas
	xor a			;5156
	ld (0c88ah),a		;5157   ; 1: se continua
	ld (0c882h),a		;515a   ; escudo: lo pintado
	ld a,003h		;515d
	ld (0c833h),a		;515f   ; vidas
	ld (0c881h),a		;5162   ; escudo: paso
	ld a,004h		;5165
	ld (0c883h),a		;5167   ; escudo: casilla
	call escudo_lleno		;516a   ; la barra, entera
	ld a,001h		;516d
	ld (0c88ch),a		;516f   ; 1: pantalla encendida
	call pantalla_segun		;5172   ; enciende o apaga la pantalla, segun 0xC88C
	jp partida_sigue		;5175

; ----------------------------------------------------------------------
; ===== GAME OVER =====
; ----------------------------------------------------------------------
game_over:		; GAME OVER, los mejores y elegir entre CONTINUE y END; pasado un rato, END
	ld a,(0c835h)		;5178   ; 1: demostracion
	or a			;517b   ; 1: demostracion: 0?
	jp nz,game_over_523C		;517c
	ld a,082h		;517f   ; sonido 0x82
	call suena		;5181   ; musica 0x82
	call borra_nombres		;5184   ; la tabla de nombres con el caracter vacio
	call entra_en_mejores		;5187   ; entra en los mejores?
	ld hl,01800h		;518a   ; nombres: fila 0, columna 0
	ld a,02bh		;518d
	ld bc,00400h		;518f
	call 00056h		;5192   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	call situa		;5195   ; fila 13, columna 11

; ----------------------------------------------------------------------
; DATOS pegado_5198: detras del call: "//"
;   0x5198..0x519a  (2 bytes)
DATA_pegado_5198:
	defb 00dh,00bh	; 5198

; ======================================================================
; CODIGO 0x519a..0x519d  (3 bytes)
; ======================================================================


	call texto		;519a   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_519d: detras del call: "GAME OVER/"
;   0x519d..0x51a7  (10 bytes)
DATA_pegado_519d:
	defb 047h,041h,04dh,045h,020h,04fh,056h,045h,052h,000h	; 519d  GAME OVER.

; ======================================================================
; CODIGO 0x51a7..0x51aa  (3 bytes)
; ======================================================================


	call situa		;51a7   ; fila 17, columna 12

; ----------------------------------------------------------------------
; DATOS pegado_51aa: detras del call: "//"
;   0x51aa..0x51ac  (2 bytes)
DATA_pegado_51aa:
	defb 011h,00ch	; 51aa

; ======================================================================
; CODIGO 0x51ac..0x51af  (3 bytes)
; ======================================================================


	call texto		;51ac   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_51af: detras del call: "CONTINUE/"
;   0x51af..0x51b8  (9 bytes)
DATA_pegado_51af:
	defb 043h,04fh,04eh,054h,049h,04eh,055h,045h,000h	; 51af  CONTINUE.

; ======================================================================
; CODIGO 0x51b8..0x51bb  (3 bytes)
; ======================================================================


	call situa		;51b8   ; fila 18, columna 12

; ----------------------------------------------------------------------
; DATOS pegado_51bb: detras del call: "//"
;   0x51bb..0x51bd  (2 bytes)
DATA_pegado_51bb:
	defb 012h,00ch	; 51bb

; ======================================================================
; CODIGO 0x51bd..0x51c0  (3 bytes)
; ======================================================================


	call texto		;51bd   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_51c0: detras del call: "END/"
;   0x51c0..0x51c4  (4 bytes)
DATA_pegado_51c0:
	defb 045h,04eh,044h,000h	; 51c0

; ======================================================================
; CODIGO 0x51c4..0x51d5  (17 bytes)
; ======================================================================


	xor a			;51c4
	ld (0c889h),a		;51c5   ; CONTINUE o END
	ld bc,02000h		;51c8   ; 0x2000 vueltas
game_over_51CB:
	push bc			;51cb   ; se guarda
	ld a,(0c889h)		;51cc   ; CONTINUE o END
	or a			;51cf   ; CONTINUE o END: 0?
	jr nz,$+9		;51d0
	call situa		;51d2   ; fila 17, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_51d5: detras del call: "//"
;   0x51d5..0x51d7  (2 bytes)
DATA_pegado_51d5:
	defb 011h,00ah	; 51d5

; ======================================================================
; CODIGO 0x51d7..0x51dc  (5 bytes)
; ======================================================================


	jr $+7		;51d7
game_over_51D9:
	call situa		;51d9   ; fila 18, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_51dc: detras del call: "//"
;   0x51dc..0x51de  (2 bytes)
DATA_pegado_51dc:
	defb 012h,00ah	; 51dc

; ======================================================================
; CODIGO 0x51de..0x51e1  (3 bytes)
; ======================================================================


game_over_51DE:
	call texto		;51de   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_51e1: detras del call: "^/"
;   0x51e1..0x51e3  (2 bytes)
DATA_pegado_51e1:
	defb 05eh,000h	; 51e1

; ======================================================================
; CODIGO 0x51e3..0x51f1  (14 bytes)
; ======================================================================


	call lee_mandos		;51e3   ; el teclado y el mando 1, juntos
	bit 1,a		;51e6   ; arriba?
	jr z,$+13		;51e8
	xor a			;51ea
	ld (0c889h),a		;51eb   ; CONTINUE o END
	call situa		;51ee   ; fila 18, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_51f1: detras del call: "//"
;   0x51f1..0x51f3  (2 bytes)
DATA_pegado_51f1:
	defb 012h,00ah	; 51f1

; ======================================================================
; CODIGO 0x51f3..0x5201  (14 bytes)
; ======================================================================


	jr $+47		;51f3
game_over_51F5:
	bit 3,a		;51f5
	jr z,$+14		;51f7
	ld a,001h		;51f9
	ld (0c889h),a		;51fb   ; CONTINUE o END
	call situa		;51fe   ; fila 17, columna 10

; ----------------------------------------------------------------------
; DATOS pegado_5201: detras del call: "//"
;   0x5201..0x5203  (2 bytes)
DATA_pegado_5201:
	defb 011h,00ah	; 5201

; ======================================================================
; CODIGO 0x5203..0x5226  (35 bytes)
; ======================================================================


	jr game_over_5222		;5203
game_over_5205:
	bit 4,a		;5205
	jr z,game_over_520C		;5207
	pop bc			;5209
	jr $+32		;520a
game_over_520C:
	bit 5,a		;520c
	jr z,game_over_5213		;520e
	pop bc			;5210
	jr $+25		;5211
game_over_5213:
	pop bc			;5213
	dec bc			;5214
	ld a,b			;5215   ; quedan?
	or c			;5216
	jr nz,game_over_5220		;5217
	ld a,001h		;5219
	ld (0c889h),a		;521b   ; CONTINUE o END
	jr $+12		;521e
game_over_5220:
	jr $-85		;5220
game_over_5222:
	pop bc			;5222
	call texto		;5223   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_5226: detras del call: " /"
;   0x5226..0x5228  (2 bytes)
DATA_pegado_5226:
	defb 020h,000h	; 5226

; ======================================================================
; CODIGO 0x5228..0x56cc  (1188 bytes)
; ======================================================================


	jr $-93		;5228
game_over_522A:
	ld a,(0c889h)		;522a   ; CONTINUE o END
	dec a			;522d   ; CONTINUE o END: 1?
	jr nz,game_over_5233		;522e
	xor a			;5230
	jr game_over_5239		;5231
game_over_5233:
	ld a,001h		;5233
	ld hl,0c8fdh		;5235   ; vuelta
	ld (hl),a			;5238   ; a vuelta
game_over_5239:
	ld (0c88ah),a		;5239   ; 1: se continua
game_over_523C:
	ret			;523c
variables_partida:		; Las variables que duran toda la partida
	ld hl,0c93ch		;523d   ; otra vida a los 200 puntos
	ld de,000c8h		;5240
	ld (hl),e			;5243
	inc hl			;5244
	xor a			;5245
	ld (hl),d			;5246
	ld hl,0c890h		;5247   ; por donde va el guion
	ld (hl),a			;524a   ; a por donde va el guion
	inc hl			;524b
	ld (hl),a			;524c
	ld (0c88eh),a		;524d   ; que figura del horizonte
	ld hl,0c938h		;5250   ; puntuacion, entre 100
	ld (hl),a			;5253   ; a puntuacion, entre 100
	inc hl			;5254
	ld (hl),a			;5255
	inc hl			;5256
	ld (hl),a			;5257   ; a puntuacion, mitad alta
	inc hl			;5258
	ld (hl),a			;5259
	ld (0c89dh),a		;525a   ; entra el jefe
	ld (0c89eh),a		;525d   ; el jefe esta
	ld (0c89fh),a		;5260   ; fila del jefe, o cuenta
	ld (0c800h),a		;5263   ; vuelta, de 0 a 4: decide que objeto sale
	ld (0c8d0h),a		;5266   ; el jefe ha caido: vuelve el cielo
	ld a,06eh		;5269
	ld (0c897h),a		;526b   ; colores del suelo
	ld a,0e6h		;526e
	ld (0c898h),a		;5270   ; colores del suelo, al reves
	ld a,001h		;5273
	ld (0c8a0h),a		;5275   ; lo que falta para otra fila
	ld (0c8d4h),a		;5278   ; lo que falta para que dispare
	ld (0c838h),a		;527b   ; nivel de armas
	ld a,003h		;527e
	ld (0c836h),a		;5280   ; alto de la letra grande
variables_vida:		; Las que vuelven a su valor con cada vida
	ld a,00ah		;5283
	ld (0c899h),a		;5285   ; cuadros por paso del guion
	ld (0c8f8h),a		;5288   ; arma del boton B, desde el 10
	ld a,001h		;528b
	ld (0cc06h),a		;528d   ; velocidad de la nave
	ld a,00eh		;5290
	ld (0c840h),a		;5292   ; alcance del arma que se dispara
	ld (0c841h),a		;5295   ; alcance del arma A
	ld (0c842h),a		;5298   ; alcance del arma B
	ld a,003h		;529b
	ld (0cc0ah),a		;529d
	ld a,002h		;52a0
	ld (0cc08h),a		;52a2
	ld a,001h		;52a5
	ld (0cc09h),a		;52a7
	ld (0c87ch),a		;52aa
	ld (0c877h),a		;52ad
	ld (0c879h),a		;52b0
	ld (0c848h),a		;52b3   ; lo que falta para disparar
	ld (0c849h),a		;52b6   ; lo que falta para otra bomba
	ld (0c8ebh),a		;52b9
	ld (0c895h),a		;52bc   ; reloj del guion
	ld a,004h		;52bf   ; cuatro vueltas por paso de la nave
	ld (0c949h),a		;52c1   ; lo que falta para mover la nave
	xor a			;52c4
	ld (0c83dh),a		;52c5   ; el sprite por el que se empieza
	ld (0c831h),a		;52c8   ; acaba de empezar otra vuelta
	ld (0c8ddh),a		;52cb   ; en rafaga
	ld (0c8dah),a		;52ce   ; el jefe se deshace
	ld (0c896h),a		;52d1   ; 1: toca un paso del guion
	ld (0c818h),a		;52d4   ; en pausa
	ld (0c819h),a		;52d7   ; hay que abrir la ventana de las armas
	ld (0c876h),a		;52da   ; paso de las bandas del suelo
	ld (0c8f6h),a		;52dd   ; arma que se dispara
	ld (0c8f7h),a		;52e0   ; arma del boton A
	ld (0c88fh),a		;52e3   ; paso de la figura
	ld (0c948h),a		;52e6
	ld hl,0c87ah		;52e9
	ld (hl),a			;52ec
	inc hl			;52ed
	ld (hl),a			;52ee
	ld (0c846h),a		;52ef   ; hay algun enemigo
	ld (0c8f5h),a		;52f2   ; 1: ALART
	ld (0c89ah),a		;52f5   ; enemigos que hay
	ld (0cc0fh),a		;52f8   ; enemigos derribados para el objeto
	ld (0c8f1h),a		;52fb   ; la nave ha cogido algo
	ld (0c8f2h),a		;52fe   ; vueltas con otro color
	ld (0c87dh),a		;5301   ; es un disparo de la nave
	ld (0c87eh),a		;5304   ; barra de la rafaga: paso
	ld (0c87fh),a		;5307   ; barra de la rafaga: lo pintado
	ld (0c880h),a		;530a   ; barra de la rafaga: casilla
	ld (0c882h),a		;530d   ; escudo: lo pintado
	ld (0c884h),a		;5310   ; escudo que falta por dar
	ld (0c8d5h),a		;5313   ; desde donde dispara, 0 a 3
	ld (0c8e0h),a		;5316   ; la boca se mueve
	ld (0c887h),a		;5319   ; la nave ha recibido un golpe
	ld a,003h		;531c   ; el escudo, lleno
	ld (0c881h),a		;531e   ; escudo: paso
	ld a,004h		;5321
	ld (0c883h),a		;5323   ; escudo: casilla
nave_al_centro:		; La nave a 0x40 de altura y en el centro
	ld a,040h		;5326
	ld (0cc02h),a		;5328   ; nave: altura
	xor a			;532b
	ld (0cc03h),a		;532c   ; nave: lado
	ld (0cc04h),a		;532f   ; nave: distancia, siempre 0
	ld hl,0c8ffh		;5332   ; la nave ha caido
	ld (hl),a			;5335   ; a la nave ha caido
	inc hl			;5336
	ld (hl),a			;5337   ; a la nave estalla
	inc hl			;5338
	ld (hl),a			;5339   ; a cuenta desde que cae
	inc hl			;533a
	ld (hl),a			;533b   ; a dibujo de la explosion de la nave
	ret			;533c
sube_comprimidos:		; Los objetos que caen y el suelo, descomprimidos en la RAM
	ld hl,09cb2h		;533d   ; el objeto que cae, en cuatro tamanos, comprimido
	ld de,0cd97h		;5340   ; los objetos descomprimidos
	call descomprime		;5343   ; de HL a DE
	ld hl,0a016h		;5346   ; el suelo, 176 casillas, comprimido
	ld de,0ce17h		;5349   ; el suelo descomprimido
	call descomprime		;534c   ; de HL a DE
	ret			;534f

; ----------------------------------------------------------------------
; ===== LA NAVE =====
; ----------------------------------------------------------------------
nave:		; Mueve la nave y su sombra, y las pinta en su tabla
	ld a,(0c900h)		;5350   ; esta estallando?
	or a			;5353   ; la nave estalla: 0?
	jp nz,nave_estalla		;5354   ; la explosion de la nave, en cuatro dibujos de 32x32, y al final la nav
	ld hl,0cc06h		;5357   ; la velocidad
	ld a,(0c949h)		;535a   ; cada cuantas vueltas se mueve
	sub (hl)			;535d
	ld (0c949h),a		;535e   ; lo que falta para mover la nave
	ret nc			;5361
	ld a,004h		;5362
	ld (0c949h),a		;5364   ; lo que falta para mover la nave
	ld a,(0c81ch)		;5367   ; los mandos
	push af			;536a
	bit 1,a		;536b   ; arriba
	call nz,nave_arriba		;536d   ; el mando arriba
	bit 3,a		;5370   ; abajo
	call nz,nave_abajo		;5372   ; el mando abajo
	bit 0,a		;5375   ; izquierda
	call nz,nave_izquierda		;5377   ; dos puntos a la izquierda, hasta 0xB0
	bit 2,a		;537a   ; derecha
	call nz,nave_derecha		;537c   ; dos a la derecha, hasta 0x50
	and 00fh		;537f
	or a			;5381
	jr nz,nave_5392		;5382
	ld a,(0cc05h)		;5384   ; nave: postura
	inc a			;5387
	dec a			;5388   ; nave: postura: 1?
	jr z,nave_5392		;5389
	xor a			;538b
	ld (0cc05h),a		;538c   ; nave: postura
	call nave_recta		;538f   ; la postura de frente
nave_5392:
	pop af			;5392
	ld hl,01c00h		;5393   ; sprites, tabla 0
	call a_tabla_oculta		;5396   ; prepara la VRAM en HL, en la tabla que no se ve
	di			;5399   ; sin que la interrupcion toque el VDP
	call nave_en_pantalla		;539a   ; donde se ve
	sub 010h		;539d
	call a_vram		;539f   ; A por el puerto de datos del VDP
	ld a,d			;53a2
	sub 008h		;53a3
	call a_vram		;53a5   ; A por el puerto de datos del VDP
	ld a,(0cc05h)		;53a8   ; nave: postura
	call a_vram		;53ab   ; A por el puerto de datos del VDP
	ei			;53ae
	ld a,(0c887h)		;53af   ; un golpe en el escudo: parpadea
	dec a			;53b2   ; la nave ha recibido un golpe: 1?
	jr nz,nave_53CB		;53b3
	ld (0c887h),a		;53b5   ; la nave ha recibido un golpe
	ld a,(0c888h)		;53b8   ; parpadeo del golpe
	xor 001h		;53bb
	ld (0c888h),a		;53bd   ; parpadeo del golpe
	or a			;53c0   ; parpadeo del golpe: 0?
	jr nz,nave_53C7		;53c1
	ld a,00fh		;53c3
	jr nave_53C9		;53c5
nave_53C7:
	ld a,008h		;53c7
nave_53C9:
	jr nave_53D7		;53c9
nave_53CB:
	ld a,(0c8f1h)		;53cb   ; acaba de coger algo: cambia de color
	dec a			;53ce   ; la nave ha cogido algo: 1?
	jr nz,nave_53D5		;53cf
	ld a,009h		;53d1
	jr nave_53D7		;53d3
nave_53D5:
	ld a,00fh		;53d5
nave_53D7:
	di			;53d7   ; sin que la interrupcion toque el VDP
	call a_vram		;53d8   ; A por el puerto de datos del VDP
	call nave_en_pantalla		;53db   ; A = la linea y D = la columna de la nave
	sub 010h		;53de
	call a_vram		;53e0   ; A por el puerto de datos del VDP
	ld a,d			;53e3
	sub 008h		;53e4
	call a_vram		;53e6   ; A por el puerto de datos del VDP
	ld a,(0cc05h)		;53e9   ; nave: postura
	add a,004h		;53ec
	call a_vram		;53ee   ; A por el puerto de datos del VDP
	ld a,(0c8f1h)		;53f1   ; la nave ha cogido algo
	dec a			;53f4   ; la nave ha cogido algo: 1?
	jr nz,nave_53FB		;53f5
	ld a,004h		;53f7
	jr nave_53FD		;53f9
nave_53FB:
	ld a,00eh		;53fb
nave_53FD:
	call a_vram		;53fd   ; A por el puerto de datos del VDP
	ei			;5400
	ld a,(0c8f2h)		;5401   ; vueltas con otro color
	or a			;5404   ; vueltas con otro color: 0?
	jr z,nave_5410		;5405
	dec a			;5407
	ld (0c8f2h),a		;5408   ; vueltas con otro color
	jr nz,nave_5410		;540b
	ld (0c8f1h),a		;540d   ; la nave ha cogido algo
nave_5410:
	ei			;5410
	ret			;5411
nave_izquierda:		; Dos puntos a la izquierda, hasta 0xB0
	push af			;5412   ; se guarda
	ld a,008h		;5413
	ld (0cc05h),a		;5415   ; nave: postura
	ld de,0cc03h		;5418   ; nave: lado
	ld a,(de)			;541b
	cp 0b1h		;541c
	jr c,nave_izquierda_5422		;541e
	dec a			;5420
	dec a			;5421
nave_izquierda_5422:
	cp 051h		;5422
	jr nc,nave_izquierda_5428		;5424
	dec a			;5426
	dec a			;5427
nave_izquierda_5428:
	ld (de),a			;5428
	pop af			;5429
	ret			;542a
nave_derecha:		; Dos a la derecha, hasta 0x50
	push af			;542b   ; se guarda
	ld a,010h		;542c
	ld (0cc05h),a		;542e   ; nave: postura
	ld de,0cc03h		;5431   ; nave: lado
	ld a,(de)			;5434
	cp 050h		;5435
	jr nc,nave_derecha_543B		;5437
	inc a			;5439
	inc a			;543a
nave_derecha_543B:
	cp 0b0h		;543b
	jr c,nave_derecha_5441		;543d
	inc a			;543f
	inc a			;5440
nave_derecha_5441:
	ld (de),a			;5441
	pop af			;5442
	ret			;5443
nave_recta:		; La postura de frente
	xor a			;5444
	ld (0cc05h),a		;5445   ; nave: postura
	ld de,0cc02h		;5448   ; nave: altura
	ret			;544b
nave_abajo:		; El mando abajo: en MODE 1 baja
	push af			;544c   ; se guarda
	ld a,(0c832h)		;544d   ; MODE: 0 normal, 1 al reves
	or a			;5450   ; MODE: 0 normal, 1 al reves: 0?
	jr z,nave_baja		;5451
nave_sube:		; Dos puntos arriba, hasta 0x96
	ld de,0cc02h		;5453   ; nave: altura
	ld a,(de)			;5456
	cp 096h		;5457
	jr nc,nave_sube_5463		;5459
	inc a			;545b
	inc a			;545c
	ld (de),a			;545d
	ld a,020h		;545e
	ld (0cc05h),a		;5460   ; nave: postura
nave_sube_5463:
	pop af			;5463
	ret			;5464
nave_arriba:		; El mando arriba: en MODE 1 sube
	push af			;5465   ; se guarda
	ld a,(0c832h)		;5466   ; MODE: 0 normal, 1 al reves
	or a			;5469   ; MODE: 0 normal, 1 al reves: 0?
	jr z,nave_sube		;546a
nave_baja:		; Dos puntos abajo, hasta 0x11
	ld de,0cc02h		;546c   ; nave: altura
	ld a,(de)			;546f
	cp 011h		;5470
	jr c,nave_baja_547C		;5472
	dec a			;5474
	dec a			;5475
	ld (de),a			;5476
	ld a,018h		;5477
	ld (0cc05h),a		;5479   ; nave: postura
nave_baja_547C:
	pop af			;547c
	ret			;547d
nave_estalla:		; La explosion de la nave, en cuatro dibujos de 32x32, y al final la nave fuera
	ld hl,0c949h		;547e   ; lo que falta para mover la nave
	ld a,(hl)			;5481   ; lo que falta para mover la nave
	cp 001h		;5482   ; lo que falta para mover la nave: llega a 0x01?
	jr c,nave_estalla_5488		;5484
	dec a			;5486
	ld (hl),a			;5487   ; a lo que falta para mover la nave
nave_estalla_5488:
	or a			;5488
	jr nz,nave_estalla_54AC		;5489
	ld (hl),027h		;548b
	ld a,(0c902h)		;548d   ; dibujo de la explosion de la nave
	inc a			;5490
	cp 004h		;5491   ; cuatro dibujos
	jr nz,nave_estalla_549D		;5493
	call explosion_fuera		;5495   ; los sprites de la explosion de la nave
	ld a,001h		;5498
	ld (0c8ffh),a		;549a   ; la vida se acaba
nave_estalla_549D:
	ld (0c902h),a		;549d   ; dibujo de la explosion de la nave
	or a			;54a0
	jr nz,nave_estalla_54AC		;54a1
	call borra_disparos		;54a3   ; las cinco fichas de los disparos, a cero
	call nave_fuera		;54a6   ; los dos sprites de la nave y los de su sombra
	call explosion_fuera		;54a9   ; los sprites de la explosion de la nave
nave_estalla_54AC:
	ld a,(0c902h)		;54ac   ; dibujo de la explosion de la nave
	or a			;54af   ; dibujo de la explosion de la nave: 0?
	jr nz,nave_estalla_54B5		;54b0
	ld hl,0d778h		;54b2   ; la explosion de la nave, descomprimida
nave_estalla_54B5:
	cp 001h		;54b5
	jr nz,nave_estalla_54BC		;54b7
	ld hl,09ab2h		;54b9   ; los otros dos de la explosion de la nave
nave_estalla_54BC:
	cp 002h		;54bc
	jr nz,nave_estalla_54C3		;54be
	ld hl,09bb2h		;54c0   ; los otros dos de la explosion de la nave, +0x100
nave_estalla_54C3:
	cp 003h		;54c3
	jr nz,nave_estalla_54CF		;54c5
	ld a,0dch		;54c7
	ld (0cc02h),a		;54c9   ; nave: altura
	ld hl,09bb2h		;54cc   ; los otros dos de la explosion de la nave, +0x100
nave_estalla_54CF:
	call nave_en_pantalla		;54cf   ; A = la linea y D = la columna de la nave
	sub 010h		;54d2
	ld (0cc0bh),a		;54d4   ; explosion: linea
	ld a,d			;54d7
	sub 010h		;54d8
	jr nc,nave_estalla_54DD		;54da
	xor a			;54dc
nave_estalla_54DD:
	ld (0cc0ch),a		;54dd   ; explosion: columna
	ld de,01c00h		;54e0   ; sprites, tabla 0
	ld b,004h		;54e3   ; cuatro trozos
nave_estalla_54E5:
	push bc			;54e5   ; se guarda
	push hl			;54e6
	ld a,004h		;54e7
	sub b			;54e9
	sla a		;54ea   ; x2
	sla a		;54ec   ; x4
	ld (0cc0eh),a		;54ee   ; explosion: trozo
	add a,070h		;54f1
	ld c,a			;54f3
	ld (0cc0dh),a		;54f4   ; explosion: forma
	ld a,004h		;54f7
	sub b			;54f9
	push bc			;54fa
	push de			;54fb
	push hl			;54fc
	call sube_figura		;54fd   ; el trozo
	pop hl			;5500
	pop de			;5501
	pop bc			;5502
	push de			;5503
	ld de,00080h		;5504
	add hl,de			;5507
	pop de			;5508
	ld a,(0cc0eh)		;5509   ; explosion: trozo
	add a,080h		;550c
	ld c,a			;550e
	ld a,004h		;550f
	sub b			;5511
	push bc			;5512
	push de			;5513
	push hl			;5514
	call sube_figura		;5515   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
	pop hl			;5518
	pop de			;5519
	pop bc			;551a
	di			;551b   ; sin que la interrupcion toque el VDP
	push bc			;551c
	ld h,d			;551d
	ld l,e			;551e
	push de			;551f
	ld de,0000ch		;5520
	add hl,de			;5523
	pop de			;5524
	ld b,000h		;5525
	ld a,(0cc0eh)		;5527   ; explosion: trozo
	ld c,a			;552a
	add hl,bc			;552b
	call a_tabla_oculta		;552c   ; en la tabla que toca
	pop bc			;552f
	push bc			;5530
	call estalla_sitio		;5531   ; donde va cada uno de los cuatro trozos
	ld a,(0cc0bh)		;5534   ; explosion: linea
	add a,b			;5537
	call a_vram		;5538   ; A por el puerto de datos del VDP
	ld a,(0cc0ch)		;553b   ; explosion: columna
	add a,c			;553e
	call a_vram		;553f   ; A por el puerto de datos del VDP
	ld a,(0cc0dh)		;5542   ; explosion: forma
	call a_vram		;5545   ; A por el puerto de datos del VDP
	ld a,00fh		;5548
	call a_vram		;554a   ; A por el puerto de datos del VDP
	ei			;554d
	di			;554e   ; sin que la interrupcion toque el VDP
	ld h,d			;554f
	ld l,e			;5550
	push de			;5551
	ld de,0004ch		;5552
	add hl,de			;5555
	pop de			;5556
	ld b,000h		;5557
	ld a,(0cc0eh)		;5559   ; explosion: trozo
	ld c,a			;555c
	add hl,bc			;555d
	call a_tabla_oculta		;555e   ; prepara la VRAM en HL, en la tabla que no se ve
	pop bc			;5561
	call estalla_sitio		;5562   ; donde va cada uno de los cuatro trozos
	ld a,(0cc0bh)		;5565   ; explosion: linea
	add a,b			;5568
	call a_vram		;5569   ; A por el puerto de datos del VDP
	ld a,(0cc0ch)		;556c   ; explosion: columna
	add a,c			;556f
	call a_vram		;5570   ; A por el puerto de datos del VDP
	ld a,(0cc0dh)		;5573   ; explosion: forma
	add a,010h		;5576
	call a_vram		;5578   ; A por el puerto de datos del VDP
	ld a,003h		;557b
	call a_vram		;557d   ; A por el puerto de datos del VDP
	ei			;5580
	pop hl			;5581
	pop bc			;5582
	dec b			;5583
	jp nz,nave_estalla_54E5		;5584
	ret			;5587
estalla_sitio:		; Donde va cada uno de los cuatro trozos
	ld a,b			;5588
	cp 004h		;5589
	jr nz,estalla_sitio_5591		;558b
	ld b,000h		;558d
	ld c,000h		;558f
estalla_sitio_5591:
	cp 003h		;5591
	jr nz,estalla_sitio_5599		;5593
	ld b,010h		;5595
	ld c,000h		;5597
estalla_sitio_5599:
	cp 002h		;5599
	jr nz,estalla_sitio_55A1		;559b
	ld b,000h		;559d
	ld c,010h		;559f
estalla_sitio_55A1:
	cp 001h		;55a1
	jr nz,estalla_sitio_55A9		;55a3
	ld b,010h		;55a5
	ld c,010h		;55a7
estalla_sitio_55A9:
	ret			;55a9
nave_en_pantalla:		; A = la linea y D = la columna de la nave
	ld a,(0cc03h)		;55aa   ; nave: lado
	add a,058h		;55ad
	ld d,a			;55af
	ld a,(0cc02h)		;55b0   ; nave: altura
	neg		;55b3
	add a,0bfh		;55b5
	ret			;55b7

; ----------------------------------------------------------------------
; ===== SALEN LOS ENEMIGOS =====
; ----------------------------------------------------------------------
enemigo_del_guion:		; Un enemigo del guion: tipo, altura y lado; si la orden es la 1, los dos se cuentan desde la nave
	ld a,(0c900h)		;55b8   ; la nave estalla
	or a			;55bb   ; la nave estalla: 0?
	jr nz,enemigo_del_guion_55F4		;55bc
	ld (0cd11h),a		;55be   ; ficha: alcance
	inc hl			;55c1
	ld a,(hl)			;55c2
	inc hl			;55c3
	ld c,a			;55c4
	ld (0c844h),a		;55c5   ; tipo del enemigo que sale
	ld a,(hl)			;55c8
	inc hl			;55c9
	ld e,a			;55ca
	ld a,(hl)			;55cb
	inc hl			;55cc
	ld d,a			;55cd
	ld a,(0c903h)		;55ce   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	push af			;55d1
	or a			;55d2   ; de donde sale el enemigo: la orden menos 1; 4, del jefe: 0?
	jr nz,enemigo_del_guion_55DF		;55d3
	ld a,(0cc02h)		;55d5   ; nave: altura
	add a,e			;55d8
	ld e,a			;55d9
	ld a,(0cc03h)		;55da   ; nave: lado
	add a,d			;55dd
	ld d,a			;55de
enemigo_del_guion_55DF:
	pop af			;55df
	dec a			;55e0
	jr nz,enemigo_del_guion_55EC		;55e1
	ld e,000h		;55e3
	ld a,0ffh		;55e5
	ld (0c878h),a		;55e7   ; distancia a la que sale
	jr enemigo_del_guion_55F1		;55ea
enemigo_del_guion_55EC:
	ld a,0ffh		;55ec
	ld (0c878h),a		;55ee   ; distancia a la que sale
enemigo_del_guion_55F1:
	call crea_enemigo		;55f1   ; una ficha nueva
enemigo_del_guion_55F4:
	ret			;55f4
enemigo_del_jefe:		; El tipo C, de color B, desde el jefe y en uno de sus cuatro sitios
	ld a,(0c900h)		;55f5   ; la nave estalla
	or a			;55f8   ; la nave estalla: 0?
	jr nz,enemigo_del_jefe_5659		;55f9
	ld (0cd11h),a		;55fb   ; ficha: alcance
	ld a,c			;55fe
	ld (0c844h),a		;55ff   ; tipo del enemigo que sale
	ld a,b			;5602
	ld (0cd0bh),a		;5603   ; ficha: color
	ld a,0ffh		;5606
	ld (0c878h),a		;5608   ; distancia a la que sale
	ld e,000h		;560b
	ld d,000h		;560d
	ld a,(0c8d5h)		;560f   ; desde donde dispara, 0 a 3
	or a			;5612   ; desde donde dispara, 0 a 3: 0?
	jr nz,enemigo_del_jefe_562B		;5613
	push af			;5615
	ld a,(0cc02h)		;5616   ; nave: altura
	ld e,a			;5619
	ld a,(0cc03h)		;561a   ; nave: lado
	ld d,a			;561d
	ld a,01dh		;561e
	ld c,a			;5620
	ld (0c844h),a		;5621   ; tipo del enemigo que sale
	ld a,008h		;5624
	ld b,a			;5626
	ld (0cd0bh),a		;5627   ; ficha: color
	pop af			;562a
enemigo_del_jefe_562B:
	cp 001h		;562b
	jr nz,enemigo_del_jefe_5635		;562d   ; desde el primer sitio: 0x5A de altura
	push af			;562f
	ld a,e			;5630
	add a,05ah		;5631
	ld e,a			;5633
	pop af			;5634
enemigo_del_jefe_5635:
	cp 002h		;5635
	jr nz,enemigo_del_jefe_5643		;5637   ; desde el segundo: 30 a la derecha y 0x78 de altura
	push af			;5639
	ld a,d			;563a
	add a,01eh		;563b
	ld d,a			;563d
	ld a,e			;563e
	add a,078h		;563f
	ld e,a			;5641
	pop af			;5642
enemigo_del_jefe_5643:
	cp 003h		;5643
	jr nz,enemigo_del_jefe_5651		;5645   ; desde el tercero: 30 a la izquierda y 0x32 de altura
	push af			;5647
	ld a,d			;5648
	sub 01eh		;5649
	ld d,a			;564b
	ld a,e			;564c
	add a,032h		;564d
	ld e,a			;564f
	pop af			;5650
enemigo_del_jefe_5651:
	ld a,004h		;5651
	ld (0c903h),a		;5653   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	call crea_enemigo		;5656   ; una ficha nueva
enemigo_del_jefe_5659:
	ret			;5659
armas_elegidas:		; Hasta donde alcanza cada arma: 0x10, 0x11, 0x13, 0x15 o 0x17
	push af			;565a   ; se guarda
	ld a,(0c900h)		;565b   ; la nave estalla
	or a			;565e   ; la nave estalla: 0?
	jr nz,armas_elegidas_56C0		;565f
	ld a,(0c8f7h)		;5661   ; arma del boton A
	or a			;5664   ; arma del boton A: 0?
	jr nz,armas_elegidas_566C		;5665
	ld a,010h		;5667
	ld (0c841h),a		;5669   ; alcance del arma A
armas_elegidas_566C:
	cp 001h		;566c
	jr nz,armas_elegidas_5675		;566e
	ld a,011h		;5670
	ld (0c841h),a		;5672   ; alcance del arma A
armas_elegidas_5675:
	cp 002h		;5675
	jr nz,armas_elegidas_567E		;5677
	ld a,013h		;5679
	ld (0c841h),a		;567b   ; alcance del arma A
armas_elegidas_567E:
	cp 003h		;567e
	jr nz,armas_elegidas_5687		;5680
	ld a,015h		;5682
	ld (0c841h),a		;5684   ; alcance del arma A
armas_elegidas_5687:
	cp 004h		;5687
	jr nz,armas_elegidas_5690		;5689
	ld a,017h		;568b
	ld (0c841h),a		;568d   ; alcance del arma A
armas_elegidas_5690:
	ld a,(0c8f8h)		;5690   ; arma del boton B, desde el 10
	cp 00ah		;5693   ; arma del boton B, desde el 10: es 0x0A?
	jr nz,armas_elegidas_569C		;5695
	ld a,010h		;5697
	ld (0c842h),a		;5699   ; alcance del arma B
armas_elegidas_569C:
	cp 00bh		;569c
	jr nz,armas_elegidas_56A5		;569e
	ld a,011h		;56a0
	ld (0c842h),a		;56a2   ; alcance del arma B
armas_elegidas_56A5:
	cp 00ch		;56a5
	jr nz,armas_elegidas_56AE		;56a7
	ld a,013h		;56a9
	ld (0c842h),a		;56ab   ; alcance del arma B
armas_elegidas_56AE:
	cp 00dh		;56ae
	jr nz,armas_elegidas_56B7		;56b0
	ld a,015h		;56b2
	ld (0c842h),a		;56b4   ; alcance del arma B
armas_elegidas_56B7:
	cp 00eh		;56b7
	jr nz,armas_elegidas_56C0		;56b9
	ld a,017h		;56bb
	ld (0c842h),a		;56bd   ; alcance del arma B
armas_elegidas_56C0:
	pop af			;56c0
	ret			;56c1
aviso_alerta:		; "ALART" si hay un enemigo encima, o se borra
	ld a,(0c8f5h)		;56c2   ; 1: ALART
	inc a			;56c5
	dec a			;56c6   ; 1: ALART: 1?
	jr nz,$+15		;56c7
	call caracteres_en		;56c9   ; en la fila 18, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_56cc: detras del call: "//:;;;;</"
;   0x56cc..0x56d5  (9 bytes)
DATA_pegado_56cc:
	defb 012h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 56cc  ..:;;;;<.

; ======================================================================
; CODIGO 0x56d5..0x56d9  (4 bytes)
; ======================================================================


	ret			;56d5
aviso_alerta_56D6:
	call rotulo		;56d6   ; en la fila 18, columna 24, color 80

; ----------------------------------------------------------------------
; DATOS pegado_56d9: detras del call: "/////>ALART /"
;   0x56d9..0x56e6  (13 bytes)
DATA_pegado_56d9:
	defb 001h,003h,012h,018h,080h,03eh,041h,04ch,041h,052h,054h,020h,000h	; 56d9  .....>ALART .

; ======================================================================
; CODIGO 0x56e6..0x571f  (57 bytes)
; ======================================================================


	ret			;56e6
aviso_objeto:		; "ITEM" y su nombre si el objeto pasa cerca, o se borran
	ld hl,0cc03h		;56e7   ; nave: lado
	ld a,(0cd07h)		;56ea   ; ficha: lado
	sub (hl)			;56ed
	jr nc,aviso_objeto_56F2		;56ee
	neg		;56f0   ; sin signo
aviso_objeto_56F2:
	cp 050h		;56f2
	jr nc,aviso_objeto_571C		;56f4
	ld hl,0cc02h		;56f6   ; nave: altura
	ld a,(0cd04h)		;56f9   ; ficha: altura
	sub (hl)			;56fc
	jr nc,aviso_objeto_5701		;56fd
	neg		;56ff   ; sin signo
aviso_objeto_5701:
	cp 023h		;5701
	jr nc,aviso_objeto_571C		;5703
	ld hl,0cc04h		;5705   ; nave: distancia, siempre 0
	ld a,(0cd09h)		;5708   ; ficha: distancia
	sub (hl)			;570b
	cp 050h		;570c
	jr nc,aviso_objeto_571C		;570e
	cp 010h		;5710
	jr c,aviso_objeto_571C		;5712
	ld a,(0cd02h)		;5714   ; ficha: tipo; 0xFF, estalla
	inc a			;5717
	jr z,aviso_objeto_571C		;5718
	jr $+27		;571a
aviso_objeto_571C:
	call caracteres_en		;571c   ; en la fila 20, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_571f: detras del call: "//:;;;;</"
;   0x571f..0x5728  (9 bytes)
DATA_pegado_571f:
	defb 014h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 571f  ..:;;;;<.

; ======================================================================
; CODIGO 0x5728..0x572b  (3 bytes)
; ======================================================================


	call caracteres_en		;5728   ; en la fila 22, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_572b: detras del call: "//:;;;;</"
;   0x572b..0x5734  (9 bytes)
DATA_pegado_572b:
	defb 016h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 572b  ..:;;;;<.

; ======================================================================
; CODIGO 0x5734..0x5738  (4 bytes)
; ======================================================================


	ret			;5734
aviso_objeto_5735:
	call rotulo		;5735   ; en la fila 20, columna 24, color 70

; ----------------------------------------------------------------------
; DATOS pegado_5738: detras del call: "////pD ITEM /"
;   0x5738..0x5745  (13 bytes)
DATA_pegado_5738:
	defb 001h,003h,014h,018h,070h,044h,020h,049h,054h,045h,04dh,020h,000h	; 5738  ....pD ITEM .

; ======================================================================
; CODIGO 0x5745..0x5755  (16 bytes)
; ======================================================================


	call nombre_objeto		;5745   ; DEAD, SPEED, WEAPON, SHILED o 1 UP
	ret			;5748
nombre_objeto:		; DEAD, SPEED, WEAPON, SHILED o 1 UP
	ld a,(0cd02h)		;5749   ; ficha: tipo; 0xFF, estalla
	or a			;574c   ; ficha: tipo; 0xFF, estalla: 0?
	ret z			;574d
	cp 001h		;574e   ; ficha: tipo; 0xFF, estalla: es 0x01?
	jr nz,$+19		;5750
	call rotulo		;5752   ; en la fila 22, columna 24, color A0

; ----------------------------------------------------------------------
; DATOS pegado_5755: detras del call: "/////J DEAD /"
;   0x5755..0x5762  (13 bytes)
DATA_pegado_5755:
	defb 001h,003h,016h,018h,0a0h,04ah,020h,044h,045h,041h,044h,020h,000h	; 5755  .....J DEAD .

; ======================================================================
; CODIGO 0x5762..0x576a  (8 bytes)
; ======================================================================


	ret			;5762
nombre_objeto_5763:
	cp 002h		;5763
	jr nz,$+19		;5765
	call rotulo		;5767   ; en la fila 22, columna 24, color A0

; ----------------------------------------------------------------------
; DATOS pegado_576a: detras del call: "/////JSPEED /"
;   0x576a..0x5777  (13 bytes)
DATA_pegado_576a:
	defb 001h,003h,016h,018h,0a0h,04ah,053h,050h,045h,045h,044h,020h,000h	; 576a  .....JSPEED .

; ======================================================================
; CODIGO 0x5777..0x577f  (8 bytes)
; ======================================================================


	ret			;5777
nombre_objeto_5778:
	cp 003h		;5778
	jr nz,$+19		;577a
	call rotulo		;577c   ; en la fila 22, columna 24, color A0

; ----------------------------------------------------------------------
; DATOS pegado_577f: detras del call: "/////JWEAPON/"
;   0x577f..0x578c  (13 bytes)
DATA_pegado_577f:
	defb 001h,003h,016h,018h,0a0h,04ah,057h,045h,041h,050h,04fh,04eh,000h	; 577f  .....JWEAPON.

; ======================================================================
; CODIGO 0x578c..0x5794  (8 bytes)
; ======================================================================


	ret			;578c
nombre_objeto_578D:
	cp 004h		;578d
	jr nz,$+19		;578f
	call rotulo		;5791   ; en la fila 22, columna 24, color A0

; ----------------------------------------------------------------------
; DATOS pegado_5794: detras del call: "/////JSHILED/"
;   0x5794..0x57a1  (13 bytes)
DATA_pegado_5794:
	defb 001h,003h,016h,018h,0a0h,04ah,053h,048h,049h,04ch,045h,044h,000h	; 5794  .....JSHILED.

; ======================================================================
; CODIGO 0x57a1..0x57a9  (8 bytes)
; ======================================================================


	ret			;57a1
nombre_objeto_57A2:
	cp 005h		;57a2
	jr nz,$+19		;57a4
	call rotulo		;57a6   ; en la fila 22, columna 24, color A0

; ----------------------------------------------------------------------
; DATOS pegado_57a9: detras del call: "/////J 1 UP /"
;   0x57a9..0x57b6  (13 bytes)
DATA_pegado_57a9:
	defb 001h,003h,016h,018h,0a0h,04ah,020h,031h,020h,055h,050h,020h,000h	; 57a9  .....J 1 UP .

; ======================================================================
; CODIGO 0x57b6..0x6287  (2769 bytes)
; ======================================================================


	ret			;57b6
nombre_objeto_57B7:
	ret			;57b7

; ----------------------------------------------------------------------
; ===== PINTAR LOS OBJETOS =====
; ----------------------------------------------------------------------
pinta_objetos:		; Los sprites de los disparos o, si la nave estalla, los de los enemigos, y sus sombras, en la tabla que toca
	ld a,(0c83dh)		;57b8   ; el sprite por el que se empieza
	ld b,011h		;57bb   ; 17 bytes por ficha
	call multiplica		;57bd   ; HL = A x B
	ld de,0cc25h		;57c0   ; las cinco fichas de los disparos
	add hl,de			;57c3
	ld d,h			;57c4
	ld e,l			;57c5
	ld hl,01c0ch		;57c6   ; sprites, tabla 0
	ld b,00dh		;57c9   ; 13 sprites, desde el que toca: asi parpadean y no desaparecen
	ld a,(0c900h)		;57cb   ; la nave estalla
	dec a			;57ce   ; la nave estalla: 1?
	jr nz,pinta_objetos_57D9		;57cf
	ld de,0cc7ah		;57d1   ; las ocho fichas de los enemigos
	ld hl,01c20h		;57d4   ; sprites, tabla 0
	ld b,008h		;57d7
pinta_objetos_57D9:
	push bc			;57d9   ; se guarda
	push hl			;57da
	ld b,002h		;57db
pinta_objetos_57DD:
	push bc			;57dd   ; se guarda
	call a_tabla_oculta		;57de   ; prepara la VRAM en HL, en la tabla que no se ve
	push de			;57e1
	ld a,(de)			;57e2
	inc de			;57e3
	inc de			;57e4
	inc de			;57e5
	cp 0ffh		;57e6
	jr nz,pinta_objetos_57F5		;57e8
	dec b			;57ea
	jr nz,pinta_objetos_57F1		;57eb
	ld a,0feh		;57ed
	jr pinta_objetos_57F3		;57ef
pinta_objetos_57F1:
	ld a,0ffh		;57f1
pinta_objetos_57F3:
	jr pinta_objetos_57F9		;57f3
pinta_objetos_57F5:
	dec b			;57f5
	jr nz,pinta_objetos_57F9		;57f6
	inc de			;57f8
pinta_objetos_57F9:
	call a_tabla_sprites		;57f9   ; los cuatro bytes, a la tabla
	pop de			;57fc
	push de			;57fd
	ld de,00040h		;57fe   ; la sombra, 16 sprites mas alla
	add hl,de			;5801
	pop de			;5802
	pop bc			;5803
	ld a,(de)			;5804
	cp 0ffh		;5805
	jr nz,pinta_objetos_5812		;5807
	ld a,b			;5809   ; la ficha estalla: sin sombra
	cp 002h		;580a
	jr nz,pinta_objetos_5812		;580c
	ld b,001h		;580e
	jr pinta_objetos_57DD		;5810
pinta_objetos_5812:
	ld a,(de)			;5812
	or a			;5813
	jr nz,pinta_objetos_581F		;5814
	ld a,b			;5816
	cp 002h		;5817   ; la ficha esta libre: otra vez, fuera
	jr nz,pinta_objetos_581F		;5819
	ld b,001h		;581b   ; 1 veces
	jr pinta_objetos_57DD		;581d
pinta_objetos_581F:
	ld bc,00011h		;581f   ; 17 bytes por ficha
	ex de,hl			;5822
	add hl,bc			;5823
	ex de,hl			;5824
	ld a,(0c900h)		;5825   ; la nave estalla
	dec a			;5828   ; la nave estalla: 1?
	jr nz,pinta_objetos_5838		;5829
	ld hl,0cd02h		;582b   ; ficha: tipo; 0xFF, estalla
	or a			;582e
	sbc hl,de		;582f
	jr nz,pinta_objetos_5836		;5831
	ld de,0cc7ah		;5833   ; las ocho fichas de los enemigos
pinta_objetos_5836:
	jr pinta_objetos_5843		;5836
pinta_objetos_5838:
	ld hl,0cd02h		;5838   ; ficha: tipo; 0xFF, estalla
	or a			;583b
	sbc hl,de		;583c
	jr nz,pinta_objetos_5843		;583e
	ld de,0cc25h		;5840   ; las cinco fichas de los disparos
pinta_objetos_5843:
	pop hl			;5843
	push de			;5844
	ld de,00004h		;5845
	add hl,de			;5848
	pop de			;5849
	pop bc			;584a
	djnz pinta_objetos_57D9		;584b   ; las 1
	ld a,(0c83dh)		;584d   ; el sprite por el que se empieza
	inc a			;5850
	cp 00dh		;5851   ; el sprite por el que se empieza: es 0x0D?
	jr nz,pinta_objetos_5856		;5853
	xor a			;5855
pinta_objetos_5856:
	ld (0c83dh),a		;5856   ; el sprite por el que se empieza
	ret			;5859
pinta_objeto_caido:		; El objeto que cae y su sombra
	ld de,0cc14h		;585a   ; la ficha del objeto
	ld hl,01c08h		;585d   ; sprites, tabla 0
	push bc			;5860
	call a_tabla_oculta		;5861   ; prepara la VRAM en HL, en la tabla que no se ve
	push de			;5864
	ld a,(de)			;5865
	inc de			;5866
	inc de			;5867
	inc de			;5868
	dec b			;5869
	jr nz,pinta_objeto_caido_586D		;586a
	inc de			;586c
pinta_objeto_caido_586D:
	call a_tabla_sprites		;586d   ; los cuatro bytes de un sprite, desde la ficha DE
	pop de			;5870
	push de			;5871
	ld de,00040h		;5872
	add hl,de			;5875
	pop de			;5876
	pop bc			;5877
	ret			;5878
disparos:		; El boton A: un disparo, si toca, y mueve los cinco
	ld a,(0c8ddh)		;5879   ; en rafaga
	dec a			;587c   ; en rafaga: 1?
	jr nz,disparos_58A2		;587d
	xor a			;587f   ; los que quedan de la rafaga
	ld (0c843h),a		;5880   ; 1: es una bomba
	ld a,(0c8f6h)		;5883   ; arma que se dispara
	push af			;5886
	ld a,006h		;5887
	ld (0c8f6h),a		;5889   ; arma que se dispara
	call crea_disparo		;588c   ; un disparo donde esta la nave, si hay hueco entre los cinco
	pop af			;588f
	ld (0c8f6h),a		;5890   ; arma que se dispara
	ld a,(0c8dch)		;5893   ; disparos de la rafaga
	dec a			;5896
	ld (0c8dch),a		;5897   ; disparos de la rafaga
	jr nz,disparos_58A0		;589a
	xor a			;589c
	ld (0c8ddh),a		;589d   ; en rafaga
disparos_58A0:
	jr mueve_disparos		;58a0
disparos_58A2:
	ld a,(0c81ch)		;58a2   ; mandos de esta vuelta
	push af			;58a5
	bit 4,a		;58a6   ; el disparo?
	jr nz,disparos_58AF		;58a8
	ld a,001h		;58aa
	ld (0c848h),a		;58ac   ; lo que falta para disparar
disparos_58AF:
	pop af			;58af
	bit 4,a		;58b0
	jr z,mueve_disparos		;58b2
	ld a,(0c8f7h)		;58b4   ; el arma
	ld (0c8f6h),a		;58b7   ; arma que se dispara
	ld b,a			;58ba
	ld a,(0c841h)		;58bb   ; alcance del arma A
	ld (0c840h),a		;58be   ; alcance del arma que se dispara
	ld a,(0c848h)		;58c1   ; lo que falta para disparar
	or a			;58c4   ; lo que falta para disparar: 0?
	jr nz,mueve_disparos		;58c5
	ld a,040h		;58c7   ; uno cada 0x40 vueltas si se mantiene
	ld (0c848h),a		;58c9   ; lo que falta para disparar
	xor a			;58cc
	ld (0c843h),a		;58cd   ; 1: es una bomba
	ld a,(0c89eh)		;58d0   ; delante del jefe...
	dec a			;58d3   ; el jefe esta: 1?
	jr nz,disparos_58E9		;58d4
	ld a,(0c880h)		;58d6   ; ...con la barra llena
	cp 003h		;58d9   ; barra de la rafaga: casilla: llega a 0x03?
	jr c,disparos_58E9		;58db
	ld a,001h		;58dd
	ld (0c8ddh),a		;58df   ; en rafaga
	ld a,005h		;58e2   ; rafaga de cinco
	ld (0c8dch),a		;58e4   ; disparos de la rafaga
	jr mueve_disparos		;58e7
disparos_58E9:
	call crea_disparo		;58e9   ; un disparo donde esta la nave, si hay hueco entre los cinco
mueve_disparos:		; Los cinco disparos y bombas
	ld hl,0cc25h		;58ec   ; las cinco fichas de los disparos
	ld b,005h		;58ef   ; cinco fichas
mueve_disparos_58F1:
	push bc			;58f1   ; se guarda
	push hl			;58f2
	push hl			;58f3
	ld a,005h		;58f4
	sub b			;58f6
	push af			;58f7
	ld de,0cd02h		;58f8   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;58fb   ; 17 bytes por ficha
	ldir		;58fe   ; copiado
	pop af			;5900
	ld c,a			;5901
	call mueve_disparo		;5902   ; un disparo
	call proyecta		;5905   ; de altura, lado y distancia a la pantalla
	pop de			;5908
	ld hl,0cd02h		;5909   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;590c   ; 17 bytes por ficha
	ldir		;590f   ; copiado
	pop hl			;5911
	ld bc,00011h		;5912   ; 17 bytes por ficha
	add hl,bc			;5915   ; la ficha siguiente
	pop bc			;5916
	djnz mueve_disparos_58F1		;5917
	ret			;5919
bombas:		; El boton B: una bomba, si toca, y mueve los cinco
	ld a,(0c81ch)		;591a   ; mandos de esta vuelta
	push af			;591d
	bit 5,a		;591e   ; la bomba?
	jr nz,bombas_5927		;5920
	ld a,001h		;5922
	ld (0c849h),a		;5924   ; lo que falta para otra bomba
bombas_5927:
	pop af			;5927
	bit 5,a		;5928
	jr z,bombas_594C		;592a
	ld a,(0c8f8h)		;592c   ; arma del boton B, desde el 10
	ld (0c8f6h),a		;592f   ; arma que se dispara
	ld b,a			;5932
	ld a,(0c842h)		;5933   ; alcance del arma B
	ld (0c840h),a		;5936   ; alcance del arma que se dispara
	ld a,(0c849h)		;5939   ; lo que falta para otra bomba
	or a			;593c   ; lo que falta para otra bomba: 0?
	jr nz,bombas_594C		;593d
	ld a,040h		;593f
	ld (0c849h),a		;5941   ; lo que falta para otra bomba
	ld a,001h		;5944
	ld (0c843h),a		;5946   ; 1: es una bomba
	call crea_disparo		;5949   ; un disparo donde esta la nave, si hay hueco entre los cinco
bombas_594C:
	jr mueve_disparos		;594c
mueve_disparo:		; Un disparo: cinco pasos mas lejos (las bombas, cuatro), con su tamano y hasta perderse
	ld a,(0cd02h)		;594e   ; ficha: tipo; 0xFF, estalla
	or a			;5951   ; ficha: tipo; 0xFF, estalla: 0?
	ret z			;5952
	ld a,(0cd10h)		;5953   ; ficha: arma, o de donde salio
	cp 00ah		;5956   ; los disparos
	jr c,mueve_disparo_596C		;5958
	call cae_bomba		;595a   ; las bombas caen
	ld a,(0cd09h)		;595d   ; ficha: distancia
	inc a			;5960
	jr z,mueve_disparo_5964		;5961
	inc a			;5963
mueve_disparo_5964:
	jr z,mueve_disparo_5967		;5964
	inc a			;5966
mueve_disparo_5967:
	jr z,mueve_disparo_596A		;5967
	inc a			;5969
mueve_disparo_596A:
	jr mueve_disparo_5985		;596a
mueve_disparo_596C:
	ld a,(0cd09h)		;596c   ; ficha: distancia
	inc a			;596f
	jr z,mueve_disparo_5973		;5970
	inc a			;5972
mueve_disparo_5973:
	jr z,mueve_disparo_5976		;5973
	inc a			;5975
mueve_disparo_5976:
	jr z,mueve_disparo_5979		;5976
	inc a			;5978
mueve_disparo_5979:
	jr z,mueve_disparo_597C		;5979
	inc a			;597b
mueve_disparo_597C:
	jr z,mueve_disparo_597F		;597c
	inc a			;597e
mueve_disparo_597F:
	jr z,mueve_disparo_5982		;597f
	inc a			;5981
mueve_disparo_5982:
	jr z,mueve_disparo_5985		;5982
	inc a			;5984
mueve_disparo_5985:
	or a			;5985
	jr nz,mueve_disparo_598A		;5986
	ld a,0ffh		;5988
mueve_disparo_598A:
	ld (0cd09h),a		;598a   ; ficha: distancia
	push af			;598d
	call tamano		;598e   ; A = que tamano de dibujo toca, por la distancia
	ld b,a			;5991
	ld a,(0cd0fh)		;5992   ; ficha: tamano
	sub b			;5995
	jr z,mueve_disparo_59B0		;5996
	ld a,c			;5998
	sla a		;5999   ; x2
	sla a		;599b   ; x4
	add a,028h		;599d
	ld (0cd0ah),a		;599f   ; ficha: forma del sprite
	ld c,a			;59a2
	ld a,(0cd10h)		;59a3   ; ficha: arma, o de donde salio
	call dibujo_arma		;59a6   ; HL = el dibujo del arma A
	ld a,b			;59a9
	ld (0cd0fh),a		;59aa   ; ficha: tamano
	call sube_figura		;59ad   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
mueve_disparo_59B0:
	pop af			;59b0
	cp 0ffh		;59b1
	jr nz,mueve_disparo_59C2		;59b3
	ld a,(0c89eh)		;59b5   ; contra el jefe: ha llegado al fondo
	cp 001h		;59b8   ; el jefe esta: es 0x01?
	jr nz,mueve_disparo_59BF		;59ba
	ld (0cd12h),a		;59bc   ; ficha: dibujo de antes
mueve_disparo_59BF:
	jp quita_enemigo_5DB6		;59bf
mueve_disparo_59C2:
	ld a,(0cd10h)		;59c2   ; ficha: arma, o de donde salio
	cp 00ah		;59c5   ; ficha: arma, o de donde salio: llega a 0x0A?
	jr c,mueve_disparo_59D1		;59c7
	ld a,(0cd09h)		;59c9   ; ficha: distancia
	cp 0e0h		;59cc   ; ficha: distancia: llega a 0xE0?
	jp nc,quita_enemigo_5DB6		;59ce
mueve_disparo_59D1:
	ret			;59d1
cae_bomba:		; Hasta seis puntos mas abajo, sin pasar del suelo
	push af			;59d2   ; se guarda
	ld hl,0cd04h		;59d3   ; ficha: altura
	ld a,(hl)			;59d6   ; ficha: altura
	dec a			;59d7   ; ficha: altura: 1?
	jr z,cae_bomba_59DB		;59d8
	dec a			;59da   ; ficha: altura: 1?
cae_bomba_59DB:
	jr z,cae_bomba_59DE		;59db
	dec a			;59dd
cae_bomba_59DE:
	jr z,cae_bomba_59E1		;59de
	dec a			;59e0
cae_bomba_59E1:
	jr z,cae_bomba_59E4		;59e1
	dec a			;59e3
cae_bomba_59E4:
	jr z,cae_bomba_59E7		;59e4
	dec a			;59e6
cae_bomba_59E7:
	jr nz,cae_bomba_59EB		;59e7
	ld a,001h		;59e9
cae_bomba_59EB:
	ld (hl),a			;59eb   ; a ficha: altura
	pop af			;59ec
	ret			;59ed
crea_disparo:		; Un disparo donde esta la nave, si hay hueco entre los cinco
	ld a,(0c900h)		;59ee   ; la nave estalla
	or a			;59f1   ; la nave estalla: 0?
	jp nz,crea_disparo_5A8B		;59f2
	xor a			;59f5
	ld (0c880h),a		;59f6   ; la barra del jefe, a cero
	ld (0c87fh),a		;59f9   ; barra de la rafaga: lo pintado
	ld (0c87eh),a		;59fc   ; barra de la rafaga: paso
	ld hl,00a78h		;59ff   ; formas: tercio 2, caracter 4F
	ld a,000h		;5a02
	ld bc,00020h		;5a04
	call 00056h		;5a07   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld a,(0cc03h)		;5a0a   ; nave: lado
	ld d,a			;5a0d
	ld a,(0cc02h)		;5a0e   ; nave: altura
	ld e,a			;5a11
	push hl			;5a12
	ld hl,0cc25h		;5a13   ; las cinco fichas de los disparos
	ld b,005h		;5a16   ; cinco fichas
crea_disparo_5A18:
	push bc			;5a18   ; se guarda
	ld a,(hl)			;5a19   ; las cinco fichas de los disparos
	or a			;5a1a   ; las cinco fichas de los disparos: 0?
	jr nz,crea_disparo_5A83		;5a1b
	push hl			;5a1d
	ld (hl),001h		;5a1e
	inc hl			;5a20
	ld (hl),000h		;5a21
	inc hl			;5a23
	ld (hl),e			;5a24
	inc hl			;5a25
	inc hl			;5a26
	inc hl			;5a27
	ld (hl),d			;5a28
	inc hl			;5a29
	inc hl			;5a2a
	ld (hl),000h		;5a2b
	inc hl			;5a2d
	ld a,005h		;5a2e
	sub b			;5a30
	sla a		;5a31   ; x2
	sla a		;5a33   ; x4
	add a,028h		;5a35
	ld c,a			;5a37
	ld (hl),a			;5a38
	inc hl			;5a39
	ld (hl),00fh		;5a3a
	inc hl			;5a3c
	ld (hl),001h		;5a3d
	inc hl			;5a3f
	ld (hl),001h		;5a40
	inc hl			;5a42
	ld (hl),001h		;5a43
	inc hl			;5a45
	ld (hl),000h		;5a46
	inc hl			;5a48
	ld a,(0c8f6h)		;5a49   ; el arma
	ld (hl),a			;5a4c
	inc hl			;5a4d
	ld a,(0c840h)		;5a4e   ; su alcance
	ld (hl),a			;5a51
	inc hl			;5a52
	ld (hl),000h		;5a53
	ld a,(0c8f6h)		;5a55   ; arma que se dispara
	call dibujo_arma		;5a58   ; HL = el dibujo del arma A
	xor a			;5a5b
	call sube_figura		;5a5c   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
	ld a,(0c843h)		;5a5f   ; 1: es una bomba
	push af			;5a62
	or a			;5a63   ; 1: es una bomba: 0?
	jr nz,crea_disparo_5A75		;5a64
	ld a,(0c8f6h)		;5a66   ; arma que se dispara
	or a			;5a69   ; arma que se dispara: 0?
	jr nz,crea_disparo_5A70		;5a6a
	ld a,007h		;5a6c   ; suena el disparo
	jr crea_disparo_5A72		;5a6e
crea_disparo_5A70:
	ld a,008h		;5a70
crea_disparo_5A72:
	call suena		;5a72   ; pide el sonido A, salvo en la demostracion
crea_disparo_5A75:
	pop af			;5a75
	cp 001h		;5a76
	jr nz,crea_disparo_5A7F		;5a78
	ld a,005h		;5a7a   ; suena la bomba
	call suena		;5a7c   ; pide el sonido A, salvo en la demostracion
crea_disparo_5A7F:
	pop hl			;5a7f
	pop bc			;5a80
	pop hl			;5a81
	ret			;5a82
crea_disparo_5A83:
	ld bc,00011h		;5a83   ; 17 bytes por ficha
	add hl,bc			;5a86   ; la ficha siguiente
	pop bc			;5a87
	djnz crea_disparo_5A18		;5a88
	pop hl			;5a8a
crea_disparo_5A8B:
	ret			;5a8b
dibujo_arma:		; HL = el dibujo del arma A
	or a			;5a8c
	jr nz,dibujo_arma_5A92		;5a8d
	ld hl,08825h		;5a8f   ; los disparos y las bombas, cada uno en cuatro tamanos
dibujo_arma_5A92:
	cp 001h		;5a92
	jr nz,dibujo_arma_5A99		;5a94
	ld hl,088a5h		;5a96   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x80
dibujo_arma_5A99:
	cp 002h		;5a99
	jr nz,dibujo_arma_5AA0		;5a9b
	ld hl,08925h		;5a9d   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x100
dibujo_arma_5AA0:
	cp 003h		;5aa0
	jr nz,dibujo_arma_5AA7		;5aa2
	ld hl,08a25h		;5aa4   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x200
dibujo_arma_5AA7:
	cp 004h		;5aa7
	jr nz,dibujo_arma_5AAE		;5aa9
	ld hl,08aa5h		;5aab   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x280
dibujo_arma_5AAE:
	cp 006h		;5aae
	jr nz,dibujo_arma_5AB5		;5ab0
	ld hl,08c25h		;5ab2   ; los enemigos, cada uno en cuatro tamanos de 16x16
dibujo_arma_5AB5:
	cp 00ah		;5ab5
	jr nz,dibujo_arma_5ABC		;5ab7
	ld hl,089a5h		;5ab9   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x180
dibujo_arma_5ABC:
	cp 00bh		;5abc
	jr nz,dibujo_arma_5AC3		;5abe
	ld hl,089a5h		;5ac0   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x180
dibujo_arma_5AC3:
	cp 00ch		;5ac3
	jr nz,dibujo_arma_5ACA		;5ac5
	ld hl,08b25h		;5ac7   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x300
dibujo_arma_5ACA:
	cp 00dh		;5aca
	jr nz,dibujo_arma_5AD1		;5acc
	ld hl,08b25h		;5ace   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x300
dibujo_arma_5AD1:
	cp 00eh		;5ad1
	jr nz,dibujo_arma_5AD8		;5ad3
	ld hl,08ba5h		;5ad5   ; los disparos y las bombas, cada uno en cuatro tamanos, +0x380
dibujo_arma_5AD8:
	ret			;5ad8

; ----------------------------------------------------------------------
; ===== LA PERSPECTIVA =====
; ----------------------------------------------------------------------
proyecta:		; De altura, lado y distancia a la pantalla: linea (0xCD05), linea de la sombra (0xCD06) y columna (0xCD08)
	ld a,(0cd02h)		;5ad9   ; ficha: tipo; 0xFF, estalla
	or a			;5adc   ; ficha: tipo; 0xFF, estalla: 0?
	jr z,proyecta_5B43		;5add
	push hl			;5adf
	push de			;5ae0
	push bc			;5ae1
	ld a,(0cd09h)		;5ae2   ; la distancia
	srl a		;5ae5   ; su mitad
	ld b,a			;5ae7
	srl a		;5ae8   ; mas su cuarto: tres cuartos
	add a,b			;5aea
	neg		;5aeb
	add a,0ffh		;5aed   ; 255 menos eso
	ld b,a			;5aef
	push bc			;5af0
	ld a,(0cd09h)		;5af1   ; ficha: distancia
	neg		;5af4
	add a,0ffh		;5af6   ; 255 menos la distancia
	pop bc			;5af8
	ld c,a			;5af9
	push bc			;5afa
	ld a,(0cd07h)		;5afb   ; el lado...
	call multiplica_signo		;5afe   ; ...por la escala, y al centro
	ld a,h			;5b01
	ld (0cd08h),a		;5b02   ; ficha: columna
	pop bc			;5b05
	push bc			;5b06
	ld a,c			;5b07
	ld b,a			;5b08
	ld a,(0cd04h)		;5b09   ; la altura por la escala
	call multiplica		;5b0c   ; HL = A x B
	ld a,(0cd09h)		;5b0f   ; mas un cuarto de la distancia: el horizonte
	srl a		;5b12
	srl a		;5b14
	add a,h			;5b16
	ld (0cd05h),a		;5b17   ; ficha: linea
	pop bc			;5b1a
	xor a			;5b1b   ; la sombra, a altura 0
	call multiplica		;5b1c   ; HL = A x B
	ld a,(0cd09h)		;5b1f   ; ficha: distancia
	srl a		;5b22
	srl a		;5b24
	add a,h			;5b26
	ld (0cd06h),a		;5b27   ; ficha: linea de la sombra
	ld hl,0cd05h		;5b2a   ; ficha: linea
	ld a,(hl)			;5b2d   ; ficha: linea
	neg		;5b2e   ; la pantalla va al reves
	add a,0bfh		;5b30
	ld (hl),a			;5b32   ; a ficha: linea
	inc hl			;5b33
	ld a,(hl)			;5b34   ; ficha: linea de la sombra
	neg		;5b35
	add a,0bfh		;5b37
	ld (hl),a			;5b39   ; a ficha: linea de la sombra
	inc hl			;5b3a
	inc hl			;5b3b
	ld a,(hl)			;5b3c   ; ficha: columna
	add a,058h		;5b3d   ; el centro del campo de juego
	ld (hl),a			;5b3f   ; a ficha: columna
	pop bc			;5b40
	pop de			;5b41
	pop hl			;5b42
proyecta_5B43:
	ret			;5b43
tamano:		; A = que tamano de dibujo toca, por la distancia: 0 cerca, 3 lejos
	ld a,(0cd09h)		;5b44   ; ficha: distancia
	push bc			;5b47
	ld b,006h		;5b48   ; 6 veces
tamano_5B4A:
	srl a		;5b4a
	djnz tamano_5B4A		;5b4c   ; las 6
	pop bc			;5b4e
	ret			;5b4f

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
enemigos:		; Las ocho fichas: cada una a 0xCD02, un paso, y de vuelta
	ld a,(0c89ah)		;5b50   ; enemigos que hay
	xor a			;5b53
	ld (0c8f5h),a		;5b54   ; 1: ALART
	ld hl,0c846h		;5b57   ; hay algun enemigo
	ld (hl),000h		;5b5a
	ld hl,0c847h		;5b5c   ; la distancia del mas cercano
	ld (hl),0c8h		;5b5f
	ld hl,0cc7ah		;5b61   ; las ocho fichas de los enemigos
	ld b,008h		;5b64   ; ocho fichas
enemigos_5B66:
	push bc			;5b66   ; se guarda
	push hl			;5b67
	push hl			;5b68
	ld a,008h		;5b69
	sub b			;5b6b
	push af			;5b6c
	ld de,0cd02h		;5b6d   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;5b70   ; 17 bytes
	ldir		;5b73   ; copiado
	pop af			;5b75
	ld c,a			;5b76
	call mueve_enemigo		;5b77   ; un enemigo
	pop de			;5b7a
	ld hl,0cd02h		;5b7b   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;5b7e   ; 17 bytes por ficha
	ldir		;5b81   ; copiado
	pop hl			;5b83
	ld bc,00011h		;5b84   ; 17 bytes por ficha
	add hl,bc			;5b87   ; la ficha siguiente
	pop bc			;5b88
	djnz enemigos_5B66		;5b89
	call aviso_alerta		;5b8b   ; "ALART" si hay un enemigo encima, o se borra
	ret			;5b8e
mueve_enemigo:		; Un enemigo: si le toca, su rutina, su dibujo y su sitio; luego, los choques
	ld hl,0c846h		;5b8f   ; hay algun enemigo
	ld a,(0cd02h)		;5b92   ; el tipo
	or a			;5b95   ; ficha: tipo; 0xFF, estalla: 0?
	ret z			;5b96
	cp 0ffh		;5b97   ; 0xFF: esta estallando
	jp z,estalla_enemigo		;5b99   ; la explosion de un enemigo
	ld (hl),001h		;5b9c
	ld a,(0cd0dh)		;5b9e   ; su velocidad: con acarreo, le toca
	push hl			;5ba1
	ld hl,0cd0ch		;5ba2   ; ficha: velocidad
	sub (hl)			;5ba5
	pop hl			;5ba6
	ld (0cd0dh),a		;5ba7   ; ficha: cuenta de la velocidad
	jp nc,mueve_enemigo_5C89		;5baa
	ld a,(0cd02h)		;5bad   ; el tipo
	dec a			;5bb0
	ld h,000h		;5bb1
	ld l,a			;5bb3
	add hl,hl			;5bb4   ; cuatro bytes por tipo
	add hl,hl			;5bb5   ; x4
	ld de,08108h		;5bb6   ; la tabla
	add hl,de			;5bb9
	push hl			;5bba
	ld a,(hl)			;5bbb   ; la palabra de (HL)
	inc hl			;5bbc
	ld h,(hl)			;5bbd
	ld l,a			;5bbe   ; en HL
	ld a,(0cd12h)		;5bbf   ; ficha: dibujo de antes
	ld (0c89ch),a		;5bc2   ; dibujo de antes
	push bc			;5bc5
	call salta_hl		;5bc6   ; su rutina
	pop bc			;5bc9
	pop hl			;5bca
	inc hl			;5bcb
	inc hl			;5bcc
	ld a,(hl)			;5bcd   ; la palabra de (HL)
	inc hl			;5bce
	ld h,(hl)			;5bcf
	ld l,a			;5bd0   ; en HL
	ld a,(hl)			;5bd1
	inc hl			;5bd2
	ld e,a			;5bd3
	ld a,(hl)			;5bd4
	inc hl			;5bd5
	ld d,a			;5bd6
	ld a,(hl)			;5bd7
	inc hl			;5bd8
	ld (0c834h),a		;5bd9   ; los puntos
	ld a,(hl)			;5bdc
	inc hl			;5bdd
	ld a,(0cd03h)		;5bde   ; el cuadro de la animacion
	or a			;5be1
	add a,l			;5be2
	jr nc,mueve_enemigo_5BE6		;5be3
	inc h			;5be5
mueve_enemigo_5BE6:
	ld l,a			;5be6
	ld a,(hl)			;5be7
	ld (0c89bh),a		;5be8   ; que dibujo es
	call proyecta		;5beb   ; de altura, lado y distancia a la pantalla
	ld h,d			;5bee
	ld l,e			;5bef
	ld a,(0c847h)		;5bf0   ; la distancia del mas cercano
	ld b,a			;5bf3
	ld a,(0cd09h)		;5bf4   ; ficha: distancia
	cp b			;5bf7   ; es el que mas cerca esta?
	jr c,mueve_enemigo_5C06		;5bf8
	ld a,(0cd07h)		;5bfa   ; ficha: lado
	ld (0c83eh),a		;5bfd
	ld a,(0cd04h)		;5c00   ; ficha: altura
	ld (0c83fh),a		;5c03
mueve_enemigo_5C06:
	ld a,(0c89bh)		;5c06   ; dibujo que toca
	cp 0ffh		;5c09   ; dibujo que toca: es 0xFF?
	jr nz,mueve_enemigo_5C10		;5c0b
	ld a,(0cd03h)		;5c0d   ; ficha: cuadro
mueve_enemigo_5C10:
	or a			;5c10   ; el dibujo que toca
	jr z,mueve_enemigo_5C1C		;5c11
	push de			;5c13
	ld de,00080h		;5c14   ; 128 bytes por dibujo
	add hl,de			;5c17
	pop de			;5c18
	dec a			;5c19
	jr mueve_enemigo_5C10		;5c1a
mueve_enemigo_5C1C:
	call tamano		;5c1c   ; el tamano
	ld b,a			;5c1f
	ld a,(0cd0fh)		;5c20   ; ficha: tamano
	sub b			;5c23   ; cambia de tamano...
	ld e,a			;5c24
	push bc			;5c25
	ld a,(0c89bh)		;5c26   ; dibujo que toca
	cp 0ffh		;5c29   ; dibujo que toca: es 0xFF?
	jr nz,mueve_enemigo_5C31		;5c2b
	ld a,001h		;5c2d
	jr mueve_enemigo_5C37		;5c2f
mueve_enemigo_5C31:
	push hl			;5c31   ; se guarda
	ld hl,0c89ch		;5c32   ; dibujo de antes
	sub (hl)			;5c35   ; ...o de dibujo?
	pop hl			;5c36
mueve_enemigo_5C37:
	pop bc			;5c37
	or e			;5c38
	or a			;5c39
	jr z,mueve_enemigo_5C64		;5c3a
	ld a,(0c89bh)		;5c3c   ; dibujo que toca
	ld (0cd12h),a		;5c3f   ; ficha: dibujo de antes
	ld a,c			;5c42
	sla a		;5c43   ; x2
	sla a		;5c45   ; x4
	add a,04ch		;5c47
	ld (0cd0ah),a		;5c49   ; ficha: forma del sprite
	ld c,a			;5c4c
	ld a,b			;5c4d
	ld (0cd0fh),a		;5c4e   ; ficha: tamano
	ld a,(0c89bh)		;5c51   ; dibujo que toca
	cp 0ffh		;5c54   ; dibujo que toca: es 0xFF?
	jr nz,mueve_enemigo_5C5E		;5c56
	ld a,(0cd12h)		;5c58   ; ficha: dibujo de antes
	dec a			;5c5b
	jr mueve_enemigo_5C61		;5c5c
mueve_enemigo_5C5E:
	ld a,(0cd0fh)		;5c5e   ; ficha: tamano
mueve_enemigo_5C61:
	call sube_figura		;5c61   ; a la VRAM
mueve_enemigo_5C64:
	ld a,(0cd08h)		;5c64   ; se sale por la derecha?
	cp 0b0h		;5c67   ; ficha: columna: llega a 0xB0?
	jr c,mueve_enemigo_5C70		;5c69
	call quita_enemigo		;5c6b   ; uno menos y la ficha libre
	jr mueve_enemigo_5CDF		;5c6e
mueve_enemigo_5C70:
	cp 004h		;5c70   ; por la izquierda?
	jr nc,mueve_enemigo_5C79		;5c72
	call quita_enemigo		;5c74   ; uno menos y la ficha libre
	jr mueve_enemigo_5CDF		;5c77
mueve_enemigo_5C79:
	ld a,(0cd05h)		;5c79   ; por arriba o por abajo?
	cp 0c0h		;5c7c   ; ficha: linea: llega a 0xC0?
	jr c,mueve_enemigo_5C89		;5c7e
	cp 0efh		;5c80   ; ficha: linea: llega a 0xEF?
	jr nc,mueve_enemigo_5C89		;5c82
	call quita_enemigo		;5c84   ; uno menos y la ficha libre
	jr mueve_enemigo_5CDF		;5c87
mueve_enemigo_5C89:
	ld a,(0cd03h)		;5c89   ; ficha: cuadro
	inc a			;5c8c
	jr z,mueve_enemigo_5CD8		;5c8d
	call choca_nave		;5c8f   ; contra la nave
	jr nc,mueve_enemigo_5C9C		;5c92
	call da_puntos		;5c94   ; puntos
	ld a,084h		;5c97   ; suena
	call suena		;5c99   ; pide el sonido A, salvo en la demostracion
mueve_enemigo_5C9C:
	call choca_disparos		;5c9c   ; con acarreo si le da uno de los cinco disparos
	jr nc,mueve_enemigo_5CD8		;5c9f   ; contra los disparos
	ld a,(0cd02h)		;5ca1   ; ficha: tipo; 0xFF, estalla
	cp 006h		;5ca4   ; a los disparos enemigos no se les da
	jr z,mueve_enemigo_5CD8		;5ca6
	cp 01dh		;5ca8   ; ficha: tipo; 0xFF, estalla: es 0x1D?
	jr z,mueve_enemigo_5CD8		;5caa
	call da_puntos		;5cac   ; puntos
	ld a,003h		;5caf   ; suena
	call suena		;5cb1   ; pide el sonido A, salvo en la demostracion
	ld a,001h		;5cb4
	ld (0cd0dh),a		;5cb6   ; ficha: cuenta de la velocidad
	dec a			;5cb9
	ld (0cd03h),a		;5cba   ; ficha: cuadro
	dec a			;5cbd
	ld (0cd02h),a		;5cbe   ; 0xFF: a estallar
	ld a,(0c89ah)		;5cc1   ; enemigos que hay
	dec a			;5cc4
	ld (0c89ah),a		;5cc5   ; enemigos que hay
	ld a,(0c89dh)		;5cc8   ; entra el jefe
	dec a			;5ccb   ; entra el jefe: 1?
	or a			;5ccc   ; entra el jefe: 0?
	jr z,mueve_enemigo_5CD6		;5ccd
	ld a,(0cc0fh)		;5ccf   ; uno mas para el objeto
	inc a			;5cd2
	ld (0cc0fh),a		;5cd3   ; enemigos derribados para el objeto
mueve_enemigo_5CD6:
	jr mueve_enemigo_5CDF		;5cd6
mueve_enemigo_5CD8:
	ld a,(0cd09h)		;5cd8   ; ficha: distancia
	or a			;5cdb   ; ficha: distancia: 0?
	call z,quita_enemigo		;5cdc   ; ha llegado a la nave: fuera
mueve_enemigo_5CDF:
	ret			;5cdf
crea_enemigo:		; Una ficha nueva: C tipo, E altura, D lado, 0xC878 distancia
	push hl			;5ce0   ; se guarda
	ld hl,0cc7ah		;5ce1   ; las ocho fichas de los enemigos
	ld b,008h		;5ce4   ; ocho fichas
crea_enemigo_5CE6:
	push bc			;5ce6   ; se guarda
	ld a,(hl)			;5ce7   ; las ocho fichas de los enemigos
	or a			;5ce8   ; las ocho fichas de los enemigos: 0?
	jp nz,crea_enemigo_5D98		;5ce9
	ld a,(0c89ah)		;5cec   ; enemigos que hay
	inc a			;5cef
	ld (0c89ah),a		;5cf0   ; enemigos que hay
	ld (hl),c			;5cf3
	inc hl			;5cf4
	ld (hl),000h		;5cf5
	inc hl			;5cf7
	ld (hl),e			;5cf8
	inc hl			;5cf9
	inc hl			;5cfa
	inc hl			;5cfb
	ld (hl),d			;5cfc
	inc hl			;5cfd
	inc hl			;5cfe
	ld a,(0c878h)		;5cff   ; distancia a la que sale
	ld (hl),a			;5d02
	inc hl			;5d03
	ld a,008h		;5d04
	sub b			;5d06
	sla a		;5d07   ; x2
	sla a		;5d09   ; x4
	add a,04ch		;5d0b
	ld c,a			;5d0d
	ld (hl),a			;5d0e
	inc hl			;5d0f
	ld a,(0c903h)		;5d10   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	push af			;5d13
	cp 004h		;5d14   ; de donde sale el enemigo: la orden menos 1; 4, del jefe: llega a 0x04?
	jr nc,crea_enemigo_5D33		;5d16
	push hl			;5d18
	push bc			;5d19
	ld hl,0b1dfh		;5d1a   ; el color, por fase
	ld a,(0c8fbh)		;5d1d   ; fase, 0 a 5
	sla a		;5d20   ; x2
	sla a		;5d22   ; x4
	push hl			;5d24
	ld hl,0c903h		;5d25   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	add a,(hl)			;5d28
	pop hl			;5d29
	ld b,000h		;5d2a
	ld c,a			;5d2c
	add hl,bc			;5d2d
	ld a,(hl)			;5d2e
	pop bc			;5d2f
	pop hl			;5d30
	ld (hl),a			;5d31
	inc hl			;5d32
crea_enemigo_5D33:
	pop af			;5d33
	cp 004h		;5d34
	jr nz,crea_enemigo_5D3D		;5d36
	ld a,(0cd0bh)		;5d38   ; ficha: color
	ld (hl),a			;5d3b
	inc hl			;5d3c
crea_enemigo_5D3D:
	ld a,(0c903h)		;5d3d   ; la velocidad, segun de donde viene
	or a			;5d40   ; de donde sale el enemigo: la orden menos 1; 4, del jefe: 0?
	jr nz,crea_enemigo_5D45		;5d41
	ld a,080h		;5d43
crea_enemigo_5D45:
	cp 001h		;5d45
	jr nz,crea_enemigo_5D4B		;5d47
	ld a,030h		;5d49
crea_enemigo_5D4B:
	cp 002h		;5d4b
	jr nz,crea_enemigo_5D51		;5d4d
	ld a,040h		;5d4f
crea_enemigo_5D51:
	cp 003h		;5d51
	jr nz,crea_enemigo_5D57		;5d53
	ld a,0c8h		;5d55
crea_enemigo_5D57:
	cp 004h		;5d57
	jr nz,crea_enemigo_5D5D		;5d59
	ld a,07fh		;5d5b
crea_enemigo_5D5D:
	ld (hl),a			;5d5d
	inc hl			;5d5e
	ld (hl),001h		;5d5f
	inc hl			;5d61
	ld (hl),001h		;5d62
	inc hl			;5d64
	ld (hl),000h		;5d65
	inc hl			;5d67
	ld a,(0c903h)		;5d68   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	ld (hl),a			;5d6b
	inc hl			;5d6c
	ld a,(0cd11h)		;5d6d   ; ficha: alcance
	ld (hl),a			;5d70
	inc hl			;5d71
	ld (hl),000h		;5d72
	ld a,(0c844h)		;5d74   ; tipo del enemigo que sale
	dec a			;5d77
	ld h,000h		;5d78
	ld l,a			;5d7a
	add hl,hl			;5d7b   ; x2
	add hl,hl			;5d7c   ; x4
	ld de,08108h		;5d7d   ; los 29 tipos
	add hl,de			;5d80
	inc hl			;5d81
	inc hl			;5d82
	ld a,(hl)			;5d83   ; la palabra de (HL)
	inc hl			;5d84
	ld h,(hl)			;5d85
	ld l,a			;5d86   ; en HL
	ld a,(hl)			;5d87
	inc hl			;5d88
	ld e,a			;5d89
	ld a,(hl)			;5d8a
	inc hl			;5d8b
	ld d,a			;5d8c
	inc hl			;5d8d
	inc hl			;5d8e
	ld a,(hl)			;5d8f
	ld h,d			;5d90
	ld l,e			;5d91
	call sube_figura		;5d92   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
	pop bc			;5d95
	jr crea_enemigo_5DA1		;5d96
crea_enemigo_5D98:
	ld bc,00011h		;5d98   ; 17 bytes por ficha
	add hl,bc			;5d9b   ; la ficha siguiente
	pop bc			;5d9c
	dec b			;5d9d
	jp nz,crea_enemigo_5CE6		;5d9e
crea_enemigo_5DA1:
	pop hl			;5da1
	ret			;5da2
da_puntos:		; Suma los puntos del enemigo
	push hl			;5da3   ; se guarda
	ld a,(0c834h)		;5da4   ; puntos del enemigo
	ld h,000h		;5da7
	ld l,a			;5da9
	call suma_puntos		;5daa   ; suma HL
	pop hl			;5dad
	ret			;5dae
quita_enemigo:		; Uno menos y la ficha libre
	ld a,(0c89ah)		;5daf   ; enemigos que hay
	dec a			;5db2
	ld (0c89ah),a		;5db3   ; enemigos que hay
quita_enemigo_5DB6:
	xor a			;5db6
	ld (0cd02h),a		;5db7   ; ficha: tipo; 0xFF, estalla
	ret			;5dba
a_tabla_sprites:		; Los cuatro bytes de un sprite, desde la ficha DE. B = 0, su sombra
	cp 0feh		;5dbb
	jr nz,a_tabla_sprites_5DC6		;5dbd
	push af			;5dbf
	ld a,001h		;5dc0
	ld (0c87dh),a		;5dc2   ; es un disparo de la nave
	pop af			;5dc5
a_tabla_sprites_5DC6:
	or a			;5dc6   ; cerca o lejos de la pantalla?
	jr nz,a_tabla_sprites_5DCF		;5dc7
	ld a,0dch		;5dc9   ; linea 220: fuera
	ld (de),a			;5dcb
	inc de			;5dcc
	jr a_tabla_sprites_5DD3		;5dcd
a_tabla_sprites_5DCF:
	ld a,(de)			;5dcf
	inc de			;5dd0
	sub 010h		;5dd1   ; el centro del sprite
a_tabla_sprites_5DD3:
	di			;5dd3   ; sin que la interrupcion toque el VDP
	call a_vram		;5dd4   ; A por el puerto de datos del VDP
	inc b			;5dd7   ; solo mira si es 0
	dec b			;5dd8
	jr z,a_tabla_sprites_5DDC		;5dd9
	inc de			;5ddb
a_tabla_sprites_5DDC:
	ld a,(0c87dh)		;5ddc   ; es un disparo de la nave
	dec a			;5ddf   ; es un disparo de la nave: 1?
	jr nz,a_tabla_sprites_5DE3		;5de0
	inc de			;5de2
a_tabla_sprites_5DE3:
	inc de			;5de3
	ld a,(de)			;5de4
	inc de			;5de5
	sub 008h		;5de6
	call a_vram		;5de8   ; A por el puerto de datos del VDP
	inc de			;5deb
	ld a,(0c87dh)		;5dec   ; es un disparo de la nave
	dec a			;5def   ; es un disparo de la nave: 1?
	jr nz,a_tabla_sprites_5E09		;5df0
	inc de			;5df2
	inc de			;5df3
	inc de			;5df4
	inc de			;5df5
	inc de			;5df6
	ld a,(de)			;5df7
	inc de			;5df8
	sla a		;5df9   ; x2
	sla a		;5dfb   ; x4
	add a,03ch		;5dfd
	call a_vram		;5dff   ; A por el puerto de datos del VDP
	dec de			;5e02
	dec de			;5e03
	dec de			;5e04
	dec de			;5e05
	dec de			;5e06
	jr a_tabla_sprites_5E0E		;5e07
a_tabla_sprites_5E09:
	ld a,(de)			;5e09
	inc de			;5e0a
	call a_vram		;5e0b   ; A por el puerto de datos del VDP
a_tabla_sprites_5E0E:
	ld a,(de)			;5e0e
	inc b			;5e0f   ; solo mira si es 0
	dec b			;5e10
	jr nz,a_tabla_sprites_5E1F		;5e11
	ld a,(0c87dh)		;5e13   ; es un disparo de la nave
	dec a			;5e16   ; es un disparo de la nave: 1?
	jr nz,a_tabla_sprites_5E1D		;5e17
	ld a,006h		;5e19
	jr a_tabla_sprites_5E1F		;5e1b
a_tabla_sprites_5E1D:
	ld a,001h		;5e1d
a_tabla_sprites_5E1F:
	call a_vram		;5e1f   ; A por el puerto de datos del VDP
	xor a			;5e22
	ld (0c87dh),a		;5e23   ; es un disparo de la nave
	ei			;5e26
	ret			;5e27
paso_explosion:		; Una vuelta menos para el dibujo siguiente
	ld a,(0cd0dh)		;5e28   ; ficha: cuenta de la velocidad
	cp 001h		;5e2b   ; ficha: cuenta de la velocidad: llega a 0x01?
	jr c,paso_explosion_5E33		;5e2d
	dec a			;5e2f
	ld (0cd0dh),a		;5e30   ; ficha: cuenta de la velocidad
paso_explosion_5E33:
	ret			;5e33
explosion_cuenta:		; Sin llamar: una vuelta menos
	ld hl,0cd0dh		;5e34   ; ficha: cuenta de la velocidad
	dec (hl)			;5e37   ; ficha: cuenta de la velocidad: uno menos
	ld a,(hl)			;5e38   ; ficha: cuenta de la velocidad
	ret			;5e39
estalla_enemigo:		; La explosion de un enemigo: cuatro dibujos, del tamano que toque
	call paso_explosion		;5e3a   ; una vuelta menos para el dibujo siguiente
	or a			;5e3d
	jr nz,estalla_enemigo_5E74		;5e3e
	ld a,008h		;5e40
	ld (0cd0dh),a		;5e42   ; ficha: cuenta de la velocidad
	ld a,c			;5e45
	sla a		;5e46   ; x2
	sla a		;5e48   ; x4
	add a,04ch		;5e4a
	ld c,a			;5e4c
	ld a,00bh		;5e4d
	ld (0cd0bh),a		;5e4f   ; ficha: color
	ld a,(0cd0fh)		;5e52   ; ficha: tamano
	ld b,a			;5e55
	ld hl,0d578h		;5e56   ; la explosion descomprimida
	dec a			;5e59
	inc a			;5e5a
	jr z,estalla_enemigo_5E65		;5e5b
estalla_enemigo_5E5D:
	push de			;5e5d   ; se guarda
	ld de,00080h		;5e5e
	add hl,de			;5e61
	pop de			;5e62
	djnz estalla_enemigo_5E5D		;5e63
estalla_enemigo_5E65:
	ld a,(0cd03h)		;5e65   ; ficha: cuadro
	inc a			;5e68
	cp 004h		;5e69   ; ficha: cuadro: es 0x04?
	jp z,quita_enemigo_5DB6		;5e6b
	ld (0cd03h),a		;5e6e   ; ficha: cuadro
	call sube_figura		;5e71   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
estalla_enemigo_5E74:
	ret			;5e74
salta_hl:		; Salta a la rutina del enemigo
	jp (hl)			;5e75

; ----------------------------------------------------------------------
; ===== LOS CHOQUES =====
; ----------------------------------------------------------------------
choca_nave:		; Con acarreo si un enemigo da a la nave y no queda escudo. Si queda, le quita cuatro puntos y el enemigo estalla
	push hl			;5e76   ; se guarda
	ld hl,041cch		;5e77   ; un 0
	ld a,(hl)			;5e7a   ; un 1 en 0x41CC lo salta todo
	dec a			;5e7b
	jr nz,choca_nave_5E81		;5e7c
	pop hl			;5e7e
	or a			;5e7f
	ret			;5e80
choca_nave_5E81:
	ld a,(0c900h)		;5e81   ; la nave estalla
	or a			;5e84   ; la nave estalla: 0?
	jp nz,choca_nave_5F4E		;5e85
	ld hl,0cc02h		;5e88   ; nave: altura
	ld a,(0cd04h)		;5e8b   ; ficha: altura
	sub (hl)			;5e8e
	jr nc,choca_nave_5E93		;5e8f
	neg		;5e91   ; sin signo
choca_nave_5E93:
	cp 00eh		;5e93   ; 14 puntos de altura
	jp nc,choca_nave_5F4E		;5e95
	inc hl			;5e98
	ld a,(0cd07h)		;5e99   ; ficha: lado
	sub (hl)			;5e9c
	jr nc,choca_nave_5EA1		;5e9d
	neg		;5e9f   ; sin signo
choca_nave_5EA1:
	cp 00eh		;5ea1   ; y 14 de lado
	jp nc,choca_nave_5F4E		;5ea3
	inc hl			;5ea6
	ld a,(0cd09h)		;5ea7   ; ficha: distancia
	sub (hl)			;5eaa
	jr nc,choca_nave_5EAF		;5eab
	neg		;5ead   ; sin signo
choca_nave_5EAF:
	cp 040h		;5eaf   ; a menos de 0x40 de distancia, ALART
	jr nc,choca_nave_5EBC		;5eb1
	push af			;5eb3
	ld a,(0c8f5h)		;5eb4   ; 1: ALART
	inc a			;5eb7
	ld (0c8f5h),a		;5eb8   ; 1: ALART
	pop af			;5ebb
choca_nave_5EBC:
	cp 010h		;5ebc   ; a menos de 0x10, choca
	jp nc,choca_nave_5F4E		;5ebe
	ld a,(0c883h)		;5ec1   ; queda escudo?
	ld b,a			;5ec4
	ld a,(0c882h)		;5ec5   ; escudo: lo pintado
	or b			;5ec8
	or a			;5ec9   ; escudo: lo pintado: 0?
	jr z,choca_nave_5F1A		;5eca
	ld a,(0c887h)		;5ecc   ; la nave ha recibido un golpe
	dec a			;5ecf   ; la nave ha recibido un golpe: 1?
	jr z,choca_nave_5EDA		;5ed0
	xor a			;5ed2
	ld (0c888h),a		;5ed3   ; parpadeo del golpe
	inc a			;5ed6
	ld (0c887h),a		;5ed7   ; la nave ha recibido un golpe
choca_nave_5EDA:
	call escudo_baja		;5eda   ; cuatro puntos menos
	call pinta_escudo		;5edd   ; la barra del escudo
	call escudo_baja		;5ee0   ; un paso menos
	call pinta_escudo		;5ee3   ; la barra del escudo
	call escudo_baja		;5ee6   ; un paso menos
	call pinta_escudo		;5ee9   ; la barra del escudo
	call escudo_baja		;5eec   ; un paso menos
	call da_puntos		;5eef   ; suma los puntos del enemigo
	ld a,003h		;5ef2
	call suena		;5ef4   ; pide el sonido A, salvo en la demostracion
	ld a,001h		;5ef7
	ld (0cd0dh),a		;5ef9   ; ficha: cuenta de la velocidad
	dec a			;5efc
	ld (0cd03h),a		;5efd   ; ficha: cuadro
	dec a			;5f00
	ld (0cd02h),a		;5f01   ; ficha: tipo; 0xFF, estalla
	ld a,(0c89dh)		;5f04   ; entra el jefe
	dec a			;5f07   ; entra el jefe: 1?
	or a			;5f08   ; entra el jefe: 0?
	jr z,choca_nave_5F12		;5f09
	ld a,(0cc0fh)		;5f0b   ; enemigos derribados para el objeto
	inc a			;5f0e
	ld (0cc0fh),a		;5f0f   ; enemigos derribados para el objeto
choca_nave_5F12:
	ld a,005h		;5f12
	call suena		;5f14   ; pide el sonido A, salvo en la demostracion
	or a			;5f17
	jr choca_nave_5F4F		;5f18
choca_nave_5F1A:
	call borra_avisos		;5f1a   ; la nave cae
	ld a,0ffh		;5f1d
	ld (0c902h),a		;5f1f   ; dibujo de la explosion de la nave
	xor a			;5f22
	ld (0cd02h),a		;5f23   ; ficha: tipo; 0xFF, estalla
	ld (0cd03h),a		;5f26   ; ficha: cuadro
	ld (0c901h),a		;5f29   ; cuenta desde que cae
	ld (0c887h),a		;5f2c   ; la nave ha recibido un golpe
	inc a			;5f2f
	ld (0c900h),a		;5f30   ; a estallar
	ld (0c949h),a		;5f33   ; lo que falta para mover la nave
	xor a			;5f36
	ld (0c87eh),a		;5f37   ; barra de la rafaga: paso
	ld (0c87fh),a		;5f3a   ; barra de la rafaga: lo pintado
	ld (0c880h),a		;5f3d   ; barra de la rafaga: casilla
	ld hl,00a78h		;5f40   ; formas: tercio 2, caracter 4F
	ld a,000h		;5f43
	ld bc,00020h		;5f45
	call 00056h		;5f48   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	scf			;5f4b
	jr choca_nave_5F4F		;5f4c
choca_nave_5F4E:
	or a			;5f4e
choca_nave_5F4F:
	pop hl			;5f4f
	ret			;5f50
choca_objeto:		; Con acarreo si la nave coge el objeto
	push hl			;5f51   ; se guarda
	ld a,(0c900h)		;5f52   ; la nave estalla
	or a			;5f55   ; la nave estalla: 0?
	jr nz,choca_objeto_5F84		;5f56
	ld hl,0cc02h		;5f58   ; nave: altura
	ld a,(0cd04h)		;5f5b   ; ficha: altura
	sub (hl)			;5f5e
	jr nc,choca_objeto_5F63		;5f5f
	neg		;5f61   ; sin signo
choca_objeto_5F63:
	cp 010h		;5f63
	jr nc,choca_objeto_5F84		;5f65
	inc hl			;5f67
	ld a,(0cd07h)		;5f68   ; ficha: lado
	sub (hl)			;5f6b
	jr nc,choca_objeto_5F70		;5f6c
	neg		;5f6e   ; sin signo
choca_objeto_5F70:
	cp 010h		;5f70
	jr nc,choca_objeto_5F84		;5f72
	inc hl			;5f74
	ld a,(0cd09h)		;5f75   ; ficha: distancia
	sub (hl)			;5f78
	jr nc,choca_objeto_5F7D		;5f79
	neg		;5f7b   ; sin signo
choca_objeto_5F7D:
	cp 010h		;5f7d
	jr nc,choca_objeto_5F84		;5f7f
	scf			;5f81
	jr choca_nave_5F4F		;5f82
choca_objeto_5F84:
	or a			;5f84
	jr choca_nave_5F4F		;5f85
choca_disparos:		; Con acarreo si le da uno de los cinco disparos. El ancho depende del arma y de lo lejos que haya salido
	push hl			;5f87   ; se guarda
	push de			;5f88
	ld hl,0cc25h		;5f89   ; las cinco fichas de los disparos
	ld a,(0c840h)		;5f8c   ; el alcance del arma
	ld c,a			;5f8f
	ld b,005h		;5f90
choca_disparos_5F92:
	push hl			;5f92   ; se guarda
	push de			;5f93
	ld de,0000dh		;5f94
	add hl,de			;5f97
	pop de			;5f98
	ld a,(hl)			;5f99
	ld c,a			;5f9a
	sla c		;5f9b   ; dos menos por cada tamano
	inc hl			;5f9d
	inc hl			;5f9e
	ld a,(hl)			;5f9f
	sub c			;5fa0
	ld c,a			;5fa1
	pop hl			;5fa2
	push hl			;5fa3
	ld a,(hl)			;5fa4
	or a			;5fa5
	jr z,choca_disparos_5FF4		;5fa6
	inc hl			;5fa8
	inc hl			;5fa9
	ld a,(0cd04h)		;5faa   ; ficha: altura
	sub (hl)			;5fad
	jr nc,choca_disparos_5FB2		;5fae
	neg		;5fb0   ; sin signo
choca_disparos_5FB2:
	cp c			;5fb2   ; la altura
	jr nc,choca_disparos_5FF4		;5fb3
	inc hl			;5fb5
	inc hl			;5fb6
	inc hl			;5fb7
	ld a,(0cd07h)		;5fb8   ; ficha: lado
	sub (hl)			;5fbb
	jr nc,choca_disparos_5FC0		;5fbc
	neg		;5fbe   ; sin signo
choca_disparos_5FC0:
	cp c			;5fc0   ; el lado
	jr nc,choca_disparos_5FF4		;5fc1
	inc hl			;5fc3
	inc hl			;5fc4
	ld a,(0cd09h)		;5fc5   ; ficha: distancia
	sub (hl)			;5fc8
	jr nc,choca_disparos_5FCD		;5fc9
	neg		;5fcb   ; sin signo
choca_disparos_5FCD:
	cp 010h		;5fcd   ; y la distancia
	jr nc,choca_disparos_5FF4		;5fcf
	pop hl			;5fd1
	push hl			;5fd2
	push de			;5fd3
	ld de,0000eh		;5fd4
	add hl,de			;5fd7
	pop de			;5fd8
	ld a,(hl)			;5fd9
	pop hl			;5fda
	cp 001h		;5fdb   ; BEAM, BOMB2, LASER2 y BOMBES siguen adelante
	jr z,choca_disparos_5FF1		;5fdd
	cp 00bh		;5fdf
	jr z,choca_disparos_5FF1		;5fe1
	cp 003h		;5fe3
	jr z,choca_disparos_5FF1		;5fe5
	cp 00dh		;5fe7
	jr z,choca_disparos_5FF1		;5fe9
	xor a			;5feb   ; los demas se gastan
	ld (hl),a			;5fec
	inc hl			;5fed
	inc hl			;5fee
	ld (hl),0dch		;5fef   ; fuera de la pantalla
choca_disparos_5FF1:
	scf			;5ff1
	jr choca_disparos_5FFC		;5ff2
choca_disparos_5FF4:
	pop hl			;5ff4
	ld de,00011h		;5ff5   ; 17 bytes por ficha
	add hl,de			;5ff8   ; la ficha siguiente
	djnz choca_disparos_5F92		;5ff9
	or a			;5ffb
choca_disparos_5FFC:
	pop de			;5ffc
	pop hl			;5ffd
	ret			;5ffe

; ----------------------------------------------------------------------
; ===== EL SUELO =====
; ----------------------------------------------------------------------
suelo:		; Las bandas del suelo: tres repartos de colores, uno tras otro, que parecen avanzar
	ld a,(0c8ffh)		;5fff   ; la nave ha caido
	or a			;6002   ; la nave ha caido: 0?
	jr nz,suelo_6062		;6003
	ld a,(0c89eh)		;6005   ; con el jefe el suelo se para
	dec a			;6008   ; el jefe esta: 1?
	jr z,suelo_6062		;6009
	ld hl,0c896h		;600b   ; 1: toca un paso del guion
	ld a,(hl)			;600e   ; 1: toca un paso del guion
	dec a			;600f   ; 1: toca un paso del guion: 1?
	jr nz,suelo_6062		;6010
	ld a,(0c89dh)		;6012   ; entra el jefe
	dec a			;6015   ; entra el jefe: 1?
	jr nz,suelo_601D		;6016
	ld hl,0c896h		;6018   ; 1: toca un paso del guion
	ld (hl),000h		;601b
suelo_601D:
	ld a,(0c897h)		;601d   ; colores del suelo
	ld c,a			;6020
	ld hl,0c876h		;6021   ; paso de las bandas del suelo
	ld a,(hl)			;6024   ; paso de las bandas del suelo
	inc a			;6025
	cp 003h		;6026   ; tres pasos
	jr nz,suelo_602B		;6028
	xor a			;602a
suelo_602B:
	ld (hl),a			;602b   ; a paso de las bandas del suelo
	ld de,0b210h		;602c   ; el paso 0
	or a			;602f
	jr nz,suelo_603B		;6030
	ld de,0b1f7h		;6032   ; el paso 1, y el otro color
	ld a,(0c898h)		;6035   ; colores del suelo, al reves
	ld c,a			;6038
	jr suelo_6042		;6039
suelo_603B:
	cp 001h		;603b
	jr nz,suelo_6042		;603d
	ld de,0b203h		;603f   ; el paso 2
suelo_6042:
	ld hl,03280h		;6042   ; los colores del tercer tercio
	call 00053h		;6045   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;6048   ; sin que la interrupcion toque el VDP
	ld b,016h		;6049
suelo_604B:
	push bc			;604b   ; se guarda
	push de			;604c
suelo_604D:
	ld a,(de)			;604d
	inc de			;604e
	or a			;604f
	jr z,suelo_605D		;6050
	ld b,a			;6052
	ld a,c			;6053
	xor 088h		;6054   ; de un color al otro
	ld c,a			;6056
suelo_6057:
	out (098h),a		;6057   ; al VDP, sin esperar
	djnz suelo_6057		;6059
	jr suelo_604D		;605b
suelo_605D:
	pop de			;605d
	pop bc			;605e
	djnz suelo_604B		;605f
	ei			;6061
suelo_6062:
	ret			;6062
mueve_horizonte:		; Un paso de las figuras del horizonte, que se abren hacia los lados
	push af			;6063   ; se guarda
	push bc			;6064
	push de			;6065
	push hl			;6066
	ld b,a			;6067
	ld a,(0c89dh)		;6068   ; entra el jefe
	or a			;606b   ; entra el jefe: 0?
	jr nz,mueve_horizonte_6092		;606c
	ld a,b			;606e
	push af			;606f
	call horizonte_todo		;6070   ; las dos filas, cada mitad hacia su lado
	pop af			;6073
	call horizonte_paso		;6074   ; pasa a la figura A del horizonte
	call pinta_horizonte		;6077   ; las dos figuras del centro, segun el paso
	ld hl,0c84ah		;607a   ; horizonte, fila de arriba
	ld de,019c0h		;607d   ; nombres: fila 14, columna 0
	ld bc,00016h		;6080
	call 0005ch		;6083   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0c860h		;6086   ; horizonte, fila de abajo
	ld de,019e0h		;6089   ; nombres: fila 15, columna 0
	ld bc,00016h		;608c
	call 0005ch		;608f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
mueve_horizonte_6092:
	pop hl			;6092
	pop de			;6093
	pop bc			;6094
	pop af			;6095
	ret			;6096
pinta_horizonte:		; Las dos figuras del centro, segun el paso
	ld a,(0c88eh)		;6097   ; que figura del horizonte
	ld hl,09e3eh		;609a   ; los cuatro juegos de figuras del horizonte
	ld d,000h		;609d
	ld e,a			;609f
	sla e		;60a0
	jr nc,pinta_horizonte_60A5		;60a2
	inc d			;60a4
pinta_horizonte_60A5:
	sla e		;60a5
	jr nc,pinta_horizonte_60AA		;60a7
	inc d			;60a9
pinta_horizonte_60AA:
	add hl,de			;60aa
	ld a,(0c88fh)		;60ab   ; paso de la figura
	push af			;60ae
	ld b,a			;60af
	ld a,(hl)			;60b0
	dec a			;60b1
	sub b			;60b2
	ld b,a			;60b3
	pop af			;60b4
	inc hl			;60b5
	ld a,(hl)			;60b6
	inc hl			;60b7
	push af			;60b8
	ld a,(hl)			;60b9
	ld d,a			;60ba
	pop af			;60bb
	ld c,000h		;60bc
	inc b			;60be   ; solo mira si es 0
	dec b			;60bf
	jr z,pinta_horizonte_60CA		;60c0
pinta_horizonte_60C2:
	inc a			;60c2   ; dos casillas mas a la izquierda...
	inc a			;60c3
	dec d			;60c4   ; ...y dos mas a la derecha
	dec d			;60c5
	ld c,001h		;60c6
	djnz pinta_horizonte_60C2		;60c8   ; por cada paso
pinta_horizonte_60CA:
	push af			;60ca   ; se guarda
	push de			;60cb
	push af			;60cc
	push de			;60cd
	ld hl,0c852h		;60ce   ; centro del horizonte
	ld (hl),a			;60d1   ; a centro del horizonte
	inc hl			;60d2
	ld a,d			;60d3
	ld (hl),a			;60d4
	pop de			;60d5
	pop af			;60d6
	ld hl,0c856h		;60d7   ; centro del horizonte, derecha
	ld (hl),a			;60da   ; a centro del horizonte, derecha
	inc hl			;60db
	ld a,d			;60dc
	ld (hl),a			;60dd
	pop de			;60de
	pop af			;60df
	inc a			;60e0
	inc d			;60e1
	push af			;60e2
	push de			;60e3
	ld hl,0c868h		;60e4   ; centro del horizonte, abajo
	ld (hl),a			;60e7   ; a centro del horizonte, abajo
	inc hl			;60e8
	ld a,d			;60e9
	ld (hl),a			;60ea
	pop de			;60eb
	pop af			;60ec
	ld hl,0c86ch		;60ed   ; centro, abajo a la derecha
	ld (hl),a			;60f0   ; a centro, abajo a la derecha
	inc hl			;60f1
	ld a,d			;60f2
	ld (hl),a			;60f3
	ld a,(0c88fh)		;60f4   ; paso de la figura
	or a			;60f7   ; paso de la figura: 0?
	jr nz,pinta_horizonte_610C		;60f8
	ld a,080h		;60fa
	ld hl,0c853h		;60fc
	ld (hl),a			;60ff
	ld hl,0c856h		;6100   ; centro del horizonte, derecha
	ld (hl),a			;6103   ; a centro del horizonte, derecha
	ld hl,0c869h		;6104
	ld (hl),a			;6107
	ld hl,0c86ch		;6108   ; centro, abajo a la derecha
	ld (hl),a			;610b   ; a centro, abajo a la derecha
pinta_horizonte_610C:
	ret			;610c
horizonte_paso:		; Pasa a la figura A del horizonte
	ld b,a			;610d
	ld a,(0c88fh)		;610e   ; paso de la figura
	or a			;6111   ; paso de la figura: 0?
	jr nz,horizonte_paso_613E		;6112
	ld a,b			;6114
	push af			;6115
	dec a			;6116
	ld d,000h		;6117
	ld e,a			;6119
	sla e		;611a
	jr nc,horizonte_paso_611F		;611c
	inc d			;611e
horizonte_paso_611F:
	sla e		;611f
	jr nc,horizonte_paso_6124		;6121
	inc d			;6123
horizonte_paso_6124:
	ld hl,09e3eh		;6124   ; los cuatro juegos de figuras del horizonte
	add hl,de			;6127
	ld a,(hl)			;6128
	dec a			;6129
	ld (0c88fh),a		;612a   ; paso de la figura
	pop af			;612d
	or a			;612e
	jr nz,horizonte_paso_6139		;612f
	ld (0c88eh),a		;6131   ; que figura del horizonte
	ld (0c88fh),a		;6134   ; paso de la figura
	jr horizonte_paso		;6137
horizonte_paso_6139:
	dec a			;6139
	ld (0c88eh),a		;613a   ; que figura del horizonte
	ret			;613d
horizonte_paso_613E:
	dec a			;613e
	ld (0c88fh),a		;613f   ; paso de la figura
	ret			;6142
horizonte_izquierda:		; Una casilla hacia la izquierda
	push af			;6143   ; se guarda
	push bc			;6144
	push de			;6145
	ld a,(hl)			;6146
	dec hl			;6147
	ld c,a			;6148
	sub 080h		;6149
	call nz,horizonte_cambia		;614b   ; cambia de tamano en las casillas 2, 4 y 6
	ld a,c			;614e
	ld (hl),a			;614f
	inc hl			;6150
	inc hl			;6151
	pop de			;6152
	pop bc			;6153
	pop af			;6154
	ret			;6155
horizonte_derecha:		; Una hacia la derecha
	push af			;6156   ; se guarda
	push bc			;6157
	push de			;6158
	ld a,(hl)			;6159
	inc hl			;615a
	ld c,a			;615b
	sub 080h		;615c
	call nz,horizonte_cambia		;615e   ; cambia de tamano en las casillas 2, 4 y 6
	ld a,c			;6161
	ld (hl),a			;6162
	dec hl			;6163
	dec hl			;6164
	pop de			;6165
	pop bc			;6166
	pop af			;6167
	ret			;6168
horizonte_grande:		; Suma el tamano: las casillas grandes van dos juegos mas alla
	push hl			;6169   ; se guarda
	ld hl,09e3eh		;616a   ; los cuatro juegos de figuras del horizonte
	ld d,000h		;616d
	ld a,(0c88eh)		;616f   ; que figura del horizonte
	ld e,a			;6172
	sla e		;6173   ; x2
	sla e		;6175   ; x4
	add hl,de			;6177
	ld a,(hl)			;6178
	sla a		;6179
	add a,c			;617b
	ld c,a			;617c
	pop hl			;617d
	ret			;617e
horizonte_cambia:		; Cambia de tamano en las casillas 2, 4 y 6
	ld a,(0c88fh)		;617f   ; paso de la figura
	or a			;6182   ; paso de la figura: 0?
	jr nz,horizonte_cambia_61A0		;6183
	ld a,b			;6185
	cp 008h		;6186
	ret nc			;6188
	cp 006h		;6189
	jr c,horizonte_cambia_6191		;618b
	call horizonte_grande		;618d   ; suma el tamano
	ret			;6190
horizonte_cambia_6191:
	cp 004h		;6191
	jr c,horizonte_cambia_6199		;6193
	call horizonte_grande		;6195   ; suma el tamano
	ret			;6198
horizonte_cambia_6199:
	cp 002h		;6199
	jr c,horizonte_cambia_61A0		;619b
	call horizonte_grande		;619d   ; suma el tamano
horizonte_cambia_61A0:
	ret			;61a0
horizonte_todo:		; Las dos filas, cada mitad hacia su lado
	ld hl,0c84bh		;61a1
	ld b,002h		;61a4
horizonte_todo_61A6:
	push bc			;61a6   ; se guarda
	ld a,b			;61a7
	ld b,009h		;61a8   ; 9 veces
horizonte_todo_61AA:
	cp 002h		;61aa
	jr nz,horizonte_todo_61B3		;61ac
	call horizonte_izquierda		;61ae   ; una casilla hacia la izquierda
	jr horizonte_todo_61B6		;61b1
horizonte_todo_61B3:
	call horizonte_derecha		;61b3   ; una hacia la derecha
horizonte_todo_61B6:
	djnz horizonte_todo_61AA		;61b6   ; las 9
	pop bc			;61b8
	ld hl,0c85eh		;61b9
	djnz horizonte_todo_61A6		;61bc
	ld hl,0c874h		;61be
	ld b,002h		;61c1
horizonte_todo_61C3:
	push bc			;61c3   ; se guarda
	ld a,b			;61c4
	ld b,009h		;61c5   ; 9 veces
horizonte_todo_61C7:
	cp 002h		;61c7
	jr nz,horizonte_todo_61D0		;61c9
	call horizonte_derecha		;61cb   ; una hacia la derecha
	jr horizonte_todo_61D3		;61ce
horizonte_todo_61D0:
	call horizonte_izquierda		;61d0   ; una casilla hacia la izquierda
horizonte_todo_61D3:
	djnz horizonte_todo_61C7		;61d3   ; las 9
	pop bc			;61d5
	ld hl,0c861h		;61d6
	djnz horizonte_todo_61C3		;61d9
	ret			;61db

; ----------------------------------------------------------------------
; ===== EL JEFE =====
; ----------------------------------------------------------------------
jefe_entra:		; El jefe sube desde el horizonte, fila a fila; al acabar, su barra y su musica
	ld a,(0c89dh)		;61dc   ; entra el jefe
	push hl			;61df
	ld hl,0c89eh		;61e0   ; el jefe esta
	add a,(hl)			;61e3
	pop hl			;61e4
	cp 001h		;61e5   ; toca que entre?
	jp nz,jefe		;61e7   ; los movimientos del jefe y, cuando ha caido, el cielo otra vez
	ld a,(0c8a0h)		;61ea   ; lo que falta para otra fila
	dec a			;61ed
	ld (0c8a0h),a		;61ee   ; lo que falta para otra fila
	or a			;61f1   ; lo que falta para otra fila: 0?
	jp nz,jefe_entra_62AF		;61f2
	ld a,014h		;61f5   ; cada 20 vueltas
	ld (0c8a0h),a		;61f7   ; lo que falta para otra fila
	ld de,01920h		;61fa   ; nombres: fila 9, columna 0
	ld hl,01940h		;61fd   ; seis filas, una casilla arriba
	ld b,006h		;6200   ; 6 veces
jefe_entra_6202:
	push hl			;6202   ; se guarda
	push bc			;6203
	push de			;6204
	ld bc,00016h		;6205
	call copia_vram		;6208   ; BC bytes de la VRAM en HL a la VRAM en DE
	pop de			;620b
	pop bc			;620c
	pop hl			;620d
	push de			;620e
	ld de,00020h		;620f   ; una fila
	add hl,de			;6212   ; la fila siguiente
	pop de			;6213
	ex de,hl			;6214   ; la otra direccion
	push de			;6215   ; se guarda
	ld de,00020h		;6216   ; una fila
	add hl,de			;6219   ; la fila siguiente
	pop de			;621a
	ex de,hl			;621b
	djnz jefe_entra_6202		;621c   ; las 6
	ld a,(0c89fh)		;621e   ; fila del jefe, o cuenta
	push af			;6221
	ld b,016h		;6222
	call multiplica_signo		;6224   ; HL = A x B, con el signo de A
	ld de,09dbah		;6227   ; la fila que toca del jefe
	add hl,de			;622a
	ld de,019e0h		;622b   ; nombres: fila 15, columna 0
	ld bc,00016h		;622e
	push hl			;6231
	call 0005ch		;6232   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;6235
	pop af			;6236
	cp 004h		;6237   ; las dos ultimas filas, guardadas
	jr nz,jefe_entra_6241		;6239
	ld de,0c8a3h		;623b   ; jefe, fila de arriba del centro
	call guarda_fila		;623e   ; 22 casillas de HL a DE
jefe_entra_6241:
	cp 005h		;6241
	jr nz,jefe_entra_624B		;6243
	ld de,0c8b9h		;6245   ; jefe, fila de abajo
	call guarda_fila		;6248   ; 22 casillas de HL a DE
jefe_entra_624B:
	cp 006h		;624b
	jr nc,$+98		;624d
	inc a			;624f
	ld (0c89fh),a		;6250   ; fila del jefe, o cuenta
	cp 006h		;6253
	jr nz,$+90		;6255
	xor a			;6257
	ld (0c8a2h),a		;6258   ; (se pone a 0 y no se lee)
	ld a,030h		;625b
	ld (0c89fh),a		;625d   ; fila del jefe, o cuenta
	ld a,001h		;6260   ; ya esta
	ld (0c89eh),a		;6262   ; el jefe esta
	ld (0c8e7h),a		;6265   ; lo que falta para que suba la rafaga
	xor a			;6268
	ld (0c8dfh),a		;6269   ; por donde va el orden de los dibujos
	ld (0c8d8h),a		;626c   ; disparos acertados
	ld a,0ffh		;626f
	ld (0c8a0h),a		;6271   ; lo que falta para otra fila
	call jefe_sitio		;6274   ; el punto debil
	ld a,003h		;6277   ; la barra, llena
	ld (0c8eah),a		;6279   ; barra del jefe: lo pintado
	ld (0c8e8h),a		;627c   ; barra del jefe: paso
	ld a,004h		;627f
	ld (0c8e9h),a		;6281   ; barra del jefe: casilla
	call rotulo		;6284   ; "BOSS"

; ----------------------------------------------------------------------
; DATOS pegado_6287: detras del call: "/////lBOSS/"
;   0x6287..0x6292  (11 bytes)
DATA_pegado_6287:
	defb 001h,002h,00fh,017h,080h,06ch,042h,04fh,053h,053h,000h	; 6287  .....lBOSS.

; ======================================================================
; CODIGO 0x6292..0x62a0  (14 bytes)
; ======================================================================


	ld hl,00ad8h		;6292   ; formas: tercio 2, caracter 5B
	ld a,0ffh		;6295
	ld bc,00020h		;6297
	call 00056h		;629a   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	call caracteres_en		;629d   ; en la fila 15, columna 28

; ----------------------------------------------------------------------
; DATOS pegado_62a0: detras del call: "//[\]^/"
;   0x62a0..0x62a7  (7 bytes)
DATA_pegado_62a0:
	defb 00fh,01ch,05bh,05ch,05dh,05eh,000h	; 62a0

; ======================================================================
; CODIGO 0x62a7..0x646b  (452 bytes)
; ======================================================================


	call jefe_colores		;62a7   ; los colores comprimidos del jefe de esta fase, su fondo y su tabla de
	ld a,086h		;62aa   ; musica 0x86
	call suena		;62ac   ; pide el sonido A, salvo en la demostracion
jefe_entra_62AF:
	ret			;62af
jefe:		; Los movimientos del jefe y, cuando ha caido, el cielo otra vez
	ld a,(0c89eh)		;62b0   ; el jefe esta
	ld b,a			;62b3
	ld a,(0c8d0h)		;62b4   ; el jefe ha caido: vuelve el cielo
	add a,b			;62b7
	cp 001h		;62b8
	jr nz,jefe_62BF		;62ba
	call jefe_boca		;62bc   ; cada ocho vueltas, el dibujo siguiente del centro del jefe
jefe_62BF:
	ld a,(0c8d0h)		;62bf   ; el jefe ha caido: vuelve el cielo
	cp 001h		;62c2   ; el jefe ha caido: vuelve el cielo: es 0x01?
	jr nz,jefe_6309		;62c4
	ld hl,0dc10h		;62c6   ; el cielo en su sitio
	ld de,01920h		;62c9   ; nombres: fila 9, columna 0
	ld b,007h		;62cc   ; 7 veces
jefe_62CE:
	push hl			;62ce   ; se guarda
	push bc			;62cf
	push de			;62d0
	ld bc,00016h		;62d1
	call 0005ch		;62d4   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;62d7
	pop bc			;62d8
	pop hl			;62d9
	ex de,hl			;62da   ; la otra direccion
	push de			;62db   ; se guarda
	ld de,00020h		;62dc   ; una fila
	add hl,de			;62df   ; la fila siguiente
	pop de			;62e0
	ex de,hl			;62e1
	djnz jefe_62CE		;62e2   ; las 7
	xor a			;62e4
	ld (0c8d0h),a		;62e5   ; el jefe ha caido: vuelve el cielo
	ld (0c89eh),a		;62e8   ; el guion sigue
	ld (0c89dh),a		;62eb   ; entra el jefe
	ld (0c89fh),a		;62ee   ; fila del jefe, o cuenta
	ld (0c8e7h),a		;62f1   ; lo que falta para que suba la rafaga
	xor a			;62f4
	ld (0c89ah),a		;62f5   ; enemigos que hay
	ld (0c846h),a		;62f8   ; hay algun enemigo
	ld (0cc0fh),a		;62fb   ; enemigos derribados para el objeto
	ld (0c8f5h),a		;62fe   ; 1: ALART
	ld a,0c8h		;6301
	ld (0c847h),a		;6303   ; la distancia del mas cercano
	call sprites_fuera		;6306   ; los 32 sprites de las dos tablas
jefe_6309:
	ret			;6309
guarda_fila:		; 22 casillas de HL a DE
	push hl			;630a   ; se guarda
	push af			;630b
	ld b,016h		;630c   ; 22 veces
guarda_fila_630E:
	ld a,(hl)			;630e
	inc hl			;630f
	ex de,hl			;6310
	ld (hl),a			;6311
	inc hl			;6312
	ex de,hl			;6313
	djnz guarda_fila_630E		;6314   ; las 22
	pop af			;6316
	pop hl			;6317
	ret			;6318
jefe_boca:		; Cada ocho vueltas, el dibujo siguiente del centro del jefe
	ld a,(0c89fh)		;6319   ; fila del jefe, o cuenta
	dec a			;631c
	ld (0c89fh),a		;631d   ; fila del jefe, o cuenta
	or a			;6320   ; fila del jefe, o cuenta: 0?
	jp nz,jefe_boca_63AB		;6321
	ld a,001h		;6324
	ld (0c8e0h),a		;6326   ; la boca se mueve
	ld a,008h		;6329
	ld (0c89fh),a		;632b   ; fila del jefe, o cuenta
	push af			;632e
	push hl			;632f
jefe_boca_6330:
	ld hl,0b1c4h		;6330   ; los tres jefes
	ld a,(0c8a1h)		;6333   ; que jefe es
	ld b,000h		;6336
	ld c,a			;6338
	sla c		;6339
	add hl,bc			;633b
	ld a,(hl)			;633c   ; la palabra de (HL)
	inc hl			;633d
	ld h,(hl)			;633e
	ld l,a			;633f   ; en HL
	ld a,(0c8dfh)		;6340   ; por donde va el orden de los dibujos
	ld b,000h		;6343
	ld c,a			;6345
	add hl,bc			;6346
	ld a,(hl)			;6347
	cp 0ffh		;6348   ; vuelve a empezar
	jr nz,jefe_boca_6352		;634a
	xor a			;634c
	ld (0c8dfh),a		;634d   ; por donde va el orden de los dibujos
	jr jefe_boca_6330		;6350
jefe_boca_6352:
	ld (0c8deh),a		;6352   ; dibujo del centro del jefe
	pop hl			;6355
	ld de,0818ch		;6356   ; las cuatro casillas del centro del jefe en sus cuatro dibujos
	ld a,(0c8deh)		;6359   ; dibujo del centro del jefe
	ld h,000h		;635c
	ld l,a			;635e
	sla l		;635f
	sla l		;6361
	add hl,de			;6363
	ld d,h			;6364
	ld e,l			;6365
	pop af			;6366
	push de			;6367
	ld hl,0c8a3h		;6368   ; jefe, fila de arriba del centro
	push hl			;636b
	push de			;636c
	ld de,0000ah		;636d   ; las dos casillas de arriba
	add hl,de			;6370
	pop de			;6371
	ex de,hl			;6372
	ld a,(hl)			;6373
	inc hl			;6374
	ex de,hl			;6375
	ld (hl),a			;6376
	inc hl			;6377
	ex de,hl			;6378
	ld a,(hl)			;6379
	ex de,hl			;637a
	ld (hl),a			;637b
	pop hl			;637c
	ld de,019c0h		;637d   ; nombres: fila 14, columna 0
	ld bc,00016h		;6380
	call 0005ch		;6383   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;6386
	inc de			;6387
	inc de			;6388
	ld hl,0c8b9h		;6389   ; jefe, fila de abajo
	push hl			;638c
	push de			;638d
	ld de,0000ah		;638e   ; y las dos de abajo
	add hl,de			;6391
	pop de			;6392
	ex de,hl			;6393
	ld a,(hl)			;6394
	inc hl			;6395
	ex de,hl			;6396
	ld (hl),a			;6397
	inc hl			;6398
	ex de,hl			;6399
	ld a,(hl)			;639a
	ex de,hl			;639b
	ld (hl),a			;639c
	pop hl			;639d
	ld de,019e0h		;639e   ; nombres: fila 15, columna 0
	ld bc,00016h		;63a1
	call 0005ch		;63a4   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0c8dfh		;63a7   ; por donde va el orden de los dibujos
	inc (hl)			;63aa   ; por donde va el orden de los dibujos: uno mas
jefe_boca_63AB:
	ret			;63ab
jefe_sitio:		; El punto debil: altura 0x10, en el centro
	ld a,010h		;63ac
	ld (0c8d2h),a		;63ae   ; el punto debil: altura
	xor a			;63b1
	ld (0c8d1h),a		;63b2   ; el punto debil: lado
	ret			;63b5

; ----------------------------------------------------------------------
; ===== LOS DISPAROS CONTRA EL JEFE =====
; ----------------------------------------------------------------------
choca_jefe:		; Los disparos que llegan al fondo le quitan un punto, si aciertan en el centro con la boca abierta
	ld a,(0c900h)		;63b6   ; la nave estalla
	or a			;63b9   ; la nave estalla: 0?
	ret nz			;63ba
	ld a,(0c89eh)		;63bb   ; el jefe esta
	or a			;63be   ; el jefe esta: 0?
	ret z			;63bf
	ld a,(0c8dah)		;63c0   ; el jefe se deshace
	dec a			;63c3   ; el jefe se deshace: 1?
	ret z			;63c4
	ld a,(0c8d0h)		;63c5   ; el jefe ha caido: vuelve el cielo
	dec a			;63c8   ; el jefe ha caido: vuelve el cielo: 1?
	ret z			;63c9
	ld a,(0c8e0h)		;63ca   ; la boca se mueve
	dec a			;63cd   ; la boca se mueve: 1?
	ret nz			;63ce
	push hl			;63cf
	push de			;63d0
	ld hl,0cc25h		;63d1   ; las cinco fichas de los disparos
	ld a,(0c840h)		;63d4   ; alcance del arma que se dispara
	ld c,a			;63d7
	ld b,005h		;63d8   ; cinco disparos
choca_jefe_63DA:
	push hl			;63da   ; se guarda
	push de			;63db
	ld de,0000fh		;63dc   ; su alcance
	add hl,de			;63df
	pop de			;63e0
	ld a,(hl)			;63e1
	ld c,a			;63e2
	pop hl			;63e3
	push hl			;63e4
	ld a,(hl)			;63e5
	push de			;63e6
	ld de,00007h		;63e7
	add hl,de			;63ea
	pop de			;63eb
	push de			;63ec
	ld de,00009h		;63ed   ; ha llegado?
	add hl,de			;63f0
	pop de			;63f1
	ld a,(hl)			;63f2
	cp 001h		;63f3   ; ha llegado al fondo?
	jr nz,choca_jefe_63FF		;63f5
	ld (hl),000h		;63f7   ; cuenta una sola vez
	ld a,(0c8deh)		;63f9   ; el primer dibujo es el de la boca abierta
	or a			;63fc   ; dibujo del centro del jefe: 0?
	jr z,choca_jefe_640A		;63fd
choca_jefe_63FF:
	pop hl			;63ff
	ld de,00011h		;6400   ; 17 bytes por ficha
	add hl,de			;6403   ; la ficha siguiente
	djnz choca_jefe_63DA		;6404
	or a			;6406
choca_jefe_6407:
	pop de			;6407
	pop hl			;6408
	ret			;6409
choca_jefe_640A:
	push de			;640a   ; se guarda
	ld de,0000bh		;640b
	or a			;640e
	sbc hl,de		;640f
	pop de			;6411
	ld a,(0c8d1h)		;6412   ; el punto debil: lado
	sub (hl)			;6415
	jr nc,choca_jefe_641A		;6416
	neg		;6418   ; sin signo
choca_jefe_641A:
	cp 011h		;641a   ; a menos de 0x11 del centro
	jr nc,choca_jefe_63FF		;641c
	ld a,(0c8fdh)		;641e   ; vuelta
	cp 001h		;6421   ; vuelta: es 0x01?
	jr nz,choca_jefe_6427		;6423
	ld b,001h		;6425   ; en la primera vuelta cuenta uno de cada dos
choca_jefe_6427:
	cp 002h		;6427
	jr nz,choca_jefe_642D		;6429
	ld b,003h		;642b   ; en la segunda, uno de cada cuatro
choca_jefe_642D:
	cp 003h		;642d
	jr c,choca_jefe_6433		;642f
	ld b,007h		;6431   ; desde la tercera, uno de cada ocho
choca_jefe_6433:
	ld a,(0c8f7h)		;6433   ; arma del boton A
	cp 006h		;6436   ; arma del boton A: es 0x06?
	jr z,choca_jefe_6444		;6438
	ld a,(0c8d8h)		;643a   ; disparos acertados
	inc a			;643d
	and b			;643e
	ld (0c8d8h),a		;643f   ; disparos acertados
	jr choca_jefe_6445		;6442
choca_jefe_6444:
	xor a			;6444
choca_jefe_6445:
	or a			;6445
	jr nz,$+44		;6446
	call jefe_baja		;6448   ; un punto menos
	call pinta_barra_jefe		;644b   ; la barra del jefe
	ld a,(0c8e9h)		;644e   ; barra del jefe: casilla
	cp 001h		;6451   ; barra del jefe: casilla: llega a 0x01?
	jr c,choca_jefe_6458		;6453
	call jefe_pinta		;6455   ; cambia de color con cada cuarto
choca_jefe_6458:
	ld a,(0c8e9h)		;6458   ; barra del jefe: casilla
	or a			;645b   ; barra del jefe: casilla: 0?
	jr nz,choca_jefe_6468		;645c
	ld a,(0c8e8h)		;645e   ; barra del jefe: paso
	cp 003h		;6461   ; barra del jefe: paso: es 0x03?
	jr nz,choca_jefe_6468		;6463
	call jefe_repinta		;6465   ; y al final, otra vez
choca_jefe_6468:
	call caracteres_en		;6468   ; en la fila 15, columna 28

; ----------------------------------------------------------------------
; DATOS pegado_646b: detras del call: "//[\]^/"
;   0x646b..0x6472  (7 bytes)
DATA_pegado_646b:
	defb 00fh,01ch,05bh,05ch,05dh,05eh,000h	; 646b

; ======================================================================
; CODIGO 0x6472..0x6a5f  (1517 bytes)
; ======================================================================


choca_jefe_6472:
	ld a,(0c8e9h)		;6472   ; barra del jefe: casilla
	or a			;6475   ; barra del jefe: casilla: 0?
	jr nz,choca_jefe_64BA		;6476
	ld a,(0c8e8h)		;6478   ; se ha quedado sin puntos?
	or a			;647b   ; barra del jefe: paso: 0?
	jr nz,choca_jefe_64BA		;647c
	pop hl			;647e
	ld a,001h		;647f
	ld (0c8dah),a		;6481   ; a estallar
	ld (0c8dbh),a		;6484   ; lo que falta para otra mascara
	dec a			;6487
	ld (0c8d9h),a		;6488   ; mascara que toca
	ld (0c8e0h),a		;648b   ; la boca se mueve
	call objetos_fuera		;648e   ; sin objetos
	call borra_objetos		;6491   ; las fichas de los enemigos, el objeto y los disparos, a cero
	ld hl,02610h		;6494   ; colores: tercio 1, caracter C2
	ld a,(0c88dh)		;6497   ; color del cielo
	ld bc,001e8h		;649a
	call 00056h		;649d   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,02e10h		;64a0   ; colores: tercio 2, caracter C2
	ld a,(0c88dh)		;64a3   ; color del cielo
	ld bc,001e8h		;64a6
	call 00056h		;64a9   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,00ad8h		;64ac   ; formas: tercio 2, caracter 5B
	ld a,000h		;64af
	ld bc,00020h		;64b1
	call 00056h		;64b4   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	jp choca_jefe_6407		;64b7
choca_jefe_64BA:
	jp choca_jefe_63FF		;64ba
jefe_estalla:		; El jefe se deshace: cada 30 vueltas se borran mas puntos de su dibujo
	ld a,(0c8dah)		;64bd   ; el jefe se deshace
	dec a			;64c0   ; el jefe se deshace: 1?
	or a			;64c1   ; el jefe se deshace: 0?
	jr nz,jefe_estalla_64F6		;64c2
	ld a,(0c8dbh)		;64c4   ; lo que falta para otra mascara
	dec a			;64c7
	ld (0c8dbh),a		;64c8   ; lo que falta para otra mascara
	or a			;64cb   ; lo que falta para otra mascara: 0?
	jr nz,jefe_estalla_64F6		;64cc
	ld a,01eh		;64ce
	ld (0c8dbh),a		;64d0   ; lo que falta para otra mascara
	ld hl,0ada0h		;64d3   ; las mascaras
	ld b,000h		;64d6
	ld a,(0c8d9h)		;64d8   ; mascara que toca
	sla a		;64db
	ld c,a			;64dd
	add hl,bc			;64de
	ld a,(hl)			;64df
	inc hl			;64e0
	ld b,a			;64e1
	ld a,(hl)			;64e2
	ld c,a			;64e3
	or b			;64e4
	or a			;64e5
	jr nz,jefe_estalla_64EB		;64e6
	ld (0c8dah),a		;64e8   ; el jefe se deshace
jefe_estalla_64EB:
	ld a,c			;64eb
	call jefe_mascara		;64ec   ; el dibujo del jefe, con las mascaras B y C
	ld a,(0c8d9h)		;64ef   ; mascara que toca
	inc a			;64f2
	ld (0c8d9h),a		;64f3   ; mascara que toca
jefe_estalla_64F6:
	ret			;64f6
jefe_dispara:		; Cada cierto rato, menos cuanto mas avanza la partida, un disparo o un enemigo
	ld a,(0c89dh)		;64f7   ; entra el jefe
	dec a			;64fa   ; entra el jefe: 1?
	ret nz			;64fb
	ld a,(0c89eh)		;64fc   ; el jefe esta
	or a			;64ff   ; el jefe esta: 0?
	ret z			;6500
	ld a,(0c8dah)		;6501   ; el jefe se deshace
	dec a			;6504   ; el jefe se deshace: 1?
	ret z			;6505
	ld a,(0c8d0h)		;6506   ; el jefe ha caido: vuelve el cielo
	dec a			;6509   ; el jefe ha caido: vuelve el cielo: 1?
	ret z			;650a
	ld a,(0c8d4h)		;650b   ; lo que falta para que dispare
	dec a			;650e
	ld (0c8d4h),a		;650f   ; lo que falta para que dispare
	or a			;6512   ; lo que falta para que dispare: 0?
	jr nz,jefe_dispara_654D		;6513
	ld hl,0c8fbh		;6515   ; fase, 0 a 5
	ld a,005h		;6518   ; de 5 en 5 fases
	sub (hl)			;651a
	sla a		;651b   ; x2
	sla a		;651d   ; x4
	add a,014h		;651f
	ld (0c8d4h),a		;6521   ; lo que falta para que dispare
	ld a,(0c8d5h)		;6524   ; desde donde dispara, 0 a 3
	inc a			;6527
	cp 004h		;6528   ; desde donde dispara, 0 a 3: llega a 0x04?
	jr c,jefe_dispara_652D		;652a
	xor a			;652c
jefe_dispara_652D:
	ld (0c8d5h),a		;652d   ; desde donde dispara, 0 a 3
	ld a,(0c8a1h)		;6530   ; que jefe es
	or a			;6533   ; que jefe es: 0?
	jr nz,jefe_dispara_653A		;6534
	ld c,018h		;6536
	ld b,00ch		;6538
jefe_dispara_653A:
	cp 001h		;653a
	jr nz,jefe_dispara_6542		;653c
	ld c,018h		;653e
	ld b,00ch		;6540
jefe_dispara_6542:
	cp 002h		;6542
	jr nz,jefe_dispara_654A		;6544
	ld c,016h		;6546
	ld b,00ch		;6548
jefe_dispara_654A:
	jp enemigo_del_jefe		;654a   ; el tipo C, de color B, desde el jefe y en uno de sus cuatro sitios
jefe_dispara_654D:
	cp 00ah		;654d
	jr nz,jefe_dispara_657A		;654f
	ld a,(0c8d5h)		;6551   ; desde donde dispara, 0 a 3
	inc a			;6554
	cp 004h		;6555   ; desde donde dispara, 0 a 3: llega a 0x04?
	jr c,jefe_dispara_655A		;6557
	xor a			;6559
jefe_dispara_655A:
	ld (0c8d5h),a		;655a   ; desde donde dispara, 0 a 3
	ld a,(0c8a1h)		;655d   ; que jefe es
	or a			;6560   ; que jefe es: 0?
	jr nz,jefe_dispara_6567		;6561
	ld c,018h		;6563
	ld b,00fh		;6565
jefe_dispara_6567:
	cp 001h		;6567
	jr nz,jefe_dispara_656F		;6569
	ld c,014h		;656b
	ld b,00fh		;656d
jefe_dispara_656F:
	cp 002h		;656f
	jr nz,jefe_dispara_6577		;6571
	ld c,00ch		;6573
	ld b,00fh		;6575
jefe_dispara_6577:
	jp enemigo_del_jefe		;6577   ; el tipo C, de color B, desde el jefe y en uno de sus cuatro sitios
jefe_dispara_657A:
	ret			;657a
jefe_mascara:		; El dibujo del jefe, con las mascaras B y C
	push af			;657b   ; se guarda
	ld a,b			;657c
	ld (0c8d7h),a		;657d   ; mascara de los pares
	pop af			;6580
	ld c,a			;6581
	or a			;6582
	jr nz,jefe_mascara_658A		;6583
	ld a,001h		;6585
	ld (0c8d0h),a		;6587   ; el jefe ha caido: vuelve el cielo
jefe_mascara_658A:
	ld hl,08186h		;658a   ; los dibujos comprimidos de los tres jefes
	ld a,(0c8a1h)		;658d   ; que jefe es
	ld b,000h		;6590
	ld c,a			;6592
	sla c		;6593
	add hl,bc			;6595
	ld a,(hl)			;6596   ; la palabra de (HL)
	inc hl			;6597
	ld h,(hl)			;6598
	ld l,a			;6599   ; en HL
	ld hl,0d398h		;659a   ; el dibujo entero
	ld de,0ca1ah		;659d   ; el jefe con la mascara
	ld b,03dh		;65a0   ; 61 casillas
jefe_mascara_65A2:
	push bc			;65a2   ; se guarda
	ld b,004h		;65a3
jefe_mascara_65A5:
	push bc			;65a5   ; se guarda
	ld a,(hl)			;65a6   ; el jefe descomprimido
	inc hl			;65a7
	and c			;65a8
	ex de,hl			;65a9
	ld (hl),a			;65aa
	inc hl			;65ab
	ex de,hl			;65ac
	ld a,(0c8d7h)		;65ad   ; mascara de los pares
	ld b,a			;65b0
	ld a,(hl)			;65b1
	inc hl			;65b2
	and b			;65b3
	ex de,hl			;65b4
	ld (hl),a			;65b5
	inc hl			;65b6
	ex de,hl			;65b7
	pop bc			;65b8
	djnz jefe_mascara_65A5		;65b9
	pop bc			;65bb
	djnz jefe_mascara_65A2		;65bc
	ld hl,0ca1ah		;65be   ; el jefe con la mascara
	call sube_jefe		;65c1   ; las formas del jefe, en los dos primeros tercios
	ret			;65c4
jefe_dibujo:		; El dibujo del jefe de esta fase, descomprimido y a la VRAM
	push hl			;65c5   ; se guarda
	push de			;65c6
	push bc			;65c7
	ld a,(0c8a1h)		;65c8   ; que jefe es
	sla a		;65cb
	ld b,000h		;65cd
	ld c,a			;65cf
	ld hl,08186h		;65d0   ; los dibujos comprimidos de los tres jefes
	add hl,bc			;65d3
	ld a,(hl)			;65d4   ; la palabra de (HL)
	inc hl			;65d5
	ld h,(hl)			;65d6
	ld l,a			;65d7   ; en HL
	ld de,0d398h		;65d8   ; el jefe descomprimido
	call descomprime		;65db   ; de HL a DE
	ld hl,0d398h		;65de   ; el jefe descomprimido
	call sube_jefe		;65e1   ; las formas del jefe, en los dos primeros tercios
	pop bc			;65e4
	pop de			;65e5
	pop hl			;65e6
	ret			;65e7

; ----------------------------------------------------------------------
; ===== LOS OBJETOS QUE CAEN =====
; ----------------------------------------------------------------------
objeto:		; Mueve el objeto y lo pinta
	ld hl,0cc14h		;65e8   ; la ficha del objeto
	push hl			;65eb
	push af			;65ec
	ld de,0cd02h		;65ed   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;65f0   ; 17 bytes por ficha
	ldir		;65f3   ; copiado
	pop af			;65f5
	call mueve_objeto		;65f6   ; se acerca de cuatro en cuatro y se mira si la nave lo coge
	pop de			;65f9
	ld hl,0cd02h		;65fa   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;65fd   ; 17 bytes por ficha
	ldir		;6600   ; copiado
	call pinta_objeto_caido		;6602   ; el objeto que cae y su sombra
	ret			;6605
crea_objeto:		; Un objeto en 0xC8ED, donde esta la nave, y al fondo
	ld a,(0c8eeh)		;6606   ; donde sale: lado
	ld d,a			;6609
	ld a,(0c8efh)		;660a   ; donde sale: altura
	ld e,a			;660d
	ld hl,0cc14h		;660e   ; la ficha del objeto
	ld a,(hl)			;6611   ; la ficha del objeto
	or a			;6612   ; la ficha del objeto: 0?
	ret nz			;6613
	ld a,(0c8edh)		;6614   ; objeto que sale
	ld (hl),a			;6617   ; a la ficha del objeto
	inc hl			;6618
	ld (hl),000h		;6619
	inc hl			;661b
	ld (hl),e			;661c
	inc hl			;661d
	inc hl			;661e
	inc hl			;661f
	ld (hl),d			;6620
	inc hl			;6621
	inc hl			;6622
	ld (hl),0ffh		;6623
	inc hl			;6625
	ld a,06ch		;6626
	ld c,a			;6628
	ld (hl),a			;6629
	inc hl			;662a
	ld (hl),009h		;662b
	inc hl			;662d
	ld (hl),080h		;662e
	inc hl			;6630
	ld (hl),001h		;6631
	inc hl			;6633
	ld (hl),001h		;6634
	inc hl			;6636
	ld (hl),000h		;6637
	inc hl			;6639
	ld (hl),000h		;663a
	inc hl			;663c
	ld (hl),000h		;663d
	inc hl			;663f
	ld (hl),000h		;6640
	ld a,(0c8edh)		;6642   ; objeto que sale
	dec a			;6645
	ld h,000h		;6646
	ld l,a			;6648
	add hl,hl			;6649
	ld de,0817ch		;664a   ; las fichas de los cinco objetos que caen
	add hl,de			;664d
	ld a,(hl)			;664e   ; la palabra de (HL)
	inc hl			;664f
	ld h,(hl)			;6650
	ld l,a			;6651   ; en HL
	ld a,(hl)			;6652
	inc hl			;6653
	ld e,a			;6654
	ld a,(hl)			;6655
	inc hl			;6656
	ld d,a			;6657
	inc hl			;6658
	inc hl			;6659
	ld a,(hl)			;665a
	ld h,d			;665b
	ld l,e			;665c
	call sube_figura		;665d   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
	ret			;6660
mueve_objeto:		; Se acerca de cuatro en cuatro y se mira si la nave lo coge
	ld a,(0cd02h)		;6661   ; ficha: tipo; 0xFF, estalla
	or a			;6664   ; ficha: tipo; 0xFF, estalla: 0?
	ret z			;6665
	cp 0ffh		;6666   ; ficha: tipo; 0xFF, estalla: es 0xFF?
	jp z,coge_objeto		;6668   ; 1 DEAD, 2 SPEED, 3 WEAPON, 4 SHIELD y 5 una vida
	ld a,(0cd0dh)		;666b   ; ficha: cuenta de la velocidad
	push hl			;666e
	ld hl,0cd0ch		;666f   ; ficha: velocidad
	sub (hl)			;6672
	pop hl			;6673
	ld (0cd0dh),a		;6674   ; ficha: cuenta de la velocidad
	jp nc,mueve_objeto_6707		;6677
	ld a,(0cd02h)		;667a   ; ficha: tipo; 0xFF, estalla
	dec a			;667d
	ld h,000h		;667e
	ld l,a			;6680
	add hl,hl			;6681
	ld de,0817ch		;6682   ; las fichas de los cinco objetos que caen
	add hl,de			;6685
	push hl			;6686
	ld a,(0cd12h)		;6687   ; ficha: dibujo de antes
	ld (0c89ch),a		;668a   ; dibujo de antes
	ld a,(0cd09h)		;668d   ; ficha: distancia
	dec a			;6690   ; ficha: distancia: 1?
	jr z,mueve_objeto_6694		;6691
	dec a			;6693   ; ficha: distancia: 1?
mueve_objeto_6694:
	jr z,mueve_objeto_6697		;6694
	dec a			;6696
mueve_objeto_6697:
	jr z,mueve_objeto_669A		;6697
	dec a			;6699
mueve_objeto_669A:
	ld (0cd09h),a		;669a   ; ficha: distancia
	pop hl			;669d
	ld a,(hl)			;669e   ; la palabra de (HL)
	inc hl			;669f
	ld h,(hl)			;66a0
	ld l,a			;66a1   ; en HL
	ld de,0cd97h		;66a2   ; los objetos descomprimidos
	ld a,(hl)			;66a5
	inc hl			;66a6
	ld (0c834h),a		;66a7   ; puntos del enemigo
	ld a,(hl)			;66aa
	inc hl			;66ab
	ld (0cd0bh),a		;66ac   ; ficha: color
	ld h,d			;66af
	ld l,e			;66b0
	call tamano		;66b1   ; A = que tamano de dibujo toca, por la distancia
	ld b,a			;66b4
	ld a,(0cd0fh)		;66b5   ; ficha: tamano
	sub b			;66b8
	jr z,mueve_objeto_66C8		;66b9
	ld a,06ch		;66bb
	ld (0cd0ah),a		;66bd   ; ficha: forma del sprite
	ld c,a			;66c0
	ld a,b			;66c1
	ld (0cd0fh),a		;66c2   ; ficha: tamano
	call sube_figura		;66c5   ; los 32 bytes de la postura A del dibujo HL, a la forma de sprite C
mueve_objeto_66C8:
	call proyecta		;66c8   ; de altura, lado y distancia a la pantalla
	ld a,(0cd08h)		;66cb   ; ficha: columna
	cp 0b0h		;66ce   ; ficha: columna: llega a 0xB0?
	jr c,mueve_objeto_66D7		;66d0
	call quita_objeto		;66d2   ; la ficha, libre
	jr mueve_objeto_670E		;66d5
mueve_objeto_66D7:
	cp 004h		;66d7
	jr nc,mueve_objeto_66E0		;66d9
	call quita_objeto		;66db   ; la ficha, libre
	jr mueve_objeto_670E		;66de
mueve_objeto_66E0:
	ld a,(0cd05h)		;66e0   ; ficha: linea
	cp 0c0h		;66e3   ; ficha: linea: llega a 0xC0?
	jr c,mueve_objeto_66F0		;66e5
	cp 0efh		;66e7   ; ficha: linea: llega a 0xEF?
	jr nc,mueve_objeto_66F0		;66e9
	call quita_objeto		;66eb   ; la ficha, libre
	jr mueve_objeto_670E		;66ee
mueve_objeto_66F0:
	call choca_objeto		;66f0   ; la nave lo coge?
	jr nc,mueve_objeto_6707		;66f3
	ld a,001h		;66f5
	ld (0cd0dh),a		;66f7   ; ficha: cuenta de la velocidad
	dec a			;66fa
	ld (0cd03h),a		;66fb   ; ficha: cuadro
	dec a			;66fe
	ld (0cd02h),a		;66ff   ; ficha: tipo; 0xFF, estalla
	call objeto_cogido		;6702   ; suena
	jr mueve_objeto_6707		;6705
mueve_objeto_6707:
	ld a,(0cd09h)		;6707   ; ficha: distancia
	or a			;670a   ; ficha: distancia: 0?
	call z,quita_objeto		;670b   ; la ficha, libre
mueve_objeto_670E:
	call aviso_objeto		;670e   ; "ITEM" y su nombre si el objeto pasa cerca, o se borran
	ret			;6711
sale_objeto:		; Con quince enemigos derribados sale un objeto. Cual es depende de la vuelta en que se este
	ld a,(0c8ffh)		;6712   ; la nave ha caido
	or a			;6715   ; la nave ha caido: 0?
	jr nz,sale_objeto_6739		;6716
	ld a,(0cc0fh)		;6718   ; enemigos derribados para el objeto
	cp 00fh		;671b   ; quince
	jr c,sale_objeto_6739		;671d
	xor a			;671f
	ld (0cc0fh),a		;6720   ; enemigos derribados para el objeto
	ld a,(0c800h)		;6723   ; vuelta, de 0 a 4: decide que objeto sale
	inc a			;6726   ; del 1 al 5
	ld (0c8edh),a		;6727   ; objeto que sale
	ld a,(0cc03h)		;672a   ; nave: lado
	ld (0c8eeh),a		;672d   ; donde sale: lado
	ld a,(0cc02h)		;6730   ; nave: altura
	ld (0c8efh),a		;6733   ; donde sale: altura
	call crea_objeto		;6736   ; un objeto en 0xC8ED, donde esta la nave, y al fondo
sale_objeto_6739:
	ret			;6739
coge_objeto:		; 1 DEAD, 2 SPEED, 3 WEAPON, 4 SHIELD y 5 una vida
	ld a,(0c8edh)		;673a   ; objeto que sale
	cp 001h		;673d   ; objeto que sale: es 0x01?
	jr nz,coge_objeto_6746		;673f
	call mata_todos		;6741   ; estallan todos
	jr quita_objeto		;6744
coge_objeto_6746:
	cp 002h		;6746
	jr nz,coge_objeto_6757		;6748
	ld hl,0cc06h		;674a   ; velocidad de la nave
	inc (hl)			;674d   ; mas velocidad, hasta 5
	ld a,(hl)			;674e   ; velocidad de la nave
	cp 006h		;674f   ; velocidad de la nave: llega a 0x06?
	jr c,coge_objeto_6755		;6751
	ld (hl),005h		;6753
coge_objeto_6755:
	jr quita_objeto		;6755
coge_objeto_6757:
	cp 003h		;6757
	jr nz,coge_objeto_6768		;6759
	ld hl,0c838h		;675b   ; nivel de armas
	inc (hl)			;675e   ; mas armas, hasta 5
	ld a,(hl)			;675f   ; nivel de armas
	cp 006h		;6760   ; nivel de armas: llega a 0x06?
	jr c,coge_objeto_6766		;6762
	ld (hl),005h		;6764
coge_objeto_6766:
	jr quita_objeto		;6766
coge_objeto_6768:
	cp 004h		;6768
	jr nz,coge_objeto_6771		;676a
	ld (0c884h),a		;676c   ; cuatro puntos de escudo
	jr quita_objeto		;676f
coge_objeto_6771:
	cp 005h		;6771
	jr nz,quita_objeto		;6773
	call vida_mas		;6775   ; una vida
quita_objeto:		; La ficha, libre
	xor a			;6778
	ld (0cd02h),a		;6779   ; ficha: tipo; 0xFF, estalla
	ret			;677c
objeto_cogido:		; La nave cambia de color y suena
	ld a,001h		;677d
	ld (0c8f1h),a		;677f   ; la nave ha cogido algo
	ld a,00ah		;6782
	ld (0c8f2h),a		;6784   ; vueltas con otro color
	ld a,001h		;6787
	call suena		;6789   ; pide el sonido A, salvo en la demostracion
	ret			;678c
mata_todos:		; DEAD: los ocho enemigos estallan, y dan sus puntos
	xor a			;678d
	ld (0c89ah),a		;678e   ; enemigos que hay
	ld (0c8f5h),a		;6791   ; 1: ALART
	ld (0c846h),a		;6794   ; hay algun enemigo
	ld (0cc0fh),a		;6797   ; enemigos derribados para el objeto
	ld hl,0cc7ah		;679a   ; las ocho fichas de los enemigos
	ld b,008h		;679d   ; 8 veces
mata_todos_679F:
	push bc			;679f   ; se guarda
	push hl			;67a0
	push hl			;67a1
	ld a,008h		;67a2
	sub b			;67a4
	push af			;67a5
	ld de,0cd02h		;67a6   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;67a9   ; 17 bytes por ficha
	ldir		;67ac   ; copiado
	pop af			;67ae
	ld a,(0cd02h)		;67af   ; ficha: tipo; 0xFF, estalla
	or a			;67b2   ; ficha: tipo; 0xFF, estalla: 0?
	jr z,mata_todos_67CA		;67b3
	call da_puntos		;67b5   ; suma los puntos del enemigo
	ld a,003h		;67b8
	call suena		;67ba   ; pide el sonido A, salvo en la demostracion
	ld a,001h		;67bd
	ld (0cd0dh),a		;67bf   ; ficha: cuenta de la velocidad
	dec a			;67c2
	ld (0cd03h),a		;67c3   ; ficha: cuadro
	dec a			;67c6
	ld (0cd02h),a		;67c7   ; ficha: tipo; 0xFF, estalla
mata_todos_67CA:
	pop de			;67ca
	ld hl,0cd02h		;67cb   ; ficha: tipo; 0xFF, estalla
	ld bc,00011h		;67ce   ; 17 bytes por ficha
	ldir		;67d1   ; copiado
	pop hl			;67d3
	ld bc,00011h		;67d4   ; 17 bytes por ficha
	add hl,bc			;67d7   ; la ficha siguiente
	pop bc			;67d8
	djnz mata_todos_679F		;67d9   ; las 8
	ret			;67db

; ----------------------------------------------------------------------
; ===== EL GUION DE LA FASE =====
; ----------------------------------------------------------------------
guion:		; Un paso del guion: 1-4 un enemigo, 5 en adelante mover el horizonte, 0xFE n v repetirlo, 0xFF el jefe y 0 la fase siguiente
	ld a,(0c8ffh)		;67dc   ; la nave ha caido
	or a			;67df   ; la nave ha caido: 0?
	jp nz,guion_68D7		;67e0
	ld a,(0c89dh)		;67e3   ; entra el jefe
	dec a			;67e6   ; entra el jefe: 1?
	ret z			;67e7
	ld hl,0c896h		;67e8   ; 1: toca un paso del guion
	ld a,(hl)			;67eb   ; toca?
	dec a			;67ec   ; 1: toca un paso del guion: 1?
	jp nz,guion_68D7		;67ed
	ld (hl),000h		;67f0
	ld a,(0c892h)		;67f2   ; repitiendo el horizonte
	cp 001h		;67f5   ; repitiendo el horizonte?
	jr nz,guion_680F		;67f7
	ld hl,0c893h		;67f9   ; veces que faltan
	dec (hl)			;67fc   ; veces que faltan: uno menos
	ld a,(hl)			;67fd   ; veces que faltan
	or a			;67fe   ; veces que faltan: 0?
	jr nz,guion_6804		;67ff
	ld (0c892h),a		;6801   ; repitiendo el horizonte
guion_6804:
	ld a,(0c894h)		;6804   ; que se repite
	sub 005h		;6807
	push de			;6809
	call mueve_horizonte		;680a   ; un paso de las figuras del horizonte, que se abren hacia los lados
	pop de			;680d
	ret			;680e
guion_680F:
	ld hl,0c890h		;680f   ; por donde va
	ld a,(hl)			;6812   ; por donde va el guion
	inc hl			;6813
	ld e,a			;6814
	ld a,(hl)			;6815
	ld d,a			;6816
	ld hl,0c839h		;6817   ; el principio de la fase
	ld a,(hl)			;681a   ; el guion de la fase
	inc hl			;681b
	ld h,(hl)			;681c
	ld l,a			;681d   ; en HL
	add hl,de			;681e
	ld a,(hl)			;681f   ; el byte
	call fin_de_fase		;6820   ; con un 0 pasa a la fase siguiente
	cp 0ffh		;6823   ; 0xFF: el jefe
	jr nz,guion_683D		;6825
	ld a,(0c89dh)		;6827   ; entra el jefe
	or a			;682a   ; entra el jefe: 0?
	jr nz,guion_6833		;682b
	inc hl			;682d
	ld a,(hl)			;682e
	inc de			;682f
	ld (0c8a1h),a		;6830   ; cual es
guion_6833:
	ld a,001h		;6833
	ld (0c89dh),a		;6835   ; entra el jefe
	call jefe_dibujo		;6838   ; el dibujo del jefe de esta fase, descomprimido y a la VRAM
	jr guion_68BC		;683b
guion_683D:
	cp 0feh		;683d   ; 0xFE: repite
	jr nz,guion_6856		;683f
	ld a,001h		;6841
	ld (0c892h),a		;6843   ; repitiendo el horizonte
	inc hl			;6846
	inc de			;6847
	ld a,(hl)			;6848
	inc hl			;6849
	inc de			;684a
	dec a			;684b
	ld (0c893h),a		;684c   ; veces que faltan
	ld a,(hl)			;684f
	inc hl			;6850
	ld (0c894h),a		;6851   ; que se repite
	jr guion_68BC		;6854
guion_6856:
	cp 005h		;6856   ; un enemigo: cuatro bytes
	jr nc,guion_68B5		;6858
	dec a			;685a
	ld (0c903h),a		;685b   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	push hl			;685e
	inc de			;685f
	inc de			;6860
	inc de			;6861
	inc de			;6862
	ld hl,0c890h		;6863   ; pasa al siguiente
	ld a,e			;6866
	ld (hl),a			;6867   ; a por donde va el guion
	inc hl			;6868
	ld a,d			;6869
	ld (hl),a			;686a
	pop hl			;686b
	push de			;686c
	call enemigo_del_guion		;686d   ; y mira ya el que viene
	pop de			;6870
	ld hl,0c890h		;6871   ; por donde va el guion
	ld a,(hl)			;6874   ; por donde va el guion
	inc hl			;6875
	ld e,a			;6876
	ld a,(hl)			;6877
	ld d,a			;6878
	ld hl,0c839h		;6879   ; el guion de la fase
	ld a,(hl)			;687c   ; el guion de la fase
	inc hl			;687d
	ld h,(hl)			;687e
	ld l,a			;687f   ; en HL
	add hl,de			;6880
	ld a,(hl)			;6881
	call fin_de_fase		;6882   ; con un 0 pasa a la fase siguiente
	cp 0ffh		;6885
	jr nz,guion_689C		;6887
	ld a,(0c89dh)		;6889   ; entra el jefe
	or a			;688c   ; entra el jefe: 0?
	jr nz,guion_6895		;688d
	inc hl			;688f
	ld a,(hl)			;6890
	inc de			;6891
	ld (0c8a1h),a		;6892   ; que jefe es
guion_6895:
	ld a,001h		;6895
	ld (0c89dh),a		;6897   ; entra el jefe
	jr guion_68BC		;689a
guion_689C:
	cp 0feh		;689c
	jr nz,guion_68B5		;689e
	ld a,001h		;68a0
	ld (0c892h),a		;68a2   ; repitiendo el horizonte
	inc hl			;68a5
	inc de			;68a6
	ld a,(hl)			;68a7
	inc hl			;68a8
	inc de			;68a9
	dec a			;68aa
	ld (0c893h),a		;68ab   ; veces que faltan
	ld a,(hl)			;68ae
	inc hl			;68af
	ld (0c894h),a		;68b0   ; que se repite
	jr guion_68BC		;68b3
guion_68B5:
	sub 005h		;68b5
	push de			;68b7
	call mueve_horizonte		;68b8   ; un paso de las figuras del horizonte, que se abren hacia los lados
	pop de			;68bb
guion_68BC:
	inc de			;68bc
	ld hl,0c890h		;68bd   ; por donde va el guion
	ld a,e			;68c0
	ld (hl),a			;68c1   ; a por donde va el guion
	inc hl			;68c2
	ld a,d			;68c3
	ld (hl),a			;68c4
	ld a,(0c89dh)		;68c5   ; entra el jefe
	dec a			;68c8   ; entra el jefe: 1?
	jr nz,guion_68D7		;68c9
	ld a,(0c885h)		;68cb   ; hay rotulo de fase
	dec a			;68ce   ; hay rotulo de fase: 1?
	jr nz,guion_68D7		;68cf
	ld (0c886h),a		;68d1   ; lo que le queda al rotulo
	call borra_rotulo_fase		;68d4   ; los borra
guion_68D7:
	ret			;68d7
fin_de_fase:		; Con un 0 pasa a la fase siguiente
	or a			;68d8
	jr nz,fin_de_fase_68F2		;68d9
	ld hl,0c890h		;68db   ; por donde va el guion
	ld (hl),a			;68de   ; a por donde va el guion
	inc hl			;68df
	ld (hl),a			;68e0
	call fase_siguiente		;68e1   ; de la 0 a la 5, y otra vez la 0 con una vuelta mas
	call rotulo_fase		;68e4   ; STAGE y ROUND con sus numeros, y a contar 255 vueltas
	ld de,00000h		;68e7
	ld hl,0c839h		;68ea   ; el guion de la fase
	ld a,(hl)			;68ed   ; el guion de la fase
	inc hl			;68ee
	ld h,(hl)			;68ef
	ld l,a			;68f0   ; en HL
	ld a,(hl)			;68f1
fin_de_fase_68F2:
	ret			;68f2
fase_siguiente:		; De la 0 a la 5, y otra vez la 0 con una vuelta mas
	ld hl,0c8fbh		;68f3   ; fase, 0 a 5
	ld a,(0c88ah)		;68f6   ; si se continua, la misma
	dec a			;68f9   ; 1: se continua: 1?
	jr z,fase_siguiente_6910		;68fa
	ld a,(hl)			;68fc   ; fase, 0 a 5
	inc a			;68fd
	cp 006h		;68fe   ; seis fases
	jr c,fase_siguiente_690F		;6900
	ld a,(0c8fdh)		;6902   ; una vuelta mas
	inc a			;6905
	ld (0c8fdh),a		;6906   ; vuelta
	ld a,001h		;6909
	ld (0c831h),a		;690b   ; acaba de empezar otra vuelta
	xor a			;690e
fase_siguiente_690F:
	ld (hl),a			;690f   ; a fase, 0 a 5
fase_siguiente_6910:
	ld a,(hl)			;6910   ; fase, 0 a 5
	ld hl,0c839h		;6911   ; el guion de la fase
pon_fase:		; Los colores y el guion de la fase A
	or a			;6914
	jr nz,pon_fase_6920		;6915
	ld a,040h		;6917   ; el cielo
	ld b,06eh		;6919   ; el suelo
	ld de,0b505h		;691b   ; el guion
	jr pon_fase_colores		;691e
pon_fase_6920:
	cp 001h		;6920
	jr nz,pon_fase_692D		;6922
	ld a,050h		;6924
	ld b,03bh		;6926
	ld de,0b711h		;6928   ; la fase 2
	jr pon_fase_colores		;692b
pon_fase_692D:
	cp 002h		;692d
	jr nz,pon_fase_693A		;692f
	ld a,070h		;6931
	ld b,02ah		;6933
	ld de,0b946h		;6935   ; la fase 3
	jr pon_fase_colores		;6938
pon_fase_693A:
	cp 003h		;693a
	jr nz,pon_fase_6947		;693c
	ld a,000h		;693e
	ld b,05dh		;6940
	ld de,0bb25h		;6942   ; la fase 4
	jr pon_fase_colores		;6945
pon_fase_6947:
	cp 004h		;6947
	jr nz,pon_fase_6954		;6949
	ld a,0d0h		;694b
	ld b,019h		;694d
	ld de,0bd00h		;694f   ; la fase 5
	jr pon_fase_colores		;6952
pon_fase_6954:
	cp 005h		;6954
	jr nz,pon_fase_6961		;6956
	ld a,0a0h		;6958
	ld b,04ch		;695a
	ld de,0bf28h		;695c   ; la fase 6
	jr pon_fase_colores		;695f
pon_fase_6961:
	ret			;6961
pon_fase_colores:		; El color del cielo, los del suelo y el guion
	push af			;6962   ; se guarda
	srl a		;6963   ; la mitad alta
	srl a		;6965
	srl a		;6967
	srl a		;6969
	or 090h		;696b
	ld (0c88dh),a		;696d   ; color del cielo
	ld a,b			;6970
	ld (0c897h),a		;6971   ; colores del suelo
	and 0f0h		;6974
	srl a		;6976   ; la mitad alta
	srl a		;6978
	srl a		;697a
	srl a		;697c
	sla b		;697e   ; a la mitad alta
	sla b		;6980
	sla b		;6982
	sla b		;6984
	or b			;6986
	ld (0c898h),a		;6987   ; colores del suelo, al reves
	ld a,e			;698a
	ld (hl),a			;698b   ; a el guion de la fase
	inc hl			;698c
	ld a,d			;698d
	ld (hl),a			;698e
	pop af			;698f
	call escenario		;6990   ; las formas y los colores del fondo de la fase A
	ld a,(0c88ah)		;6993   ; 1: se continua
	dec a			;6996   ; 1: se continua: 1?
	jr z,pon_fase_colores_69C6		;6997
	ld a,001h		;6999
	ld (0c896h),a		;699b   ; 1: toca un paso del guion
	ld a,(0c8fbh)		;699e   ; al llegar a la fase 3...
	cp 002h		;69a1   ; fase, 0 a 5: es 0x02?
	jr nz,pon_fase_colores_69AA		;69a3
	ld a,001h		;69a5
	ld (0c819h),a		;69a7   ; hay que abrir la ventana de las armas
pon_fase_colores_69AA:
	cp 004h		;69aa   ; ...a la 5...
	jr nz,pon_fase_colores_69B3		;69ac
	ld a,001h		;69ae
	ld (0c819h),a		;69b0   ; hay que abrir la ventana de las armas
pon_fase_colores_69B3:
	ld a,(0c831h)		;69b3   ; ...o a otra vuelta, se abre la ventana de las armas
	cp 001h		;69b6   ; acaba de empezar otra vuelta: es 0x01?
	jr nz,pon_fase_colores_69C3		;69b8
	xor a			;69ba
	ld (0c831h),a		;69bb   ; acaba de empezar otra vuelta
	ld a,001h		;69be
	ld (0c819h),a		;69c0   ; hay que abrir la ventana de las armas
pon_fase_colores_69C3:
	jp suelo		;69c3   ; las bandas del suelo
pon_fase_colores_69C6:
	ret			;69c6
colores_fondo:		; Colores comprimidos con el fondo cambiado: donde falta el color de fondo pone el de C
	push af			;69c7   ; se guarda
	call 00053h		;69c8   ; BIOS SETWRT - Enables VDP to write | SETWRT
	pop af			;69cb
	ld c,a			;69cc
	srl c		;69cd   ; la mitad alta
	srl c		;69cf
	srl c		;69d1
	srl c		;69d3
colores_fondo_69D5:
	ld a,(de)			;69d5
	inc de			;69d6
	or a			;69d7
	jr nz,colores_fondo_69DB		;69d8
	ret			;69da
colores_fondo_69DB:
	cp 001h		;69db
	jr nz,colores_fondo_69E4		;69dd
	call colores_fondo_repite		;69df   ; lo mismo, repetido
	jr colores_fondo_69E7		;69e2
colores_fondo_69E4:
	call colores_fondo_uno		;69e4   ; lo mismo, una vez
colores_fondo_69E7:
	jr colores_fondo_69D5		;69e7
colores_fondo_repite:		; Lo mismo, repetido
	ld a,(de)			;69e9
	inc de			;69ea
	ld b,a			;69eb
	and 00fh		;69ec
	or a			;69ee
	jr nz,colores_fondo_repite_69F5		;69ef
	ld a,b			;69f1   ; quedan?
	or c			;69f2
	jr colores_fondo_repite_69F6		;69f3
colores_fondo_repite_69F5:
	ld a,b			;69f5
colores_fondo_repite_69F6:
	push af			;69f6   ; se guarda
	ld a,(de)			;69f7
	inc de			;69f8
	ld b,a			;69f9
	pop af			;69fa
	di			;69fb   ; sin que la interrupcion toque el VDP
colores_fondo_repite_69FC:
	call a_vram		;69fc   ; A por el puerto de datos del VDP
	djnz colores_fondo_repite_69FC		;69ff
	ei			;6a01
	ret			;6a02
colores_fondo_uno:		; Lo mismo, una vez
	di			;6a03   ; sin que la interrupcion toque el VDP
	ld b,a			;6a04
	and 00fh		;6a05
	or a			;6a07
	jr nz,colores_fondo_uno_6A0E		;6a08
	ld a,b			;6a0a   ; quedan?
	or c			;6a0b
	jr colores_fondo_uno_6A0F		;6a0c
colores_fondo_uno_6A0E:
	ld a,b			;6a0e
colores_fondo_uno_6A0F:
	call a_vram		;6a0f   ; A por el puerto de datos del VDP
	ei			;6a12
	ret			;6a13

; ----------------------------------------------------------------------
; ===== LA PUNTUACION =====
; ----------------------------------------------------------------------
suma_puntos:		; Suma HL; con cada 500 mas, otra vida
	ld a,(0c835h)		;6a14   ; en la demostracion no
	or a			;6a17   ; 1: demostracion: 0?
	jr nz,suma_puntos_6A5B		;6a18
	ld de,(0c938h)		;6a1a   ; puntuacion, entre 100
	add hl,de			;6a1e
	ld (0c938h),hl		;6a1f   ; puntuacion, entre 100
	push hl			;6a22
	ld d,h			;6a23
	ld e,l			;6a24
	ld hl,0c93ch		;6a25   ; con cuantos puntos hay otra vida
	ld a,(hl)			;6a28   ; con cuantos puntos hay otra vida
	inc hl			;6a29
	ld h,(hl)			;6a2a
	ld l,a			;6a2b   ; en HL
	or a			;6a2c
	sbc hl,de		;6a2d   ; ha llegado?
	jr nc,suma_puntos_6A47		;6a2f
	call vida_mas		;6a31   ; una vida
	ld hl,0c93ch		;6a34   ; con cuantos puntos hay otra vida
	push hl			;6a37
	ld a,(hl)			;6a38   ; con cuantos puntos hay otra vida
	inc hl			;6a39
	ld e,a			;6a3a
	ld a,(hl)			;6a3b
	ld d,a			;6a3c
	ld hl,001f4h		;6a3d   ; la siguiente, 500 despues
	add hl,de			;6a40
	ld d,h			;6a41
	ld e,l			;6a42
	pop hl			;6a43
	ld (hl),e			;6a44
	inc hl			;6a45
	ld (hl),d			;6a46
suma_puntos_6A47:
	call pinta_puntos		;6a47   ; la puntuacion, con dos ceros detras
	pop hl			;6a4a
	ld de,(0c826h)		;6a4b   ; la puntuacion mas alta
	ex de,hl			;6a4f
	or a			;6a50
	sbc hl,de		;6a51   ; la mas alta
	jr nc,suma_puntos_6A5B		;6a53
	ld (0c826h),de		;6a55   ; la puntuacion mas alta
	jr pinta_record		;6a59
suma_puntos_6A5B:
	ret			;6a5b
pinta_record:		; La mas alta, con dos ceros detras
	call situa		;6a5c   ; fila 2, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_6a5f: detras del call: "//"
;   0x6a5f..0x6a61  (2 bytes)
DATA_pegado_6a5f:
	defb 002h,018h	; 6a5f

; ======================================================================
; CODIGO 0x6a61..0x6a69  (8 bytes)
; ======================================================================


	ld hl,0c826h		;6a61   ; la puntuacion mas alta
	jr $+10		;6a64
pinta_puntos:		; La puntuacion, con dos ceros detras
	call situa		;6a66   ; fila 5, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_6a69: detras del call: "//"
;   0x6a69..0x6a6b  (2 bytes)
DATA_pegado_6a69:
	defb 005h,018h	; 6a69

; ======================================================================
; CODIGO 0x6a6b..0x6a7c  (17 bytes)
; ======================================================================


	ld hl,0c938h		;6a6b   ; puntuacion, entre 100
pinta_puntos_6A6E:
	call a_cinco_cifras		;6a6e   ; la palabra de
pinta_puntos_6A71:
	ld hl,0c93eh		;6a71   ; cifras
	ld b,005h		;6a74
	call escribe_cifras		;6a76   ; B cifras de HL, con espacios en vez de los ceros de delante
	call texto		;6a79   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6a7c: detras del call: "00/"
;   0x6a7c..0x6a7f  (3 bytes)
DATA_pegado_6a7c:
	defb 030h,030h,000h	; 6a7c

; ======================================================================
; CODIGO 0x6a7f..0x6a8f  (16 bytes)
; ======================================================================


	ret			;6a7f
puntos_grandes:		; Cinco cifras y dos ceros en letra grande
	ld hl,0c93eh		;6a80   ; cifras
	ld b,005h		;6a83
	ld a,06ch		;6a85
	call escribe_cifras_grandes		;6a87   ; B cifras de HL en letra grande, desde el caracter A
	ld a,071h		;6a8a
	call texto_grande		;6a8c   ; el texto de detras del call, en letra grande, desde el caracter A

; ----------------------------------------------------------------------
; DATOS pegado_6a8f: detras del call: "00/"
;   0x6a8f..0x6a92  (3 bytes)
DATA_pegado_6a8f:
	defb 030h,030h,000h	; 6a8f

; ======================================================================
; CODIGO 0x6a92..0x6b00  (110 bytes)
; ======================================================================


	ret			;6a92
nombre_grande:		; Las ocho letras de un nombre en letra grande
	ld b,008h		;6a93
	ld a,073h		;6a95
	jp escribe_cifras_grandes		;6a97   ; B cifras de HL en letra grande, desde el caracter A
resto_6a9a:		; Sin llamar
	call calla		;6a9a   ; 0xFF
	jp partida_sigue		;6a9d
entra_en_mejores:		; Busca el puesto, baja a los de detras y pide el nombre
	ld hl,0c938h		;6aa0   ; puntuacion, entre 100
	ld e,(hl)			;6aa3   ; DE = la palabra de (HL)
	inc hl			;6aa4
	ld d,(hl)			;6aa5
	ld hl,0c90eh		;6aa6   ; la puntuacion del mejor
	ld b,005h		;6aa9   ; cinco puestos
entra_en_mejores_6AAB:
	push bc			;6aab   ; se guarda
	push hl			;6aac
	ld a,(hl)			;6aad   ; la puntuacion del mejor
	inc hl			;6aae
	ld h,(hl)			;6aaf
	ld l,a			;6ab0   ; en HL
	or a			;6ab1
	sbc hl,de		;6ab2
	jr nc,entra_en_mejores_6ABA		;6ab4
	pop hl			;6ab6
	pop bc			;6ab7
	jr entra_en_mejores_6AC3		;6ab8
entra_en_mejores_6ABA:
	pop hl			;6aba
	ld bc,0000ah		;6abb   ; diez bytes por puesto
	add hl,bc			;6abe
	pop bc			;6abf
	djnz entra_en_mejores_6AAB		;6ac0   ; los cinco
	ret			;6ac2   ; no entra
entra_en_mejores_6AC3:
	push hl			;6ac3   ; se guarda
	ld a,b			;6ac4
	ld (0c81bh),a		;6ac5   ; puesto en los mejores
	push hl			;6ac8
	push de			;6ac9
	ld de,0fff8h		;6aca
	add hl,de			;6acd
	push hl			;6ace
	dec b			;6acf
	jr z,entra_en_mejores_6AE5		;6ad0
	ld h,000h		;6ad2
	ld l,b			;6ad4
	ld d,h			;6ad5
	ld e,l			;6ad6
	add hl,hl			;6ad7   ; x2
	add hl,hl			;6ad8   ; x4
	add hl,de			;6ad9
	add hl,hl			;6ada
	ld b,h			;6adb
	ld c,l			;6adc
	ld hl,0c92dh		;6add   ; el final del cuarto
	ld de,0c937h		;6ae0   ; el final del quinto
	lddr		;6ae3   ; los de detras, un puesto mas abajo
entra_en_mejores_6AE5:
	pop hl			;6ae5
	ld d,h			;6ae6
	ld e,l			;6ae7
	inc de			;6ae8
	ld (hl),020h		;6ae9   ; el nombre, en blanco
	ld bc,00007h		;6aeb
	ldir		;6aee   ; copiado
	pop de			;6af0
	pop hl			;6af1
	ld (hl),e			;6af2
	inc hl			;6af3
	ld (hl),d			;6af4
	call borra_nombres		;6af5   ; la tabla de nombres con el caracter vacio
	ld a,081h		;6af8   ; musica 0x81
	call suena		;6afa   ; pide el sonido A, salvo en la demostracion
	call rotulo		;6afd   ; en la fila 3, columna 8, color 90

; ----------------------------------------------------------------------
; DATOS pegado_6b00: detras del call: "/////0INPUT YOUR NAME/"
;   0x6b00..0x6b16  (22 bytes)
DATA_pegado_6b00:
	defb 001h,001h,003h,008h,090h,030h,049h,04eh,050h,055h,054h,020h,059h,04fh,055h,052h	; 6b00  .....0INPUT YOUR
	defb 020h,04eh,041h,04dh,045h,000h	; 6b10

; ======================================================================
; CODIGO 0x6b16..0x6b19  (3 bytes)
; ======================================================================


	call rotulo		;6b16   ; en la fila 5, columna 8, color 50

; ----------------------------------------------------------------------
; DATOS pegado_6b19: detras del call: "////P?SCORE/"
;   0x6b19..0x6b25  (12 bytes)
DATA_pegado_6b19:
	defb 001h,001h,005h,008h,050h,03fh,053h,043h,04fh,052h,045h,000h	; 6b19  ....P?SCORE.

; ======================================================================
; CODIGO 0x6b25..0x6b28  (3 bytes)
; ======================================================================


	call rotulo		;6b25   ; en la fila 5, columna 20, color 50

; ----------------------------------------------------------------------
; DATOS pegado_6b28: detras del call: "////PDNAME/"
;   0x6b28..0x6b33  (11 bytes)
DATA_pegado_6b28:
	defb 001h,001h,005h,014h,050h,044h,04eh,041h,04dh,045h,000h	; 6b28  ....PDNAME.

; ======================================================================
; CODIGO 0x6b33..0x6b39  (6 bytes)
; ======================================================================


	call pinta_mejores		;6b33   ; los cinco, subiendo desde abajo
	call caracteres_en		;6b36   ; en la fila 6, columna 7

; ----------------------------------------------------------------------
; DATOS pegado_6b39: detras del call: "//lmnopqr/"
;   0x6b39..0x6b43  (10 bytes)
DATA_pegado_6b39:
	defb 006h,007h,06ch,06dh,06eh,06fh,070h,071h,072h,000h	; 6b39  ..lmnopqr.

; ======================================================================
; CODIGO 0x6b43..0x6b4b  (8 bytes)
; ======================================================================


	pop hl			;6b43
	ld bc,0fff8h		;6b44
	add hl,bc			;6b47
	call situa		;6b48   ; fila 6, columna 18

; ----------------------------------------------------------------------
; DATOS pegado_6b4b: detras del call: "//"
;   0x6b4b..0x6b4d  (2 bytes)
DATA_pegado_6b4b:
	defb 006h,012h	; 6b4b

; ======================================================================
; CODIGO 0x6b4d..0x6b6e  (33 bytes)
; ======================================================================


	ld de,(0c805h)		;6b4d   ; fila donde se escribe
	ld c,073h		;6b51
	xor a			;6b53
	ld (0c803h),a		;6b54   ; parpadeo de la letra que se elige
	dec a			;6b57
	ld (0c813h),a		;6b58   ; botones que se repiten
	ld b,008h		;6b5b   ; ocho letras
entra_en_mejores_6B5D:
	push bc			;6b5d   ; se guarda
	ld (hl),041h		;6b5e
entra_en_mejores_6B60:
	ld a,(0c803h)		;6b60   ; parpadeo de la letra que se elige
	inc a			;6b63
	ld (0c803h),a		;6b64   ; parpadeo de la letra que se elige
	bit 6,a		;6b67
	jr nz,$+8		;6b69
	call pon_color		;6b6b   ; el color de las letras grandes

; ----------------------------------------------------------------------
; DATOS pegado_6b6e: detras del call: "/"
;   0x6b6e..0x6b6f  (1 bytes)
DATA_pegado_6b6e:
	defb 080h	; 6b6e

; ======================================================================
; CODIGO 0x6b6f..0x6b74  (5 bytes)
; ======================================================================


	jr $+6		;6b6f
entra_en_mejores_6B71:
	call pon_color		;6b71   ; el color de las letras grandes

; ----------------------------------------------------------------------
; DATOS pegado_6b74: detras del call: "/"
;   0x6b74..0x6b75  (1 bytes)
DATA_pegado_6b74:
	defb 000h	; 6b74

; ======================================================================
; CODIGO 0x6b75..0x6b9a  (37 bytes)
; ======================================================================


entra_en_mejores_6B75:
	ld a,(hl)			;6b75
	ld (0c805h),de		;6b76   ; fila donde se escribe
	ld b,c			;6b7a
	call letra_grande		;6b7b   ; la letra A en letra grande, en el caracter B
	call lee_mandos		;6b7e   ; el teclado y el mando 1, juntos
	bit 0,a		;6b81   ; izquierda?
	jr nz,$+78		;6b83
	bit 2,a		;6b85   ; derecha?
	jr nz,$+92		;6b87
	bit 5,a		;6b89   ; la bomba?
	jr z,$+40		;6b8b
	pop bc			;6b8d
	push af			;6b8e
	ld a,b			;6b8f
	inc a			;6b90
	cp 009h		;6b91
	jr nc,$+30		;6b93
	pop af			;6b95
	push bc			;6b96
	call pon_color		;6b97   ; el color de las letras grandes

; ----------------------------------------------------------------------
; DATOS pegado_6b9a: detras del call: "/"
;   0x6b9a..0x6b9b  (1 bytes)
DATA_pegado_6b9a:
	defb 080h	; 6b9a

; ======================================================================
; CODIGO 0x6b9b..0x6bba  (31 bytes)
; ======================================================================


	ld (hl),020h		;6b9b
	ld a,(hl)			;6b9d
	ld (0c805h),de		;6b9e   ; fila donde se escribe
	ld b,c			;6ba2
	call letra_grande		;6ba3   ; la letra A en letra grande, en el caracter B
	pop bc			;6ba6
	inc b			;6ba7
	dec c			;6ba8
	push bc			;6ba9
	dec hl			;6baa
	dec d			;6bab
	call espera		;6bac   ; 0x1000 vueltas
	jr $-79		;6baf
entra_en_mejores_6BB1:
	pop af			;6bb1
	push bc			;6bb2
entra_en_mejores_6BB3:
	bit 4,a		;6bb3
	jr z,$-85		;6bb5
	call pon_color		;6bb7   ; el color de las letras grandes

; ----------------------------------------------------------------------
; DATOS pegado_6bba: detras del call: "/"
;   0x6bba..0x6bbb  (1 bytes)
DATA_pegado_6bba:
	defb 080h	; 6bba

; ======================================================================
; CODIGO 0x6bbb..0x6c02  (71 bytes)
; ======================================================================


	ld a,(hl)			;6bbb
	ld (0c805h),de		;6bbc   ; fila donde se escribe
	ld b,c			;6bc0
	call letra_grande		;6bc1   ; la letra A en letra grande, en el caracter B
	inc hl			;6bc4
	inc d			;6bc5
	call espera		;6bc6   ; 0x1000 vueltas
	pop bc			;6bc9
	inc c			;6bca
	djnz $-110		;6bcb
	jp calla		;6bcd   ; 0xFF
resto_6bd0:		; Un `ret` suelto
	ret			;6bd0
letra_anterior:		; La letra anterior, saltando los signos
	ld a,(hl)			;6bd1
	cp 040h		;6bd2
	jr nz,letra_anterior_6BD8		;6bd4
	ld a,03ah		;6bd6
letra_anterior_6BD8:
	cp 030h		;6bd8
	jr nz,letra_anterior_6BDE		;6bda
	ld a,060h		;6bdc
letra_anterior_6BDE:
	dec a			;6bde
	ld (hl),a			;6bdf
	jp entra_en_mejores_6B60		;6be0
letra_siguiente:		; La siguiente
	ld a,(hl)			;6be3
	cp 05fh		;6be4
	jr nz,letra_siguiente_6BEA		;6be6
	ld a,02fh		;6be8
letra_siguiente_6BEA:
	cp 039h		;6bea
	jr nz,letra_siguiente_6BF0		;6bec
	ld a,03fh		;6bee
letra_siguiente_6BF0:
	inc a			;6bf0
	ld (hl),a			;6bf1
	jp entra_en_mejores_6B60		;6bf2
ensena_mejores:		; Los cinco mejores, al acabar la demostracion
	xor a			;6bf5
	ld (0c88ch),a		;6bf6   ; 1: pantalla encendida
	call pantalla_segun		;6bf9   ; enciende o apaga la pantalla, segun 0xC88C
	call borra_nombres		;6bfc   ; la tabla de nombres con el caracter vacio
	call rotulo		;6bff   ; en la fila 3, columna 10, color 90

; ----------------------------------------------------------------------
; DATOS pegado_6c02: detras del call: "/////0SCORE BEST 5/"
;   0x6c02..0x6c15  (19 bytes)
DATA_pegado_6c02:
	defb 001h,001h,003h,00ah,090h,030h,053h,043h,04fh,052h,045h,020h,042h,045h,053h,054h	; 6c02  .....0SCORE BEST
	defb 020h,035h,000h	; 6c12

; ======================================================================
; CODIGO 0x6c15..0x6c2a  (21 bytes)
; ======================================================================


	xor a			;6c15
	ld (0c81bh),a		;6c16   ; puesto en los mejores
	call pinta_mejores		;6c19   ; los cinco, subiendo desde abajo
	jp espera_boton		;6c1c   ; espera a que se pulse algo o pasen 0x2000 vueltas
pinta_mejores:		; Los cinco, subiendo desde abajo; el que acaba de entrar, en grande
	ld a,001h		;6c1f
	ld (0c88ch),a		;6c21   ; 1: pantalla encendida
	call pantalla_segun		;6c24   ; enciende o apaga la pantalla, segun 0xC88C
	call rotulo		;6c27   ; en la fila 19, columna 10, color B0

; ----------------------------------------------------------------------
; DATOS pegado_6c2a: detras del call: "/////`SCORE/"
;   0x6c2a..0x6c36  (12 bytes)
DATA_pegado_6c2a:
	defb 003h,001h,013h,00ah,0b0h,060h,053h,043h,04fh,052h,045h,000h	; 6c2a  .....`SCORE.

; ======================================================================
; CODIGO 0x6c36..0x6c39  (3 bytes)
; ======================================================================


	call rotulo		;6c36   ; en la fila 19, columna 22, color B0

; ----------------------------------------------------------------------
; DATOS pegado_6c39: detras del call: "/////eNAME/"
;   0x6c39..0x6c44  (11 bytes)
DATA_pegado_6c39:
	defb 003h,001h,013h,016h,0b0h,065h,04eh,041h,04dh,045h,000h	; 6c39  .....eNAME.

; ======================================================================
; CODIGO 0x6c44..0x6c57  (19 bytes)
; ======================================================================


	call sube_pantalla		;6c44   ; la pantalla, dos filas arriba
	ld hl,0c90eh		;6c47   ; la puntuacion del mejor
	call a_cinco_cifras		;6c4a   ; la palabra de
	ld a,(0c81bh)		;6c4d   ; puesto en los mejores
	cp 005h		;6c50   ; puesto en los mejores: es 0x05?
	jr nz,$+36		;6c52
	call rotulo		;6c54   ; en la fila 19, columna 4, color 80

; ----------------------------------------------------------------------
; DATOS pegado_6c57: detras del call: "/////i1ST/"
;   0x6c57..0x6c61  (10 bytes)
DATA_pegado_6c57:
	defb 003h,001h,013h,004h,080h,069h,031h,053h,054h,000h	; 6c57  .....i1ST.

; ======================================================================
; CODIGO 0x6c61..0x6c64  (3 bytes)
; ======================================================================


	call situa		;6c61   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6c64: detras del call: "//"
;   0x6c64..0x6c66  (2 bytes)
DATA_pegado_6c64:
	defb 013h,009h	; 6c64

; ======================================================================
; CODIGO 0x6c66..0x6c6c  (6 bytes)
; ======================================================================


	call puntos_grandes		;6c66   ; cinco cifras y dos ceros en letra grande
	call situa		;6c69   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6c6c: detras del call: "//"
;   0x6c6c..0x6c6e  (2 bytes)
DATA_pegado_6c6c:
	defb 013h,014h	; 6c6c

; ======================================================================
; CODIGO 0x6c6e..0x6c79  (11 bytes)
; ======================================================================


	ld hl,0c906h		;6c6e   ; el nombre del mejor
	call nombre_grande		;6c71   ; las ocho letras de un nombre en letra grande
	jr $+35		;6c74
pinta_mejores_6C76:
	call situa		;6c76   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_6c79: detras del call: "//"
;   0x6c79..0x6c7b  (2 bytes)
DATA_pegado_6c79:
	defb 013h,004h	; 6c79

; ======================================================================
; CODIGO 0x6c7b..0x6c7e  (3 bytes)
; ======================================================================


	call texto		;6c7b   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6c7e: detras del call: "1ST/"
;   0x6c7e..0x6c82  (4 bytes)
DATA_pegado_6c7e:
	defb 031h,053h,054h,000h	; 6c7e

; ======================================================================
; CODIGO 0x6c82..0x6c85  (3 bytes)
; ======================================================================


	call situa		;6c82   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6c85: detras del call: "//"
;   0x6c85..0x6c87  (2 bytes)
DATA_pegado_6c85:
	defb 013h,009h	; 6c85

; ======================================================================
; CODIGO 0x6c87..0x6c8d  (6 bytes)
; ======================================================================


	call pinta_puntos_6A71		;6c87
	call situa		;6c8a   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6c8d: detras del call: "//"
;   0x6c8d..0x6c8f  (2 bytes)
DATA_pegado_6c8d:
	defb 013h,014h	; 6c8d

; ======================================================================
; CODIGO 0x6c8f..0x6caa  (27 bytes)
; ======================================================================


	ld hl,0c906h		;6c8f   ; el nombre del mejor
	ld b,008h		;6c92
	call escribe_cifras		;6c94   ; B cifras de HL, con espacios en vez de los ceros de delante
pinta_mejores_6C97:
	call sube_pantalla		;6c97   ; la pantalla, dos filas arriba
	ld hl,0c918h		;6c9a   ; su puntuacion
	call a_cinco_cifras		;6c9d   ; la palabra de
	ld a,(0c81bh)		;6ca0   ; puesto en los mejores
	cp 004h		;6ca3   ; puesto en los mejores: es 0x04?
	jr nz,$+36		;6ca5
	call rotulo		;6ca7   ; en la fila 19, columna 4, color 80

; ----------------------------------------------------------------------
; DATOS pegado_6caa: detras del call: "/////i2ND/"
;   0x6caa..0x6cb4  (10 bytes)
DATA_pegado_6caa:
	defb 003h,001h,013h,004h,080h,069h,032h,04eh,044h,000h	; 6caa  .....i2ND.

; ======================================================================
; CODIGO 0x6cb4..0x6cb7  (3 bytes)
; ======================================================================


	call situa		;6cb4   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6cb7: detras del call: "//"
;   0x6cb7..0x6cb9  (2 bytes)
DATA_pegado_6cb7:
	defb 013h,009h	; 6cb7

; ======================================================================
; CODIGO 0x6cb9..0x6cbf  (6 bytes)
; ======================================================================


	call puntos_grandes		;6cb9   ; cinco cifras y dos ceros en letra grande
	call situa		;6cbc   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6cbf: detras del call: "//"
;   0x6cbf..0x6cc1  (2 bytes)
DATA_pegado_6cbf:
	defb 013h,014h	; 6cbf

; ======================================================================
; CODIGO 0x6cc1..0x6ccc  (11 bytes)
; ======================================================================


	ld hl,0c910h		;6cc1   ; el nombre del segundo
	call nombre_grande		;6cc4   ; las ocho letras de un nombre en letra grande
	jr $+35		;6cc7
pinta_mejores_6CC9:
	call situa		;6cc9   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_6ccc: detras del call: "//"
;   0x6ccc..0x6cce  (2 bytes)
DATA_pegado_6ccc:
	defb 013h,004h	; 6ccc

; ======================================================================
; CODIGO 0x6cce..0x6cd1  (3 bytes)
; ======================================================================


	call texto		;6cce   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6cd1: detras del call: "2ND/"
;   0x6cd1..0x6cd5  (4 bytes)
DATA_pegado_6cd1:
	defb 032h,04eh,044h,000h	; 6cd1

; ======================================================================
; CODIGO 0x6cd5..0x6cd8  (3 bytes)
; ======================================================================


	call situa		;6cd5   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6cd8: detras del call: "//"
;   0x6cd8..0x6cda  (2 bytes)
DATA_pegado_6cd8:
	defb 013h,009h	; 6cd8

; ======================================================================
; CODIGO 0x6cda..0x6ce0  (6 bytes)
; ======================================================================


	call pinta_puntos_6A71		;6cda
	call situa		;6cdd   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6ce0: detras del call: "//"
;   0x6ce0..0x6ce2  (2 bytes)
DATA_pegado_6ce0:
	defb 013h,014h	; 6ce0

; ======================================================================
; CODIGO 0x6ce2..0x6cfd  (27 bytes)
; ======================================================================


	ld hl,0c910h		;6ce2   ; el nombre del segundo
	ld b,008h		;6ce5
	call escribe_cifras		;6ce7   ; B cifras de HL, con espacios en vez de los ceros de delante
pinta_mejores_6CEA:
	call sube_pantalla		;6cea   ; la pantalla, dos filas arriba
	ld hl,0c922h		;6ced   ; su puntuacion
	call a_cinco_cifras		;6cf0   ; la palabra de
	ld a,(0c81bh)		;6cf3   ; puesto en los mejores
	cp 003h		;6cf6   ; puesto en los mejores: es 0x03?
	jr nz,$+36		;6cf8
	call rotulo		;6cfa   ; en la fila 19, columna 4, color 80

; ----------------------------------------------------------------------
; DATOS pegado_6cfd: detras del call: "/////i3RD/"
;   0x6cfd..0x6d07  (10 bytes)
DATA_pegado_6cfd:
	defb 003h,001h,013h,004h,080h,069h,033h,052h,044h,000h	; 6cfd  .....i3RD.

; ======================================================================
; CODIGO 0x6d07..0x6d0a  (3 bytes)
; ======================================================================


	call situa		;6d07   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6d0a: detras del call: "//"
;   0x6d0a..0x6d0c  (2 bytes)
DATA_pegado_6d0a:
	defb 013h,009h	; 6d0a

; ======================================================================
; CODIGO 0x6d0c..0x6d12  (6 bytes)
; ======================================================================


	call puntos_grandes		;6d0c   ; cinco cifras y dos ceros en letra grande
	call situa		;6d0f   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6d12: detras del call: "//"
;   0x6d12..0x6d14  (2 bytes)
DATA_pegado_6d12:
	defb 013h,014h	; 6d12

; ======================================================================
; CODIGO 0x6d14..0x6d1f  (11 bytes)
; ======================================================================


	ld hl,0c91ah		;6d14   ; el del tercero
	call nombre_grande		;6d17   ; las ocho letras de un nombre en letra grande
	jr $+35		;6d1a
pinta_mejores_6D1C:
	call situa		;6d1c   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_6d1f: detras del call: "//"
;   0x6d1f..0x6d21  (2 bytes)
DATA_pegado_6d1f:
	defb 013h,004h	; 6d1f

; ======================================================================
; CODIGO 0x6d21..0x6d24  (3 bytes)
; ======================================================================


	call texto		;6d21   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6d24: detras del call: "3RD/"
;   0x6d24..0x6d28  (4 bytes)
DATA_pegado_6d24:
	defb 033h,052h,044h,000h	; 6d24

; ======================================================================
; CODIGO 0x6d28..0x6d2b  (3 bytes)
; ======================================================================


	call situa		;6d28   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6d2b: detras del call: "//"
;   0x6d2b..0x6d2d  (2 bytes)
DATA_pegado_6d2b:
	defb 013h,009h	; 6d2b

; ======================================================================
; CODIGO 0x6d2d..0x6d33  (6 bytes)
; ======================================================================


	call pinta_puntos_6A71		;6d2d
	call situa		;6d30   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6d33: detras del call: "//"
;   0x6d33..0x6d35  (2 bytes)
DATA_pegado_6d33:
	defb 013h,014h	; 6d33

; ======================================================================
; CODIGO 0x6d35..0x6d50  (27 bytes)
; ======================================================================


	ld hl,0c91ah		;6d35   ; el del tercero
	ld b,008h		;6d38
	call escribe_cifras		;6d3a   ; B cifras de HL, con espacios en vez de los ceros de delante
pinta_mejores_6D3D:
	call sube_pantalla		;6d3d   ; la pantalla, dos filas arriba
	ld hl,0c92ch		;6d40   ; su puntuacion
	call a_cinco_cifras		;6d43   ; la palabra de
	ld a,(0c81bh)		;6d46   ; puesto en los mejores
	cp 002h		;6d49   ; puesto en los mejores: es 0x02?
	jr nz,$+36		;6d4b
	call rotulo		;6d4d   ; en la fila 19, columna 4, color 80

; ----------------------------------------------------------------------
; DATOS pegado_6d50: detras del call: "/////i4TH/"
;   0x6d50..0x6d5a  (10 bytes)
DATA_pegado_6d50:
	defb 003h,001h,013h,004h,080h,069h,034h,054h,048h,000h	; 6d50  .....i4TH.

; ======================================================================
; CODIGO 0x6d5a..0x6d5d  (3 bytes)
; ======================================================================


	call situa		;6d5a   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6d5d: detras del call: "//"
;   0x6d5d..0x6d5f  (2 bytes)
DATA_pegado_6d5d:
	defb 013h,009h	; 6d5d

; ======================================================================
; CODIGO 0x6d5f..0x6d65  (6 bytes)
; ======================================================================


	call puntos_grandes		;6d5f   ; cinco cifras y dos ceros en letra grande
	call situa		;6d62   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6d65: detras del call: "//"
;   0x6d65..0x6d67  (2 bytes)
DATA_pegado_6d65:
	defb 013h,014h	; 6d65

; ======================================================================
; CODIGO 0x6d67..0x6d72  (11 bytes)
; ======================================================================


	ld hl,0c924h		;6d67   ; el del cuarto
	call nombre_grande		;6d6a   ; las ocho letras de un nombre en letra grande
	jr $+35		;6d6d
pinta_mejores_6D6F:
	call situa		;6d6f   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_6d72: detras del call: "//"
;   0x6d72..0x6d74  (2 bytes)
DATA_pegado_6d72:
	defb 013h,004h	; 6d72

; ======================================================================
; CODIGO 0x6d74..0x6d77  (3 bytes)
; ======================================================================


	call texto		;6d74   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6d77: detras del call: "4TH/"
;   0x6d77..0x6d7b  (4 bytes)
DATA_pegado_6d77:
	defb 034h,054h,048h,000h	; 6d77

; ======================================================================
; CODIGO 0x6d7b..0x6d7e  (3 bytes)
; ======================================================================


	call situa		;6d7b   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6d7e: detras del call: "//"
;   0x6d7e..0x6d80  (2 bytes)
DATA_pegado_6d7e:
	defb 013h,009h	; 6d7e

; ======================================================================
; CODIGO 0x6d80..0x6d86  (6 bytes)
; ======================================================================


	call pinta_puntos_6A71		;6d80
	call situa		;6d83   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6d86: detras del call: "//"
;   0x6d86..0x6d88  (2 bytes)
DATA_pegado_6d86:
	defb 013h,014h	; 6d86

; ======================================================================
; CODIGO 0x6d88..0x6da3  (27 bytes)
; ======================================================================


	ld hl,0c924h		;6d88   ; el del cuarto
	ld b,008h		;6d8b
	call escribe_cifras		;6d8d   ; B cifras de HL, con espacios en vez de los ceros de delante
pinta_mejores_6D90:
	call sube_pantalla		;6d90   ; la pantalla, dos filas arriba
	ld hl,0c936h		;6d93   ; su puntuacion
	call a_cinco_cifras		;6d96   ; la palabra de
	ld a,(0c81bh)		;6d99   ; puesto en los mejores
	cp 001h		;6d9c   ; puesto en los mejores: es 0x01?
	jr nz,$+34		;6d9e
	call rotulo		;6da0   ; en la fila 19, columna 4, color 80

; ----------------------------------------------------------------------
; DATOS pegado_6da3: detras del call: "/////i5TH/"
;   0x6da3..0x6dad  (10 bytes)
DATA_pegado_6da3:
	defb 003h,001h,013h,004h,080h,069h,035h,054h,048h,000h	; 6da3  .....i5TH.

; ======================================================================
; CODIGO 0x6dad..0x6db0  (3 bytes)
; ======================================================================


	call situa		;6dad   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6db0: detras del call: "//"
;   0x6db0..0x6db2  (2 bytes)
DATA_pegado_6db0:
	defb 013h,009h	; 6db0

; ======================================================================
; CODIGO 0x6db2..0x6db8  (6 bytes)
; ======================================================================


	call puntos_grandes		;6db2   ; cinco cifras y dos ceros en letra grande
	call situa		;6db5   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6db8: detras del call: "//"
;   0x6db8..0x6dba  (2 bytes)
DATA_pegado_6db8:
	defb 013h,014h	; 6db8

; ======================================================================
; CODIGO 0x6dba..0x6dc3  (9 bytes)
; ======================================================================


	ld hl,0c92eh		;6dba   ; el del quinto
	jp nombre_grande		;6dbd   ; las ocho letras de un nombre en letra grande
pinta_mejores_6DC0:
	call situa		;6dc0   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pegado_6dc3: detras del call: "//"
;   0x6dc3..0x6dc5  (2 bytes)
DATA_pegado_6dc3:
	defb 013h,004h	; 6dc3

; ======================================================================
; CODIGO 0x6dc5..0x6dc8  (3 bytes)
; ======================================================================


	call texto		;6dc5   ; el texto de detras del call, hasta un 0

; ----------------------------------------------------------------------
; DATOS pegado_6dc8: detras del call: "5TH/"
;   0x6dc8..0x6dcc  (4 bytes)
DATA_pegado_6dc8:
	defb 035h,054h,048h,000h	; 6dc8

; ======================================================================
; CODIGO 0x6dcc..0x6dcf  (3 bytes)
; ======================================================================


	call situa		;6dcc   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pegado_6dcf: detras del call: "//"
;   0x6dcf..0x6dd1  (2 bytes)
DATA_pegado_6dcf:
	defb 013h,009h	; 6dcf

; ======================================================================
; CODIGO 0x6dd1..0x6dd7  (6 bytes)
; ======================================================================


	call pinta_puntos_6A71		;6dd1
	call situa		;6dd4   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pegado_6dd7: detras del call: "//"
;   0x6dd7..0x6dd9  (2 bytes)
DATA_pegado_6dd7:
	defb 013h,014h	; 6dd7

; ======================================================================
; CODIGO 0x6dd9..0x6fee  (533 bytes)
; ======================================================================


	ld hl,0c92eh		;6dd9   ; el del quinto
	ld b,008h		;6ddc
	jp escribe_cifras		;6dde   ; B cifras de HL, con espacios en vez de los ceros de delante
espera_boton:		; Espera a que se pulse algo o pasen 0x2000 vueltas
	ld a,0ffh		;6de1
	ld (0c813h),a		;6de3   ; botones que se repiten
espera_mandos:		; A = lo que se pulse, o 0 si pasan 0x2000 vueltas
	xor a			;6de6
	ld hl,02000h		;6de7   ; colores: tercio 1, caracter 00
espera_mandos_6DEA:
	dec hl			;6dea
	ld a,l			;6deb   ; quedan?
	or h			;6dec
	ret z			;6ded
	call lee_mandos		;6dee   ; el teclado y el mando 1, juntos
	or a			;6df1   ; los mandos: 0?
	jr z,espera_mandos_6DEA		;6df2
	ret			;6df4
sube_pantalla:		; La pantalla, dos filas arriba
	ld b,002h		;6df5
sube_pantalla_6DF7:
	push bc			;6df7   ; se guarda
	ld de,01920h		;6df8   ; nombres: fila 9, columna 0
	ld hl,01940h		;6dfb   ; nombres: fila 10, columna 0
	ld b,00bh		;6dfe   ; 11 veces
sube_pantalla_6E00:
	push hl			;6e00   ; se guarda
	push bc			;6e01
	push de			;6e02
	ld bc,00020h		;6e03
	call copia_vram		;6e06   ; BC bytes de la VRAM en HL a la VRAM en DE
	pop de			;6e09
	pop bc			;6e0a
	pop hl			;6e0b
	push de			;6e0c
	ld de,00020h		;6e0d   ; una fila
	add hl,de			;6e10   ; la fila siguiente
	pop de			;6e11
	ex de,hl			;6e12   ; la otra direccion
	push de			;6e13   ; se guarda
	ld de,00020h		;6e14   ; una fila
	add hl,de			;6e17   ; la fila siguiente
	pop de			;6e18
	ex de,hl			;6e19
	djnz sube_pantalla_6E00		;6e1a   ; las 11
	pop bc			;6e1c
	djnz sube_pantalla_6DF7		;6e1d
	ret			;6e1f

; ----------------------------------------------------------------------
; ===== LAS BARRAS =====
; ----------------------------------------------------------------------
pinta_carga:		; La barra de la rafaga: cuatro casillas de cuatro pasos
	ld a,(0c87eh)		;6e20   ; barra de la rafaga: paso
	ld b,a			;6e23
	ld a,(0c87fh)		;6e24   ; barra de la rafaga: lo pintado
	sub b			;6e27
	ret z			;6e28
	ld a,(0c87eh)		;6e29   ; barra de la rafaga: paso
	ld (0c87fh),a		;6e2c   ; barra de la rafaga: lo pintado
	ld a,(0c880h)		;6e2f   ; barra de la rafaga: casilla
	cp 004h		;6e32   ; barra de la rafaga: casilla: llega a 0x04?
	jr c,pinta_carga_6E38		;6e34
	ld a,003h		;6e36
pinta_carga_6E38:
	cp 0ffh		;6e38
	jr nz,pinta_carga_6E3D		;6e3a
	xor a			;6e3c
pinta_carga_6E3D:
	ld (0c880h),a		;6e3d   ; barra de la rafaga: casilla
	ld b,000h		;6e40
	ld c,a			;6e42
	or a			;6e43
	sla c		;6e44   ; x2
	sla c		;6e46   ; x4
	sla c		;6e48   ; x8
	ld hl,00a78h		;6e4a   ; formas: tercio 2, caracter 4F
	add hl,bc			;6e4d
	ld d,h			;6e4e
	ld e,l			;6e4f
	ld hl,0aa7eh		;6e50   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x1C8
	ld b,000h		;6e53
	ld a,(0c87fh)		;6e55   ; barra de la rafaga: lo pintado
	ld c,a			;6e58
	sla c		;6e59   ; x2
	sla c		;6e5b   ; x4
	sla c		;6e5d   ; x8
	add hl,bc			;6e5f
	or a			;6e60   ; barra de la rafaga: lo pintado: 0?
	jr nz,pinta_carga_6E66		;6e61
	ld hl,0a8feh		;6e63   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x48
pinta_carga_6E66:
	ld bc,00008h		;6e66
	call 0005ch		;6e69   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;6e6c
carga_sube:		; Un paso mas de la barra de la rafaga
	ld a,(0c900h)		;6e6d   ; la nave estalla
	dec a			;6e70   ; la nave estalla: 1?
	jr z,carga_sube_6E90		;6e71
	ld hl,0c87eh		;6e73   ; barra de la rafaga: paso
	inc (hl)			;6e76   ; barra de la rafaga: paso: uno mas
	ld a,(hl)			;6e77   ; barra de la rafaga: paso
	cp 004h		;6e78   ; barra de la rafaga: paso: llega a 0x04?
	jr c,carga_sube_6E90		;6e7a
	ld a,(0c880h)		;6e7c   ; barra de la rafaga: casilla
	cp 003h		;6e7f   ; barra de la rafaga: casilla: es 0x03?
	jr z,carga_sube_6E8E		;6e81
	ld (hl),000h		;6e83
	ld a,(0c880h)		;6e85   ; barra de la rafaga: casilla
	inc a			;6e88
	ld (0c880h),a		;6e89   ; barra de la rafaga: casilla
	jr carga_sube_6E90		;6e8c
carga_sube_6E8E:
	ld (hl),003h		;6e8e
carga_sube_6E90:
	ret			;6e90
carga_baja:		; Sin llamar: un paso menos
	ld hl,0c87eh		;6e91   ; barra de la rafaga: paso
	dec (hl)			;6e94   ; barra de la rafaga: paso: uno menos
	ld a,(hl)			;6e95   ; barra de la rafaga: paso
	cp 0ffh		;6e96   ; barra de la rafaga: paso: es 0xFF?
	jr nz,carga_baja_6EAD		;6e98
	ld a,(0c880h)		;6e9a   ; barra de la rafaga: casilla
	or a			;6e9d   ; barra de la rafaga: casilla: 0?
	jr z,carga_baja_6EAB		;6e9e
	ld (hl),003h		;6ea0
	ld a,(0c880h)		;6ea2   ; barra de la rafaga: casilla
	dec a			;6ea5
	ld (0c880h),a		;6ea6   ; barra de la rafaga: casilla
	jr carga_baja_6EAD		;6ea9
carga_baja_6EAB:
	ld (hl),000h		;6eab
carga_baja_6EAD:
	ret			;6ead
carga:		; Delante del jefe, la barra sube un paso cada dos vueltas
	ld a,(0c89eh)		;6eae   ; el jefe esta
	dec a			;6eb1   ; el jefe esta: 1?
	jr nz,carga_6EC5		;6eb2
	ld a,(0c8e7h)		;6eb4   ; lo que falta para que suba la rafaga
	dec a			;6eb7
	ld (0c8e7h),a		;6eb8   ; lo que falta para que suba la rafaga
	jr nz,carga_6EC5		;6ebb
	ld a,002h		;6ebd
	ld (0c8e7h),a		;6ebf   ; lo que falta para que suba la rafaga
	call carga_sube		;6ec2   ; un paso mas de la barra de la rafaga
carga_6EC5:
	ret			;6ec5
pinta_escudo:		; La barra del escudo
	ld a,(0c881h)		;6ec6   ; escudo: paso
	ld b,a			;6ec9
	ld a,(0c882h)		;6eca   ; escudo: lo pintado
	sub b			;6ecd
	ret z			;6ece
	ld a,(0c881h)		;6ecf   ; escudo: paso
	ld (0c882h),a		;6ed2   ; escudo: lo pintado
	ld a,(0c883h)		;6ed5   ; escudo: casilla
	cp 004h		;6ed8   ; escudo: casilla: llega a 0x04?
	jr c,pinta_escudo_6EDE		;6eda
	ld a,003h		;6edc
pinta_escudo_6EDE:
	cp 0ffh		;6ede
	jr nz,pinta_escudo_6EE3		;6ee0
	xor a			;6ee2
pinta_escudo_6EE3:
	ld (0c883h),a		;6ee3   ; escudo: casilla
	ld b,000h		;6ee6
	ld c,a			;6ee8
	or a			;6ee9
	sla c		;6eea   ; x2
	sla c		;6eec   ; x4
	sla c		;6eee   ; x8
	ld hl,00a98h		;6ef0   ; formas: tercio 2, caracter 53
	add hl,bc			;6ef3
	ld d,h			;6ef4
	ld e,l			;6ef5
	ld hl,0aa7eh		;6ef6   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x1C8
	ld b,000h		;6ef9
	ld a,(0c882h)		;6efb   ; escudo: lo pintado
	ld c,a			;6efe
	sla c		;6eff   ; x2
	sla c		;6f01   ; x4
	sla c		;6f03   ; x8
	add hl,bc			;6f05
	or a			;6f06   ; escudo: lo pintado: 0?
	jr nz,pinta_escudo_6F0C		;6f07
	ld hl,0a8feh		;6f09   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x48
pinta_escudo_6F0C:
	ld bc,00008h		;6f0c
	call 0005ch		;6f0f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;6f12
escudo_lleno:		; La barra, entera
	ld hl,00a98h		;6f13   ; formas: tercio 2, caracter 53
	ld bc,00020h		;6f16
	ld a,0ffh		;6f19
	jp 00056h		;6f1b   ; BIOS FILVRM - Fills VRAM with value | FILVRM
escudo_sube:		; Un paso mas de escudo
	ld hl,0c881h		;6f1e   ; escudo: paso
	inc (hl)			;6f21   ; escudo: paso: uno mas
	ld a,(hl)			;6f22   ; escudo: paso
	cp 004h		;6f23   ; escudo: paso: llega a 0x04?
	jr c,escudo_sube_6F3B		;6f25
	ld a,(0c883h)		;6f27   ; escudo: casilla
	cp 003h		;6f2a   ; escudo: casilla: es 0x03?
	jr z,escudo_sube_6F39		;6f2c
	ld (hl),000h		;6f2e
	ld a,(0c883h)		;6f30   ; escudo: casilla
	inc a			;6f33
	ld (0c883h),a		;6f34   ; escudo: casilla
	jr escudo_sube_6F3B		;6f37
escudo_sube_6F39:
	ld (hl),003h		;6f39
escudo_sube_6F3B:
	ret			;6f3b
escudo_baja:		; Un paso menos
	ld hl,0c881h		;6f3c   ; escudo: paso
	dec (hl)			;6f3f   ; escudo: paso: uno menos
	ld a,(hl)			;6f40   ; escudo: paso
	cp 0ffh		;6f41   ; escudo: paso: es 0xFF?
	jr nz,escudo_baja_6F58		;6f43
	ld a,(0c883h)		;6f45   ; escudo: casilla
	or a			;6f48   ; escudo: casilla: 0?
	jr z,escudo_baja_6F56		;6f49
	ld (hl),003h		;6f4b
	ld a,(0c883h)		;6f4d   ; escudo: casilla
	dec a			;6f50
	ld (0c883h),a		;6f51   ; escudo: casilla
	jr escudo_baja_6F58		;6f54
escudo_baja_6F56:
	ld (hl),000h		;6f56
escudo_baja_6F58:
	ret			;6f58
pinta_barra_jefe:		; La barra del jefe
	ld a,(0c8e8h)		;6f59   ; barra del jefe: paso
	ld b,a			;6f5c
	ld a,(0c8eah)		;6f5d   ; barra del jefe: lo pintado
	sub b			;6f60
	ret z			;6f61
	ld a,(0c8e8h)		;6f62   ; barra del jefe: paso
	ld (0c8eah),a		;6f65   ; barra del jefe: lo pintado
	ld a,(0c8e9h)		;6f68   ; barra del jefe: casilla
	cp 004h		;6f6b   ; barra del jefe: casilla: llega a 0x04?
	jr c,pinta_barra_jefe_6F71		;6f6d
	ld a,003h		;6f6f
pinta_barra_jefe_6F71:
	cp 0ffh		;6f71
	jr nz,pinta_barra_jefe_6F76		;6f73
	xor a			;6f75
pinta_barra_jefe_6F76:
	ld (0c8e9h),a		;6f76   ; barra del jefe: casilla
	ld b,000h		;6f79
	ld c,a			;6f7b
	or a			;6f7c
	sla c		;6f7d   ; x2
	sla c		;6f7f   ; x4
	sla c		;6f81   ; x8
	ld hl,00ad8h		;6f83   ; formas: tercio 2, caracter 5B
	add hl,bc			;6f86
	ld d,h			;6f87
	ld e,l			;6f88
	ld hl,0aa7eh		;6f89   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x1C8
	ld b,000h		;6f8c
	ld a,(0c8eah)		;6f8e   ; barra del jefe: lo pintado
	ld c,a			;6f91
	sla c		;6f92   ; x2
	sla c		;6f94   ; x4
	sla c		;6f96   ; x8
	add hl,bc			;6f98
	or a			;6f99   ; barra del jefe: lo pintado: 0?
	jr nz,pinta_barra_jefe_6F9F		;6f9a
	ld hl,0a8feh		;6f9c   ; las piezas de los marcos, los avisos, los nombres y las barras, +0x48
pinta_barra_jefe_6F9F:
	ld bc,00008h		;6f9f
	call 0005ch		;6fa2   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;6fa5
jefe_sube:		; Sin llamar: un paso mas del jefe
	ld hl,0c8e8h		;6fa6   ; barra del jefe: paso
	inc (hl)			;6fa9   ; barra del jefe: paso: uno mas
	ld a,(hl)			;6faa   ; barra del jefe: paso
	cp 004h		;6fab   ; barra del jefe: paso: llega a 0x04?
	jr c,jefe_sube_6FC3		;6fad
	ld a,(0c8e9h)		;6faf   ; barra del jefe: casilla
	cp 004h		;6fb2   ; barra del jefe: casilla: es 0x04?
	jr z,jefe_sube_6FC1		;6fb4
	ld (hl),000h		;6fb6
	ld a,(0c8e9h)		;6fb8   ; barra del jefe: casilla
	inc a			;6fbb
	ld (0c8e9h),a		;6fbc   ; barra del jefe: casilla
	jr jefe_sube_6FC3		;6fbf
jefe_sube_6FC1:
	ld (hl),003h		;6fc1
jefe_sube_6FC3:
	ret			;6fc3
jefe_baja:		; Un paso menos
	ld hl,0c8e8h		;6fc4   ; barra del jefe: paso
	dec (hl)			;6fc7   ; barra del jefe: paso: uno menos
	ld a,(hl)			;6fc8   ; barra del jefe: paso
	cp 0ffh		;6fc9   ; barra del jefe: paso: es 0xFF?
	jr nz,jefe_baja_6FE0		;6fcb
	ld a,(0c8e9h)		;6fcd   ; barra del jefe: casilla
	or a			;6fd0   ; barra del jefe: casilla: 0?
	jr z,jefe_baja_6FDE		;6fd1
	ld (hl),003h		;6fd3
	ld a,(0c8e9h)		;6fd5   ; barra del jefe: casilla
	dec a			;6fd8
	ld (0c8e9h),a		;6fd9   ; barra del jefe: casilla
	jr jefe_baja_6FE0		;6fdc
jefe_baja_6FDE:
	ld (hl),000h		;6fde
jefe_baja_6FE0:
	ret			;6fe0
vida_menos:		; Borra una nave del panel
	ld a,(0c833h)		;6fe1   ; vidas
	dec a			;6fe4   ; vidas: 1?
	or a			;6fe5   ; vidas: 0?
	jr z,$+10		;6fe6
	call sitio_vida		;6fe8   ; donde va la nave A del panel
	call caracteres		;6feb   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_6fee: detras del call: "9/"
;   0x6fee..0x6ff0  (2 bytes)
DATA_pegado_6fee:
	defb 039h,000h	; 6fee

; ======================================================================
; CODIGO 0x6ff0..0x6ffa  (10 bytes)
; ======================================================================


vida_menos_6FF0:
	ret			;6ff0
vida_mas:		; Pinta otra, hasta trece
	ld a,(0c833h)		;6ff1   ; vidas
	call sitio_vida		;6ff4   ; donde va la nave A del panel
	call caracteres		;6ff7   ; los caracteres de detras del call, tal cual

; ----------------------------------------------------------------------
; DATOS pegado_6ffa: detras del call: ":/"
;   0x6ffa..0x6ffc  (2 bytes)
DATA_pegado_6ffa:
	defb 03ah,000h	; 6ffa

; ======================================================================
; CODIGO 0x6ffc..0x7011  (21 bytes)
; ======================================================================


	ld a,(0c833h)		;6ffc   ; vidas
	inc a			;6fff
	cp 00eh		;7000   ; vidas: llega a 0x0E?
	jr c,vida_mas_7006		;7002
	ld a,00dh		;7004
vida_mas_7006:
	ld (0c833h),a		;7006   ; vidas
	ret			;7009
sitio_vida:		; Donde va la nave A del panel: dos filas de seis
	cp 00ch		;700a
	jr c,$+7		;700c
	call situa		;700e   ; fila 8, columna 30

; ----------------------------------------------------------------------
; DATOS pegado_7011: detras del call: "//"
;   0x7011..0x7013  (2 bytes)
DATA_pegado_7011:
	defb 008h,01eh	; 7011

; ======================================================================
; CODIGO 0x7013..0x701a  (7 bytes)
; ======================================================================


sitio_vida_7013:
	cp 00bh		;7013
	jr nz,$+7		;7015
	call situa		;7017   ; fila 8, columna 29

; ----------------------------------------------------------------------
; DATOS pegado_701a: detras del call: "//"
;   0x701a..0x701c  (2 bytes)
DATA_pegado_701a:
	defb 008h,01dh	; 701a

; ======================================================================
; CODIGO 0x701c..0x7023  (7 bytes)
; ======================================================================


sitio_vida_701C:
	cp 00ah		;701c
	jr nz,$+7		;701e
	call situa		;7020   ; fila 8, columna 28

; ----------------------------------------------------------------------
; DATOS pegado_7023: detras del call: "//"
;   0x7023..0x7025  (2 bytes)
DATA_pegado_7023:
	defb 008h,01ch	; 7023

; ======================================================================
; CODIGO 0x7025..0x702c  (7 bytes)
; ======================================================================


sitio_vida_7025:
	cp 009h		;7025
	jr nz,$+7		;7027
	call situa		;7029   ; fila 8, columna 27

; ----------------------------------------------------------------------
; DATOS pegado_702c: detras del call: "//"
;   0x702c..0x702e  (2 bytes)
DATA_pegado_702c:
	defb 008h,01bh	; 702c

; ======================================================================
; CODIGO 0x702e..0x7035  (7 bytes)
; ======================================================================


sitio_vida_702E:
	cp 008h		;702e
	jr nz,$+7		;7030
	call situa		;7032   ; fila 8, columna 26

; ----------------------------------------------------------------------
; DATOS pegado_7035: detras del call: "//"
;   0x7035..0x7037  (2 bytes)
DATA_pegado_7035:
	defb 008h,01ah	; 7035

; ======================================================================
; CODIGO 0x7037..0x703e  (7 bytes)
; ======================================================================


sitio_vida_7037:
	cp 007h		;7037
	jr nz,$+7		;7039
	call situa		;703b   ; fila 8, columna 25

; ----------------------------------------------------------------------
; DATOS pegado_703e: detras del call: "//"
;   0x703e..0x7040  (2 bytes)
DATA_pegado_703e:
	defb 008h,019h	; 703e

; ======================================================================
; CODIGO 0x7040..0x7047  (7 bytes)
; ======================================================================


sitio_vida_7040:
	cp 006h		;7040
	jr nz,$+7		;7042
	call situa		;7044   ; fila 7, columna 30

; ----------------------------------------------------------------------
; DATOS pegado_7047: detras del call: "//"
;   0x7047..0x7049  (2 bytes)
DATA_pegado_7047:
	defb 007h,01eh	; 7047

; ======================================================================
; CODIGO 0x7049..0x7050  (7 bytes)
; ======================================================================


sitio_vida_7049:
	cp 005h		;7049
	jr nz,$+7		;704b
	call situa		;704d   ; fila 7, columna 29

; ----------------------------------------------------------------------
; DATOS pegado_7050: detras del call: "//"
;   0x7050..0x7052  (2 bytes)
DATA_pegado_7050:
	defb 007h,01dh	; 7050

; ======================================================================
; CODIGO 0x7052..0x7059  (7 bytes)
; ======================================================================


sitio_vida_7052:
	cp 004h		;7052
	jr nz,$+7		;7054
	call situa		;7056   ; fila 7, columna 28

; ----------------------------------------------------------------------
; DATOS pegado_7059: detras del call: "//"
;   0x7059..0x705b  (2 bytes)
DATA_pegado_7059:
	defb 007h,01ch	; 7059

; ======================================================================
; CODIGO 0x705b..0x7062  (7 bytes)
; ======================================================================


sitio_vida_705B:
	cp 003h		;705b
	jr nz,$+7		;705d
	call situa		;705f   ; fila 7, columna 27

; ----------------------------------------------------------------------
; DATOS pegado_7062: detras del call: "//"
;   0x7062..0x7064  (2 bytes)
DATA_pegado_7062:
	defb 007h,01bh	; 7062

; ======================================================================
; CODIGO 0x7064..0x706b  (7 bytes)
; ======================================================================


sitio_vida_7064:
	cp 002h		;7064
	jr nz,$+7		;7066
	call situa		;7068   ; fila 7, columna 26

; ----------------------------------------------------------------------
; DATOS pegado_706b: detras del call: "//"
;   0x706b..0x706d  (2 bytes)
DATA_pegado_706b:
	defb 007h,01ah	; 706b

; ======================================================================
; CODIGO 0x706d..0x7074  (7 bytes)
; ======================================================================


sitio_vida_706D:
	cp 001h		;706d
	jr nz,$+7		;706f
	call situa		;7071   ; fila 7, columna 25

; ----------------------------------------------------------------------
; DATOS pegado_7074: detras del call: "//"
;   0x7074..0x7076  (2 bytes)
DATA_pegado_7074:
	defb 007h,019h	; 7074

; ======================================================================
; CODIGO 0x7076..0x707f  (9 bytes)
; ======================================================================


sitio_vida_7076:
	ret			;7076
rotulo_fase:		; STAGE y ROUND con sus numeros, y a contar 255 vueltas
	ld a,(0c89dh)		;7077   ; entra el jefe
	dec a			;707a   ; entra el jefe: 1?
	ret z			;707b
	call texto_en		;707c   ; en la fila 15, columna 23

; ----------------------------------------------------------------------
; DATOS pegado_707f: detras del call: "//STAGE /"
;   0x707f..0x7088  (9 bytes)
DATA_pegado_707f:
	defb 00fh,017h,053h,054h,041h,047h,045h,020h,000h	; 707f  ..STAGE .

; ======================================================================
; CODIGO 0x7088..0x708b  (3 bytes)
; ======================================================================


	call texto_en		;7088   ; en la fila 16, columna 23

; ----------------------------------------------------------------------
; DATOS pegado_708b: detras del call: "//ROUND /"
;   0x708b..0x7094  (9 bytes)
DATA_pegado_708b:
	defb 010h,017h,052h,04fh,055h,04eh,044h,020h,000h	; 708b  ..ROUND .

; ======================================================================
; CODIGO 0x7094..0x7097  (3 bytes)
; ======================================================================


	call situa		;7094   ; fila 15, columna 29

; ----------------------------------------------------------------------
; DATOS pegado_7097: detras del call: "//"
;   0x7097..0x7099  (2 bytes)
DATA_pegado_7097:
	defb 00fh,01dh	; 7097

; ======================================================================
; CODIGO 0x7099..0x70af  (22 bytes)
; ======================================================================


	ld hl,0c8fbh		;7099   ; fase, 0 a 5
	inc (hl)			;709c   ; fase, 0 a 5: uno mas
	call a_dos_cifras		;709d   ; el byte de
	ld hl,0c93eh		;70a0   ; cifras
	ld b,002h		;70a3
	call escribe_cifras		;70a5   ; B cifras de HL, con espacios en vez de los ceros de delante
	ld hl,0c8fbh		;70a8   ; fase, 0 a 5
	dec (hl)			;70ab   ; fase, 0 a 5: uno menos
	call situa		;70ac   ; fila 16, columna 29

; ----------------------------------------------------------------------
; DATOS pegado_70af: detras del call: "//"
;   0x70af..0x70b1  (2 bytes)
DATA_pegado_70af:
	defb 010h,01dh	; 70af

; ======================================================================
; CODIGO 0x70b1..0x70cd  (28 bytes)
; ======================================================================


	ld hl,0c8fdh		;70b1   ; vuelta
	call a_dos_cifras		;70b4   ; el byte de
	ld hl,0c93eh		;70b7   ; cifras
	ld b,002h		;70ba
	call escribe_cifras		;70bc   ; B cifras de HL, con espacios en vez de los ceros de delante
	ld a,001h		;70bf
	ld (0c885h),a		;70c1   ; hay rotulo de fase
	ld a,0ffh		;70c4
	ld (0c886h),a		;70c6   ; lo que le queda al rotulo
	ret			;70c9
borra_rotulo_fase:		; Los borra
	call texto_en		;70ca   ; en la fila 15, columna 23

; ----------------------------------------------------------------------
; DATOS pegado_70cd: detras del call: "//        /"
;   0x70cd..0x70d8  (11 bytes)
DATA_pegado_70cd:
	defb 00fh,017h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; 70cd  ..        .

; ======================================================================
; CODIGO 0x70d8..0x70db  (3 bytes)
; ======================================================================


	call texto_en		;70d8   ; en la fila 16, columna 23

; ----------------------------------------------------------------------
; DATOS pegado_70db: detras del call: "//        /"
;   0x70db..0x70e6  (11 bytes)
DATA_pegado_70db:
	defb 010h,017h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; 70db  ..        .

; ======================================================================
; CODIGO 0x70e6..0x71ae  (200 bytes)
; ======================================================================


	xor a			;70e6
	ld (0c885h),a		;70e7   ; hay rotulo de fase
	ret			;70ea
cuenta_rotulo:		; Una vuelta menos para borrarlos
	ld a,(0c885h)		;70eb   ; hay rotulo de fase
	dec a			;70ee   ; hay rotulo de fase: 1?
	jr nz,cuenta_rotulo_70FA		;70ef
	ld a,(0c886h)		;70f1   ; lo que le queda al rotulo
	dec a			;70f4   ; lo que le queda al rotulo: 1?
	jr z,$-43		;70f5
	ld (0c886h),a		;70f7   ; lo que le queda al rotulo
cuenta_rotulo_70FA:
	ret			;70fa

; ----------------------------------------------------------------------
; ===== PEDIR SONIDO =====
; ----------------------------------------------------------------------
calla:		; 0xFF: silencio
	ld a,0ffh		;70fb
	jp pide_sonido		;70fd   ; lo que se pida en A lo hace la interrupcion
suena:		; Pide el sonido A, salvo en la demostracion
	push hl			;7100   ; se guarda
	ld hl,0c835h		;7101   ; 1: demostracion
	inc (hl)			;7104   ; 1: demostracion: uno mas
	dec (hl)			;7105   ; 1: demostracion: uno menos
	call z,pide_sonido		;7106   ; lo que se pida en A lo hace la interrupcion
	pop hl			;7109
	ret			;710a
espera_musica:		; Sin llamar: espera a que una musica empiece y acabe
	call suena_musica		;710b   ; acarreo si suena una musica
	jr nc,espera_musica		;710e
espera_musica_7110:
	call suena_musica		;7110   ; acarreo si suena una musica
	jr c,espera_musica_7110		;7113
	ret			;7115
musica_fase:		; La 0x85, o la 0x86 si esta el jefe
	ld a,(0c89eh)		;7116   ; el jefe esta
	or a			;7119   ; el jefe esta: 0?
	jr nz,musica_fase_7120		;711a
	ld a,085h		;711c
	jr musica_fase_7122		;711e
musica_fase_7120:
	ld a,086h		;7120   ; sonido 0x86
musica_fase_7122:
	jr suena		;7122
descomprime:		; De HL a DE: 1 n v repite v n veces y 1 0 0 acaba; lo demas, tal cual
	ld a,(hl)			;7124
	inc hl			;7125
	cp 001h		;7126   ; un 1: repetido
	jr z,descomprime_7130		;7128
	ex de,hl			;712a
	ld (hl),a			;712b   ; tal cual
	inc hl			;712c
	ex de,hl			;712d
descomprime_712E:
	jr descomprime		;712e   ; y sigue
descomprime_7130:
	ld a,(hl)			;7130   ; el valor
	inc hl			;7131
	ld c,a			;7132
	ld a,(hl)			;7133   ; cuantas veces
	inc hl			;7134
	ld b,a			;7135
	or c			;7136   ; 1 0 0 acaba
	ret z			;7137
	ld a,c			;7138
	ex de,hl			;7139
descomprime_713A:
	ld (hl),a			;713a   ; cada uno
	inc hl			;713b
	djnz descomprime_713A		;713c
	ex de,hl			;713e
	jr descomprime_712E		;713f

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; En lugar de la de la BIOS: cambia de tabla de sprites, llama a H.TIMI y vuelve sin leer el teclado
	di			;7141   ; sin que la interrupcion toque el VDP
	ld c,099h		;7142   ; el estado del VDP
	in a,(c)		;7144
	and 080h		;7146   ; es la de la pantalla?
	ei			;7148
	jr z,interrupcion_vuelve		;7149
	di			;714b   ; sin que la interrupcion toque el VDP
	ld a,(0f3e0h)		;714c   ; R#1 sin la interrupcion...
	and 0dfh		;714f
	out (c),a		;7151
	ld (0f3e0h),a		;7153   ; copia de R#1
	ld a,081h		;7156
	out (c),a		;7158
	ei			;715a
	ld a,(0d397h)		;715b   ; en que tabla de sprites se escribe
	or a			;715e   ; en que tabla de sprites se escribe: 0?
	jr z,interrupcion_7165		;715f
	ld a,038h		;7161   ; R#5: la tabla de 0x1C00...
	jr interrupcion_7167		;7163
interrupcion_7165:
	ld a,03ch		;7165   ; ...o la de 0x1E00
interrupcion_7167:
	out (c),a		;7167
	ld a,085h		;7169
	out (c),a		;716b
	call 0fd9fh		;716d   ; H.TIMI: el sonido
	ld c,099h		;7170
	di			;7172   ; sin que la interrupcion toque el VDP
	ld a,(0f3e0h)		;7173   ; ...y otra vez con ella
	or 020h		;7176
	out (c),a		;7178
	ld (0f3e0h),a		;717a   ; copia de R#1
	ld a,081h		;717d
	out (c),a		;717f
	ei			;7181
interrupcion_vuelve:		; Los registros que ha guardado la BIOS, y vuelve
	pop ix		;7182
	pop iy		;7184   ; en el orden de la BIOS
	pop af			;7186
	pop bc			;7187
	pop de			;7188
	pop hl			;7189
	ex af,af'			;718a   ; y los otros
	exx			;718b
	pop af			;718c
	pop bc			;718d
	pop de			;718e
	pop hl			;718f
	ret			;7190   ; vuelve al juego, no a la BIOS
a_tabla_oculta:		; Prepara la VRAM en HL, en la tabla que no se ve
	push af			;7191   ; se guarda
	ld a,(0d397h)		;7192   ; en que tabla de sprites se escribe
	or a			;7195   ; en que tabla de sprites se escribe: 0?
	jr z,a_tabla_oculta_719A		;7196
	set 1,h		;7198
a_tabla_oculta_719A:
	pop af			;719a
	jp 00053h		;719b   ; BIOS SETWRT - Enables VDP to write | SETWRT
de_tabla_oculta:		; Sin llamar: lo mismo para leer
	push af			;719e   ; se guarda
	ld a,(0d397h)		;719f   ; en que tabla de sprites se escribe
	or a			;71a2   ; en que tabla de sprites se escribe: 0?
	jr z,de_tabla_oculta_71A7		;71a3
	set 1,h		;71a5
de_tabla_oculta_71A7:
	pop af			;71a7
	jp 00050h		;71a8   ; BIOS SETRD - Enables VDP to read | SETRD
borra_avisos:		; ALART, ITEM y el nombre, en blanco
	call caracteres_en		;71ab   ; en la fila 18, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_71ae: detras del call: "//:;;;;</"
;   0x71ae..0x71b7  (9 bytes)
DATA_pegado_71ae:
	defb 012h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 71ae  ..:;;;;<.

; ======================================================================
; CODIGO 0x71b7..0x71ba  (3 bytes)
; ======================================================================


	call caracteres_en		;71b7   ; en la fila 20, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_71ba: detras del call: "//:;;;;</"
;   0x71ba..0x71c3  (9 bytes)
DATA_pegado_71ba:
	defb 014h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 71ba  ..:;;;;<.

; ======================================================================
; CODIGO 0x71c3..0x71c6  (3 bytes)
; ======================================================================


	call caracteres_en		;71c3   ; en la fila 22, columna 24

; ----------------------------------------------------------------------
; DATOS pegado_71c6: detras del call: "//:;;;;</"
;   0x71c6..0x71cf  (9 bytes)
DATA_pegado_71c6:
	defb 016h,018h,03ah,03bh,03bh,03bh,03bh,03ch,000h	; 71c6  ..:;;;;<.

; ======================================================================
; CODIGO 0x71cf..0x730f  (320 bytes)
; ======================================================================


	ret			;71cf

; ----------------------------------------------------------------------
; ===== LOS COLORES DEL JEFE =====
; ----------------------------------------------------------------------
jefe_colores:		; Los colores comprimidos del jefe de esta fase, su fondo y su tabla de cambios
	ld hl,0c8fbh		;71d0   ; fase, 0 a 5
	ld a,(hl)			;71d3   ; fase, 0 a 5
	ld hl,0c8e1h		;71d4   ; los colores del jefe
	cp 001h		;71d7   ; fase, 0 a 5: es 0x01?
	jr nz,jefe_colores_71E8		;71d9
	ld de,0ab88h		;71db   ; los colores del jefe 1
	push hl			;71de
	ld hl,0c8e6h		;71df   ; color de fondo del jefe
	ld (hl),050h		;71e2
	pop hl			;71e4
	ld bc,0730fh		;71e5
jefe_colores_71E8:
	cp 003h		;71e8
	jr nz,jefe_colores_71F9		;71ea
	ld de,0ac37h		;71ec   ; los del jefe 2
	push hl			;71ef
	ld hl,0c8e6h		;71f0   ; color de fondo del jefe
	ld (hl),000h		;71f3
	pop hl			;71f5
	ld bc,0731fh		;71f6
jefe_colores_71F9:
	cp 005h		;71f9
	jr nz,jefe_colores_720A		;71fb
	ld de,0ad15h		;71fd   ; los del jefe 3
	push hl			;7200
	ld hl,0c8e6h		;7201   ; color de fondo del jefe
	ld (hl),0a0h		;7204
	pop hl			;7206
	ld bc,0732fh		;7207
jefe_colores_720A:
	ld a,e			;720a
	ld (hl),a			;720b
	inc hl			;720c
	ld a,d			;720d
	ld (hl),a			;720e
	inc hl			;720f
	ld a,(0c8e6h)		;7210   ; color de fondo del jefe
	ld (hl),a			;7213
	ld hl,0c8e4h		;7214   ; la tabla de cambio de colores
	ld a,c			;7217
	ld (hl),a			;7218   ; a la tabla de cambio de colores
	inc hl			;7219
	ld a,b			;721a
	ld (hl),a			;721b
	ret			;721c
jefe_pinta:		; Pinta al jefe con sus colores
	ld bc,001f0h		;721d
	ld hl,0c8e1h		;7220   ; los colores del jefe
	ld a,(hl)			;7223   ; los colores del jefe
	inc hl			;7224
	ld e,a			;7225
	ld a,(hl)			;7226
	inc hl			;7227
	ld d,a			;7228
	ld a,(hl)			;7229
	push de			;722a
	push bc			;722b
	push af			;722c
	srl a		;722d   ; la mitad alta
	srl a		;722f
	srl a		;7231
	srl a		;7233
	or 090h		;7235
	ld hl,02610h		;7237   ; colores: tercio 1, caracter C2
	push af			;723a
	push bc			;723b
	call 00056h		;723c   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop bc			;723f
	pop af			;7240
	ld hl,02e10h		;7241   ; colores: tercio 2, caracter C2
	push bc			;7244
	call 00056h		;7245   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop bc			;7248
	pop af			;7249
	pop bc			;724a
	pop de			;724b
	ld hl,02610h		;724c   ; colores: tercio 1, caracter C2
	push af			;724f
	push de			;7250
	push bc			;7251
	call colores_fondo		;7252   ; colores comprimidos con el fondo cambiado
	pop bc			;7255
	pop de			;7256
	pop af			;7257
	ld hl,02e10h		;7258   ; colores: tercio 2, caracter C2
	call colores_fondo		;725b   ; colores comprimidos con el fondo cambiado
	ret			;725e
jefe_repinta:		; Lo pinta con los colores cambiados por la tabla: el ultimo cuarto de la barra
	ld bc,001f0h		;725f
	ld hl,0c8e1h		;7262   ; los colores del jefe
	ld a,(hl)			;7265   ; los colores del jefe
	inc hl			;7266
	ld e,a			;7267
	ld a,(hl)			;7268
	inc hl			;7269
	ld d,a			;726a
	ld a,(hl)			;726b
	ld hl,02610h		;726c   ; colores: tercio 1, caracter C2
	push af			;726f
	push de			;7270
	call colores_jefe		;7271   ; colores comprimidos, pasando la tinta por la tabla de 0xC8E4
	pop de			;7274
	pop af			;7275
	ld hl,02e10h		;7276   ; colores: tercio 2, caracter C2
	call colores_jefe		;7279   ; colores comprimidos, pasando la tinta por la tabla de 0xC8E4
	ret			;727c
colores_jefe:		; Colores comprimidos, pasando la tinta por la tabla de 0xC8E4
	push af			;727d   ; se guarda
	call 00053h		;727e   ; BIOS SETWRT - Enables VDP to write | SETWRT
	pop af			;7281
	ld hl,0c8e1h		;7282   ; los colores del jefe
	ld a,(hl)			;7285   ; los colores del jefe
	inc hl			;7286
	ld c,a			;7287
	ld a,(hl)			;7288
	inc hl			;7289
	ld b,a			;728a
	ld a,(hl)			;728b
	ld h,b			;728c
	ld l,c			;728d
	ld c,a			;728e
	srl c		;728f   ; la mitad alta
	srl c		;7291
	srl c		;7293
	srl c		;7295
	ld hl,0c8e4h		;7297   ; la tabla de cambio de colores
	ld a,(hl)			;729a   ; la tabla de cambio de colores
	inc hl			;729b
	ld h,(hl)			;729c
	ld l,a			;729d   ; en HL
colores_jefe_729E:
	ld a,(de)			;729e
	inc de			;729f
	or a			;72a0
	jr nz,colores_jefe_72A4		;72a1
	ret			;72a3
colores_jefe_72A4:
	cp 001h		;72a4
	jr nz,colores_jefe_72AD		;72a6
	call colores_jefe_repite		;72a8   ; lo mismo, repetido
	jr colores_jefe_72B0		;72ab
colores_jefe_72AD:
	call colores_jefe_uno		;72ad   ; lo mismo, una vez
colores_jefe_72B0:
	jr colores_jefe_729E		;72b0
colores_jefe_repite:		; Lo mismo, repetido
	ld a,(de)			;72b2
	inc de			;72b3
	ld b,a			;72b4
	and 00fh		;72b5
	or a			;72b7
	jr nz,colores_jefe_repite_72BE		;72b8
	ld a,b			;72ba   ; quedan?
	or c			;72bb
	jr colores_jefe_repite_72BF		;72bc
colores_jefe_repite_72BE:
	ld a,b			;72be
colores_jefe_repite_72BF:
	push af			;72bf   ; se guarda
	ld a,(de)			;72c0
	inc de			;72c1
	ld b,a			;72c2
	pop af			;72c3
	push hl			;72c4
	push bc			;72c5
	push af			;72c6
	and 0f0h		;72c7
	srl a		;72c9   ; la mitad alta
	srl a		;72cb
	srl a		;72cd
	srl a		;72cf
	ld b,000h		;72d1
	ld c,a			;72d3
	add hl,bc			;72d4
	ld a,(hl)			;72d5
	ld b,a			;72d6
	pop af			;72d7
	and 00fh		;72d8
	or b			;72da
	pop bc			;72db
	pop hl			;72dc
	di			;72dd   ; sin que la interrupcion toque el VDP
colores_jefe_repite_72DE:
	call a_vram		;72de   ; A por el puerto de datos del VDP
	djnz colores_jefe_repite_72DE		;72e1
	ei			;72e3
	ret			;72e4
colores_jefe_uno:		; Lo mismo, una vez
	di			;72e5   ; sin que la interrupcion toque el VDP
	ld b,a			;72e6
	and 00fh		;72e7
	or a			;72e9
	jr nz,colores_jefe_uno_72F0		;72ea
	ld a,b			;72ec   ; quedan?
	or c			;72ed
	jr colores_jefe_uno_72F1		;72ee
colores_jefe_uno_72F0:
	ld a,b			;72f0
colores_jefe_uno_72F1:
	push hl			;72f1   ; se guarda
	push bc			;72f2
	push af			;72f3
	and 0f0h		;72f4
	srl a		;72f6   ; la mitad alta
	srl a		;72f8
	srl a		;72fa
	srl a		;72fc
	ld b,000h		;72fe
	ld c,a			;7300
	add hl,bc			;7301
	ld a,(hl)			;7302
	ld b,a			;7303
	pop af			;7304
	and 00fh		;7305
	or b			;7307
	pop bc			;7308
	pop hl			;7309
	call a_vram		;730a   ; A por el puerto de datos del VDP
	ei			;730d
	ret			;730e

; ----------------------------------------------------------------------
; DATOS cambio_jefe_1: Los 16 colores del jefe 1 cuando le queda poco
;   0x730f..0x731f  (16 bytes)
DATA_cambio_jefe_1:
	defb 000h,010h,090h,030h,040h,050h,060h,0b0h,080h,090h,0a0h,0b0h,0d0h,0d0h,0e0h,0f0h	; 730f  ...0@P`.........

; ----------------------------------------------------------------------
; DATOS cambio_jefe_2: Los del jefe 2
;   0x731f..0x732f  (16 bytes)
DATA_cambio_jefe_2:
	defb 000h,010h,020h,030h,0d0h,0d0h,060h,070h,080h,090h,0a0h,0b0h,0c0h,0d0h,090h,080h	; 731f  .. 0..`p........

; ----------------------------------------------------------------------
; DATOS cambio_jefe_3: Los del jefe 3
;   0x732f..0x733f  (16 bytes)
DATA_cambio_jefe_3:
	defb 0d0h,0d0h,020h,030h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0c0h,0d0h,090h,080h	; 732f  .. 0@P`p........

; ======================================================================
; CODIGO 0x733f..0x76ea  (939 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA GRABACION =====
; ----------------------------------------------------------------------
lee_grabacion:		; A = los mandos de la vuelta siguiente; acarreo si se han acabado los 4 KB
	ld hl,(0c8f9h)		;733f   ; por donde va la grabacion
	ld a,(hl)			;7342
	inc hl			;7343
	ld de,0ee36h		;7344   ; el final, 0xEE36
	ex de,hl			;7347
	or a			;7348
	sbc hl,de		;7349
	jr nz,lee_grabacion_734F		;734b
	scf			;734d
	ret			;734e
lee_grabacion_734F:
	ld (0c8f9h),de		;734f   ; por donde va la grabacion
	or a			;7353
	ret			;7354
graba_mandos:		; Apunta los mandos de esta vuelta, si caben
	ld hl,(0c8f9h)		;7355   ; por donde va la grabacion
	ld (hl),a			;7358
	inc hl			;7359
	ld de,0ee36h		;735a   ; el final de la grabacion
	ex de,hl			;735d
	or a			;735e
	sbc hl,de		;735f
	jr nz,graba_mandos_7364		;7361
	dec de			;7363
graba_mandos_7364:
	ld (0c8f9h),de		;7364   ; por donde va la grabacion
	ret			;7368

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO =====
; ----------------------------------------------------------------------
suena_musica:		; Acarreo si suena una musica
	push af			;7369   ; se guarda
	ld a,(0dd16h)		;736a   ; suena la musica
	or a			;736d   ; suena la musica: 0?
	jr z,suena_musica_7373		;736e
	pop af			;7370
	scf			;7371
	ret			;7372
suena_musica_7373:
	pop af			;7373
	or a			;7374
	ret			;7375
empieza_sonido:		; Las variables a cero y el motor en H.TIMI
	push af			;7376   ; se guarda
	push bc			;7377
	push de			;7378
	push hl			;7379
	di			;737a   ; sin que la interrupcion toque el VDP
	ld hl,0dd14h		;737b   ; el efecto que suena, 0xFF si no hay
	ld d,h			;737e
	ld e,l			;737f
	inc de			;7380
	ld (hl),000h		;7381
	ld bc,00121h		;7383
	ldir		;7386   ; copiado
	ld a,0c3h		;7388
	ld hl,pide_sonido_73B7		;738a
	ld (0fda0h),hl		;738d   ; H.TIMI, direccion
	ld (0fd9fh),a		;7390   ; H.TIMI
	ld a,0ffh		;7393
	ld (0dd14h),a		;7395   ; el efecto que suena, 0xFF si no hay
	ei			;7398
	pop hl			;7399
	pop de			;739a
	pop bc			;739b
	pop af			;739c
	ret			;739d
quita_sonido:		; Sin llamar: H.TIMI en `ret`
	push af			;739e   ; se guarda
	push hl			;739f
	di			;73a0   ; sin que la interrupcion toque el VDP
	ld a,0c9h		;73a1
	ld (0fd9fh),a		;73a3   ; H.TIMI
	ei			;73a6
	pop hl			;73a7
	pop af			;73a8
	ret			;73a9
quita_sonido_73AA:
	push af			;73aa   ; se guarda
	ld a,d			;73ab
	out (0a0h),a		;73ac
	ld a,e			;73ae
	out (0a1h),a		;73af
	pop af			;73b1
	ret			;73b2
pide_sonido:		; Lo que se pida en A lo hace la interrupcion
	ld (0dd15h),a		;73b3   ; el sonido pedido
	ret			;73b6
pide_sonido_73B7:
	push af			;73b7   ; se guarda
	push bc			;73b8
	push de			;73b9
	push hl			;73ba
	ld hl,0dd15h		;73bb   ; el sonido pedido
	ld a,(hl)			;73be   ; el sonido pedido
	cp 0ffh		;73bf   ; el sonido pedido: es 0xFF?
	jr z,pide_sonido_73C5		;73c1
	ld (hl),000h		;73c3
pide_sonido_73C5:
	push af			;73c5   ; se guarda
	push hl			;73c6
	call reloj_guion		;73c7   ; un paso del reloj del guion
	pop hl			;73ca
	pop af			;73cb
	call motor		;73cc   ; A
	pop hl			;73cf
	pop de			;73d0
	pop bc			;73d1
	pop af			;73d2
	ret			;73d3
motor:		; A: 0xFF calla, 0 un tic, 1-0x7F empieza un efecto y 0x80 en adelante una musica
	cp 0ffh		;73d4
	jr nz,motor_efecto		;73d6
	call apaga_canal_7626		;73d8   ; silencio
	jp motor_tic_voces_747D		;73db   ; y nada mas
motor_efecto:
	or a			;73de
	jr z,motor_tic		;73df   ; un tic
	bit 7,a		;73e1
	jr nz,motor_musica		;73e3
	ld hl,0dd14h		;73e5   ; 0xDD14: el efecto que suena (0xFF: ninguno)
	cp (hl)			;73e8   ; el mismo que suena?
	jr z,motor_efecto_73EF		;73e9
	cp (hl)			;73eb
	jr nc,motor_efecto_7409		;73ec   ; el numero menor manda: uno mayor no lo corta
	ld (hl),a			;73ee   ; a el efecto que suena, 0xFF si no hay
motor_efecto_73EF:
	dec a			;73ef   ; de 1 en adelante
	ld h,000h		;73f0
	ld l,a			;73f2
	add hl,hl			;73f3   ; dos bytes por efecto
	ld de,07e28h		;73f4   ; la tabla 0x7E28
	add hl,de			;73f7   ; el suyo
	ld e,(hl)			;73f8   ; DE = la palabra de (HL)
	inc hl			;73f9
	ld d,(hl)			;73fa
	ld (0ddebh),de		;73fb   ; 0xDDEB: por donde va el efecto
	ld hl,0dddbh		;73ff   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;7402   ; que suena: bit 0 un efecto, bit 1 una musica
	or 001h		;7403   ; suena un efecto
	ld (hl),a			;7405   ; a que suena: bit 0 un efecto, bit 1 una musica
	call prepara_efecto		;7406   ; las tres voces del efecto
motor_efecto_7409:
	jr motor_tic		;7409
motor_musica:
	push af			;740b   ; se guarda
	call apaga_canal_7626		;740c   ; antes, silencio
	pop af			;740f
	and 07fh		;7410   ; el numero, sin el bit 7
	ld h,000h		;7412
	ld l,a			;7414
	add hl,hl			;7415   ; dos bytes por musica
	ld de,07eceh		;7416   ; la tabla 0x7ECE
	add hl,de			;7419   ; la suya
	ld e,(hl)			;741a   ; DE = la palabra de (HL)
	inc hl			;741b
	ld d,(hl)			;741c
	ld (0dde9h),de		;741d   ; 0xDDE9: por donde va la musica
	ld (0ddedh),de		;7421   ; 0xDDED: el principio de la musica
	ld hl,0dddbh		;7425   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;7428   ; que suena: bit 0 un efecto, bit 1 una musica
	or 002h		;7429   ; suena una musica
	ld (hl),a			;742b   ; a que suena: bit 0 un efecto, bit 1 una musica
	call prepara_musica		;742c   ; las tres voces de la musica
	call apaga_canal_7626		;742f
	xor a			;7432
	ld (0dddah),a		;7433   ; 1: la musica vuelve a empezar
	inc a			;7436
	ld (0dd16h),a		;7437   ; suena la musica
motor_tic:		; Un tic: la musica que acaba y tiene la orden 0xFD vuelve a empezar; luego el efecto, la musica y los volumenes
	ld a,(0dd16h)		;743a   ; 0xDD16: 1: suena una musica
	or a			;743d   ; suena la musica?
	jr nz,motor_tic_efecto		;743e
	ld a,(0dddah)		;7440   ; 0xDDDA: 1: la musica vuelve a empezar
	or a			;7443   ; vuelve a empezar?
	jr z,motor_tic_efecto		;7444
	ld hl,(0ddedh)		;7446   ; el principio
	ld (0dde9h),hl		;7449   ; 0xDDE9: por donde va la musica
	ld hl,0dddbh		;744c   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;744f   ; que suena: bit 0 un efecto, bit 1 una musica
	or 002h		;7450   ; suena una musica
	ld (hl),a			;7452   ; a que suena: bit 0 un efecto, bit 1 una musica
	ld a,001h		;7453
	ld (0dd16h),a		;7455   ; 0xDD16: 1: suena una musica
	call prepara_musica		;7458   ; las voces
motor_tic_efecto:
	ld a,(0dddbh)		;745b   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	srl a		;745e   ; el bit 0, el efecto
	jr nc,motor_tic_musica		;7460
	push af			;7462
	ld a,001h		;7463   ; el efecto
	ld (0dddch),a		;7465   ; 0xDDDC: 0 la musica, 1 el efecto
	call efecto_tic		;7468   ; lo mismo con el efecto
	pop af			;746b
motor_tic_musica:
	srl a		;746c   ; el bit 1, la musica
	jr nc,motor_tic_voces		;746e
	push af			;7470
	ld a,000h		;7471   ; la musica
	ld (0dddch),a		;7473   ; 0xDDDC: 0 la musica, 1 el efecto
	call musica_tic		;7476   ; resta el ritmo
	pop af			;7479
motor_tic_voces:
	call voces_tic		;747a   ; un tic de las seis voces
motor_tic_voces_747D:
	ret			;747d
musica_tic:		; Resta el ritmo; al pasar de cero lee notas hasta la siguiente espera
	ld a,(0dd16h)		;747e   ; 0xDD16: 1: suena una musica
	or a			;7481   ; suena la musica: 0?
	ret z			;7482
	ld hl,(0dddfh)		;7483   ; 0xDDDF: lo que falta para el siguiente byte de la musica
	ld de,(0dde3h)		;7486   ; 0xDDE3: el ritmo de la musica
	or a			;748a
	sbc hl,de		;748b   ; menos el ritmo
	ld (0dddfh),hl		;748d   ; 0xDDDF: lo que falta para el siguiente byte de la musica
	ret nc			;7490   ; todavia no
	push hl			;7491
	call lee_pista		;7492   ; A = lo que dura
	call por_64		;7495   ; por 64
	pop de			;7498
	add hl,de			;7499   ; mas lo que sobraba
	ld (0dddfh),hl		;749a   ; 0xDDDF: lo que falta para el siguiente byte de la musica
	ret			;749d
efecto_tic:		; Lo mismo con el efecto
	ld hl,(0dde1h)		;749e   ; 0xDDE1: lo que falta para el siguiente byte del efecto
	ld de,(0dde5h)		;74a1   ; 0xDDE5: el ritmo del efecto
	or a			;74a5
	sbc hl,de		;74a6   ; menos el ritmo
	ld (0dde1h),hl		;74a8   ; 0xDDE1: lo que falta para el siguiente byte del efecto
	ret nc			;74ab   ; todavia no
	push hl			;74ac
	call lee_pista		;74ad   ; A = lo que dura
	call por_64		;74b0   ; por 64
	pop de			;74b3
	add hl,de			;74b4   ; mas lo que sobraba
	ld (0dde1h),hl		;74b5   ; 0xDDE1: lo que falta para el siguiente byte del efecto
	ret			;74b8
palabra_pista:		; Dos bytes de la pista en HL
	call byte_pista		;74b9   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	ld l,a			;74bc
	call byte_pista		;74bd   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	ld h,a			;74c0
	ret			;74c1
byte_pista:		; El byte siguiente de la musica o del efecto, segun 0xDDDC
	push de			;74c2   ; se guarda
	push hl			;74c3
	ld hl,(0dddch)		;74c4   ; 0xDDDC: 0 la musica, 1 el efecto
	ld h,000h		;74c7
	add hl,hl			;74c9   ; dos bytes por puntero
	ld de,0dde9h		;74ca   ; el de la musica o el del efecto
	add hl,de			;74cd
	push hl			;74ce
	ld e,(hl)			;74cf   ; por donde va
	inc hl			;74d0
	ld d,(hl)			;74d1
	ld a,(de)			;74d2   ; el byte
	inc de			;74d3   ; el siguiente
	pop hl			;74d4
	ld (hl),e			;74d5   ; guardado
	inc hl			;74d6
	ld (hl),d			;74d7
	pop hl			;74d8
	pop de			;74d9
	ret			;74da
prepara_musica:		; Ritmo 150 y las voces 0, 1 y 2
	ld hl,00096h		;74db   ; el ritmo de siempre
	ld (0dde3h),hl		;74de   ; 0xDDE3: el ritmo de la musica
	xor a			;74e1
	ld (0ddf1h),a		;74e2   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
prepara_musica_voz:
	call prepara_voz		;74e5   ; la voz de 0xDDF1 callada y con todo a cero
	ld hl,0ddf1h		;74e8   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;74eb   ; la voz: 0-2 musica, 3-5 efecto: uno mas
	ld a,(hl)			;74ec   ; la voz: 0-2 musica, 3-5 efecto
	cp 003h		;74ed   ; tres voces
	jr nz,prepara_musica_voz		;74ef
	ld hl,00001h		;74f1   ; en la interrupcion siguiente
	ld (0dddfh),hl		;74f4   ; 0xDDDF: lo que falta para el siguiente byte de la musica
	ret			;74f7
prepara_voz:		; La voz de 0xDDF1 callada y con todo a cero; el volumen maximo, 14
	ld a,00eh		;74f8   ; 14
	ld hl,0de12h		;74fa   ; 0xDE12: el volumen maximo
	call pon_voz		;74fd   ; la variable HL de la voz de 0xDDF1 = A
	xor a			;7500
	ld hl,0de0ch		;7501   ; 0xDE0C: la atenuacion
	call pon_voz		;7504   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddfah		;7507   ; 0xDDFA: el transporte
	call pon_voz		;750a   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de1eh		;750d   ; 0xDE1E: (la orden F5 la escribe y nadie la lee)
	call pon_voz		;7510   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de24h		;7513   ; 0xDE24: (la orden F8 la escribe y nadie la lee)
	call pon_voz		;7516   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de2ah		;7519   ; 0xDE2A: la desafinacion
	call pon_voz		;751c   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de30h		;751f   ; 0xDE30: (la orden FA la escribe y nadie la lee)
	call pon_voz		;7522   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddf4h		;7525   ; 0xDDF4: 1: la voz calla
	call pon_voz		;7528   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd17h		;752b   ; 0xDD17: el descenso del volumen: cada cuantos tics
	call pon_voz		;752e   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd41h		;7531   ; 0xDD41: la envolvente: hasta donde sube
	call pon_voz		;7534   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddb9h		;7537   ; 0xDDB9: cuanto sube y baja el tremolo
	call pon_voz		;753a   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd95h		;753d   ; 0xDD95: los pasos del vibrato
	call pon_voz		;7540   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd29h		;7543   ; 0xDD29: el deslizamiento: cada cuantos tics
	call pon_voz		;7546   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddf4h		;7549   ; calla?
	call lee_voz		;754c   ; A = la variable HL de la voz de 0xDDF1
	or a			;754f   ; ya es 0?
	call z,calla_canal		;7550   ; y su canal en silencio
	ret			;7553
prepara_efecto:		; Ritmo 400 y las voces 3, 4 y 5
	ld hl,00190h		;7554   ; el ritmo de los efectos
	ld (0dde5h),hl		;7557   ; 0xDDE5: el ritmo del efecto
	ld a,003h		;755a   ; desde la voz 3
	ld (0ddf1h),a		;755c   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
prepara_efecto_voz:
	call prepara_voz		;755f   ; la voz de 0xDDF1 callada y con todo a cero
	ld hl,0ddf1h		;7562   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;7565   ; la voz: 0-2 musica, 3-5 efecto: uno mas
	ld a,(hl)			;7566   ; la voz: 0-2 musica, 3-5 efecto
	cp 006h		;7567   ; hasta la 5
	jr nz,prepara_efecto_voz		;7569
	ld hl,00000h		;756b   ; en la interrupcion siguiente
	ld (0dde1h),hl		;756e   ; 0xDDE1: lo que falta para el siguiente byte del efecto
	ret			;7571
lee_pista:		; Lee bytes hasta una espera, que vuelve en HL: 0xFE el final, 0xC0 en adelante espera u orden, y lo demas notas
	call byte_pista		;7572   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	cp 0feh		;7575   ; 0xFE: se acabo
	jr z,lee_pista_fin		;7577
	ld b,a			;7579
	and 0c0h		;757a   ; los dos bits altos
	cp 0c0h		;757c   ; los dos a 1: espera u orden
	jp z,orden_pista		;757e   ; los bytes de 0xC0 a 0xF0 esperan esas unidades
	rlca			;7581   ; son la voz
	rlca			;7582
	ld hl,0dddch		;7583   ; 0xDDDC: 0 la musica, 1 el efecto
	dec (hl)			;7586   ; es el efecto?
	jr nz,lee_pista_voz		;7587
	add a,003h		;7589   ; sus voces son la 3, la 4 y la 5
lee_pista_voz:
	inc (hl)			;758b   ; 0 la musica, 1 el efecto: uno mas
	ld (0ddf1h),a		;758c   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld a,b			;758f
	and 03fh		;7590   ; los seis bajos, la nota
	cp 03fh		;7592   ; 0x3F: silencio
	jr nz,lee_pista_nota		;7594
	call calla_voz		;7596   ; calla la voz
	jr lee_pista_sigue		;7599
lee_pista_nota:
	add a,00ch		;759b   ; una octava mas arriba
	ld b,a			;759d
	ld hl,0ddfah		;759e   ; 0xDDFA: el transporte
	call lee_voz		;75a1   ; el transporte
	add a,b			;75a4
	ld (0ddf2h),a		;75a5   ; 0xDDF2: la nota
	call nota		;75a8   ; empieza la nota de 0xDDF2
lee_pista_sigue:
	jr lee_pista		;75ab
lee_pista_fin:
	ld a,(0dddch)		;75ad   ; 0xDDDC: 0 la musica, 1 el efecto
	cp 001h		;75b0   ; era el efecto?
	jr nz,lee_pista_fin_musica		;75b2
	ld hl,0dddbh		;75b4   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;75b7   ; que suena: bit 0 un efecto, bit 1 una musica
	and 0feh		;75b8   ; ya no suena
	ld (hl),a			;75ba   ; a que suena: bit 0 un efecto, bit 1 una musica
	ld a,003h		;75bb   ; sus tres voces
	ld (0ddf1h),a		;75bd   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
lee_pista_fin_voz:
	ld hl,0de00h		;75c0   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;75c3   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;75c6   ; su canal, 0-2
	ld h,000h		;75c8
	ld l,a			;75ca
	ld b,a			;75cb
	ld de,0ddd7h		;75cc   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;75cf
	ld a,(hl)			;75d0
	or a			;75d1   ; lo tenia el efecto?
	jr z,lee_pista_fin_otra		;75d2
	ld (hl),000h		;75d4   ; lo suelta
	call apaga_canal		;75d6   ; el volumen a cero
	call prepara_voz		;75d9   ; la voz de 0xDDF1 callada y con todo a cero
lee_pista_fin_otra:
	ld hl,0ddf1h		;75dc   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;75df   ; la voz: 0-2 musica, 3-5 efecto: uno mas
	ld a,(hl)			;75e0   ; la voz: 0-2 musica, 3-5 efecto
	cp 006h		;75e1   ; hasta la voz 5
	jr nz,lee_pista_fin_voz		;75e3
	ld a,0ffh		;75e5   ; ningun efecto
	ld (0dd14h),a		;75e7   ; 0xDD14: el efecto que suena (0xFF: ninguno)
	ret			;75ea
lee_pista_fin_musica:
	ld hl,0dddbh		;75eb   ; 0xDDDB: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;75ee   ; que suena: bit 0 un efecto, bit 1 una musica
	and 0fdh		;75ef   ; ya no suena
	ld (hl),a			;75f1   ; a que suena: bit 0 un efecto, bit 1 una musica
	xor a			;75f2
	ld (0dd16h),a		;75f3   ; 0xDD16: 1: suena una musica
	ld (0ddf1h),a		;75f6   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
lee_pista_fin_musica_voz:
	ld hl,0de00h		;75f9   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;75fc   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;75ff   ; su canal, 0-2
	ld h,000h		;7601
	ld l,a			;7603
	ld b,a			;7604
	ld de,0ddd7h		;7605   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;7608
	ld a,(hl)			;7609
	or a			;760a   ; lo tiene un efecto?
	jr nz,lee_pista_fin_musica_otra		;760b
	call apaga_canal		;760d   ; el volumen a cero
	call prepara_voz		;7610   ; la voz de 0xDDF1 callada y con todo a cero
lee_pista_fin_musica_otra:
	ld hl,0ddf1h		;7613   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;7616   ; la voz: 0-2 musica, 3-5 efecto: uno mas
	ld a,(hl)			;7617   ; la voz: 0-2 musica, 3-5 efecto
	cp 003h		;7618   ; tres voces
	jr nz,lee_pista_fin_musica_voz		;761a
	ret			;761c
apaga_canal:		; El volumen del canal B a cero
	ld a,b			;761d
	add a,008h		;761e   ; el registro 8, 9 o 10
	ld d,a			;7620
	ld e,000h		;7621   ; cero
	jp quita_sonido_73AA		;7623
apaga_canal_7626:
	ld hl,0ddd7h		;7626   ; que canales tiene el efecto
	ld (hl),000h		;7629
	inc hl			;762b
	ld (hl),000h		;762c
	inc hl			;762e
	ld (hl),000h		;762f
	inc hl			;7631
	ld (0ddf1h),a		;7632   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
calla_todo_voz:
	call calla_canal		;7635   ; la voz marcada como callada y el volumen de su canal a cero
	ld hl,0ddf1h		;7638   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;763b   ; la voz: 0-2 musica, 3-5 efecto: uno mas
	ld a,(hl)			;763c   ; la voz: 0-2 musica, 3-5 efecto
	cp 006h		;763d   ; seis voces
	jr nz,calla_todo_voz		;763f
	xor a			;7641
	ld (0dd16h),a		;7642   ; 0xDD16: 1: suena una musica
	ld (0dddah),a		;7645   ; 0xDDDA: 1: la musica vuelve a empezar
	ret			;7648
calla_voz:		; Una nota de silencio: la voz calla; si es del efecto, suelta el canal
	ld a,(0dddch)		;7649   ; 0xDDDC: 0 la musica, 1 el efecto
	cp 001h		;764c   ; es el efecto?
	jr nz,calla_voz_musica		;764e
	ld hl,0de00h		;7650   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7653   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7656   ; su canal, 0-2
	ld h,000h		;7658
	ld l,a			;765a
	ld de,0ddd7h		;765b   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;765e
	ld (hl),000h		;765f   ; lo suelta
	jr calla_canal		;7661
calla_voz_musica:
	ld hl,0de00h		;7663   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7666   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7669   ; su canal, 0-2
	ld h,000h		;766b
	ld l,a			;766d
	ld de,0ddd7h		;766e   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;7671
	ld a,(hl)			;7672
	or a			;7673
	ret nz			;7674   ; lo tiene un efecto: no lo toca
calla_canal:		; La voz marcada como callada y el volumen de su canal a cero
	ld a,001h		;7675
	ld hl,0ddf4h		;7677   ; 0xDDF4: 1: la voz calla
	call pon_voz		;767a   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de00h		;767d   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7680   ; A = la variable HL de la voz de 0xDDF1
	sub 02dh		;7683   ; 0x35 - 0x2D: el registro 8
	ld d,a			;7685
	xor a			;7686   ; el volumen, cero
	ld e,a			;7687
	jp quita_sonido_73AA		;7688
lee_voz:		; A = la variable HL de la voz de 0xDDF1
	push de			;768b   ; se guarda
	push hl			;768c
	ld de,(0ddf1h)		;768d   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld d,000h		;7691
	add hl,de			;7693
	ld a,(hl)			;7694
	pop hl			;7695
	pop de			;7696
	ret			;7697
pon_voz:		; La variable HL de la voz de 0xDDF1 = A
	push de			;7698   ; se guarda
	push hl			;7699
	ld de,(0ddf1h)		;769a   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld d,000h		;769e
	add hl,de			;76a0
	ld (hl),a			;76a1
	pop hl			;76a2
	pop de			;76a3
	ret			;76a4
lee_voz_doble:		; Lo mismo en una tabla de dos bytes por voz
	push de			;76a5   ; se guarda
	push hl			;76a6
	ld a,(0ddf1h)		;76a7   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	add a,a			;76aa   ; dos bytes por voz
	ld d,000h		;76ab
	ld e,a			;76ad
	add hl,de			;76ae
	ld a,(hl)			;76af
	pop hl			;76b0
	pop de			;76b1
	ret			;76b2
pon_voz_doble:
	push de			;76b3   ; se guarda
	push hl			;76b4
	ex de,hl			;76b5
	ld hl,(0ddf1h)		;76b6   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld h,000h		;76b9
	add hl,hl			;76bb   ; dos bytes por voz
	add hl,de			;76bc
	ld (hl),a			;76bd
	pop hl			;76be
	pop de			;76bf
	ret			;76c0
copia_voz:		; Copia la variable HL de la voz en la DE
	call lee_voz		;76c1   ; A = la variable HL de la voz de 0xDDF1
	ex de,hl			;76c4
	call pon_voz		;76c5   ; la variable HL de la voz de 0xDDF1 = A
	ex de,hl			;76c8
	ret			;76c9
orden_pista:		; Los bytes de 0xC0 a 0xF0 esperan esas unidades (0-48), 0xFF espera las del byte siguiente, y de 0xF1 a 0xFD son ordenes
	ld a,b			;76ca
	and 03fh		;76cb   ; los seis bits bajos
	cp 031h		;76cd   ; menor que 0x31: una espera
	jr c,$+53		;76cf
	cp 03fh		;76d1   ; 0x3F: la espera va en el byte siguiente
	jr nz,orden_pista_salta		;76d3
	call byte_pista		;76d5   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	jr $+44		;76d8
orden_pista_salta:
	sub 031h		;76da   ; desde 0
	ld h,000h		;76dc
	ld l,a			;76de
	add hl,hl			;76df   ; dos bytes por orden
	ld de,076eah		;76e0   ; la tabla 0x76EA
	add hl,de			;76e3
	ld a,(hl)			;76e4   ; su rutina
	inc hl			;76e5
	ld h,(hl)			;76e6
	inc hl			;76e7
	ld l,a			;76e8
	jp (hl)			;76e9   ; a su rutina

; ----------------------------------------------------------------------
; DATOS ordenes_pista: Las 13 ordenes de la pista, de 0xF1 a 0xFD
;   0x76ea..0x7704  (26 bytes)
DATA_ordenes_pista:
	defb 008h,077h,03dh,077h,068h,078h,06dh,078h,072h,078h,0adh,078h,0c9h,078h,077h,078h	; 76ea  .w=whxmxrx.x.xwx
	defb 07ch,078h,081h,078h,007h,077h,086h,078h,0cbh,078h	; 76fa  |x.x.w.x.x

; ======================================================================
; CODIGO 0x7704..0x7cf1  (1517 bytes)
; ======================================================================


resto_7704:		; Sin llamar
	ld h,000h		;7704
	ld l,a			;7706
orden_fb:		; 0xFB: nada; vuelve con HL en la propia rutina. Ninguna pista la usa
	ret			;7707
orden_f1:		; 0xF1: el ritmo, en dos bytes
	ld hl,0dde3h		;7708   ; 0xDDE3: el ritmo de la musica
	ld a,(0dddch)		;770b   ; 0xDDDC: 0 la musica, 1 el efecto
	cp 001h		;770e   ; es el efecto?
	jr nz,orden_f1_musica		;7710
	call palabra_pista		;7712   ; dos bytes de la pista en HL
	ld (0dde5h),hl		;7715   ; 0xDDE5: el ritmo del efecto
	ld hl,00000h		;7718   ; cuenta desde ahora
	ld (0dde1h),hl		;771b   ; 0xDDE1: lo que falta para el siguiente byte del efecto
	jr orden_f1_sigue		;771e
orden_f1_musica:
	call palabra_pista		;7720   ; dos bytes de la pista en HL
	ld (0dde3h),hl		;7723   ; 0xDDE3: el ritmo de la musica
	ld (0dde7h),hl		;7726   ; 0xDDE7: (copia del ritmo; nadie la lee)
	ld hl,00000h		;7729   ; cuenta desde ahora
	ld (0dddfh),hl		;772c   ; 0xDDDF: lo que falta para el siguiente byte de la musica
orden_f1_sigue:
	jp lee_pista		;772f   ; lee bytes hasta una espera, que vuelve en HL
byte_instrumento:		; El byte siguiente del instrumento
	push hl			;7732   ; se guarda
	ld hl,(0ddefh)		;7733   ; 0xDDEF: por donde va el instrumento
	ld a,(hl)			;7736
	inc hl			;7737   ; el siguiente
	ld (0ddefh),hl		;7738   ; 0xDDEF: por donde va el instrumento
	pop hl			;773b
	ret			;773c
orden_f2:		; 0xF2: el instrumento de una voz (los dos bits altos, la voz)
	call byte_pista		;773d   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	ld b,a			;7740
	and 0c0h		;7741   ; los dos bits altos
	rlca			;7743   ; son la voz
	rlca			;7744
	ld hl,0dddch		;7745   ; 0xDDDC: 0 la musica, 1 el efecto
	dec (hl)			;7748   ; es el efecto?
	jr nz,orden_f2_voz		;7749
	add a,003h		;774b   ; las voces 3, 4 y 5
orden_f2_voz:
	inc (hl)			;774d   ; 0 la musica, 1 el efecto: uno mas
	ld (0ddf3h),a		;774e   ; 0xDDF3: la voz que recibe el instrumento
	call borra_instrumento		;7751   ; el instrumento de antes, fuera
	ld a,b			;7754
	and 03fh		;7755   ; cual
	add a,a			;7757   ; dos bytes por instrumento
	ld e,a			;7758
	ld d,000h		;7759
	ld hl,07dcdh		;775b   ; la tabla 0x7DCD
	add hl,de			;775e
	ld e,(hl)			;775f   ; DE = la palabra de (HL)
	inc hl			;7760
	ld d,(hl)			;7761
	ld (0ddefh),de		;7762   ; 0xDDEF: por donde va el instrumento
instrumento:		; Las ordenes del instrumento, hasta 0xFF: F0 descenso, F1 vibrato, F2 tremolo, F4 envolvente, F6 deslizamiento y F7 atenuacion; F3 y F5 no hacen nada
	call byte_instrumento		;7766   ; el byte siguiente del instrumento
	cp 0ffh		;7769   ; 0xFF: se acabo
	jp z,lee_pista		;776b   ; lee bytes hasta una espera, que vuelve en HL
	cp 0f1h		;776e   ; 0xF1: vibrato
	jp z,instrumento_vibrato		;7770   ; retraso, tics y pasos
	cp 0f2h		;7773   ; 0xF2: tremolo
	jp z,instrumento_tremolo		;7775   ; retraso, tics y cuanto
	cp 0f3h		;7778   ; 0xF3
	jr z,instrumento_f3		;777a
	cp 0f4h		;777c   ; 0xF4: envolvente
	jr z,instrumento_envolvente		;777e
	cp 0f5h		;7780   ; 0xF5
	jr z,instrumento_f5		;7782
	cp 0f6h		;7784   ; 0xF6: deslizamiento
	jr z,instrumento_desliza		;7786
	cp 0f7h		;7788   ; 0xF7: atenuacion
	jr z,instrumento_atenua		;778a
	ld hl,0dd17h		;778c   ; cualquier otra: el descenso, dos bytes
	call pon_de_instrumento		;778f   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0dd23h		;7792   ; 0xDD23: cuanto baja el volumen (se lee y no se usa: baja siempre 1)
	call pon_de_instrumento		;7795   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;7798
instrumento_desliza:
	ld hl,0dd29h		;779a   ; 0xDD29: el deslizamiento: cada cuantos tics
	call pon_de_instrumento		;779d   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0dd35h		;77a0   ; 0xDD35: cuanto se desliza
	call pon_de_instrumento		;77a3   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;77a6
instrumento_atenua:
	ld hl,0de0ch		;77a8   ; 0xDE0C: la atenuacion
	call pon_de_instrumento		;77ab   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;77ae
instrumento_f5:
	ld hl,0ddc5h		;77b0   ; 0xDDC5: (la orden F5 del instrumento la escribe y nadie la lee)
	call pon_de_instrumento		;77b3   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;77b6
instrumento_envolvente:		; Una de las cuatro envolventes de 0x7DB1: siete bytes
	call byte_instrumento		;77b8   ; el byte siguiente del instrumento
	ld b,a			;77bb   ; por 7
	add a,a			;77bc
	ld c,a			;77bd
	add a,a			;77be
	add a,b			;77bf
	add a,c			;77c0
	ld d,000h		;77c1
	ld e,a			;77c3
	ld hl,07db1h		;77c4   ; la tabla 0x7DB1
	add hl,de			;77c7
	ex de,hl			;77c8
	ld hl,0dd3bh		;77c9   ; 0xDD3B: la envolvente: los tics de la subida
	call pon_de_tabla		;77cc   ; la variable HL de la voz del instrumento =
	ld hl,0dd41h		;77cf   ; 0xDD41: la envolvente: hasta donde sube
	call pon_de_tabla		;77d2   ; la variable HL de la voz del instrumento =
	ld hl,0dd47h		;77d5   ; 0xDD47: la envolvente: los tics de la caida
	call pon_de_tabla		;77d8   ; la variable HL de la voz del instrumento =
	ld hl,0dd4dh		;77db   ; 0xDD4D: la envolvente: hasta donde cae
	call pon_de_tabla		;77de   ; la variable HL de la voz del instrumento =
	ld hl,0dd53h		;77e1   ; 0xDD53: la envolvente: los tics del sosten
	call pon_de_tabla		;77e4   ; la variable HL de la voz del instrumento =
	ld hl,0dd59h		;77e7   ; 0xDD59: la envolvente: hasta donde baja el sosten
	call pon_de_tabla		;77ea   ; la variable HL de la voz del instrumento =
	ld hl,0dd5fh		;77ed   ; 0xDD5F: la envolvente: los tics del final
	call pon_de_tabla		;77f0   ; la variable HL de la voz del instrumento =
instrumento_sigue:
	jp instrumento		;77f3   ; las ordenes del instrumento, hasta 0xFF
instrumento_f3:
	call byte_instrumento		;77f6   ; el byte siguiente del instrumento
	ld hl,0de06h		;77f9   ; 0xDE06: (la orden F3 del instrumento la escribe y nadie la lee)
	call pon_voz_instrumento		;77fc   ; la variable HL de la voz del instrumento = A
	jr instrumento_sigue		;77ff
instrumento_vibrato:		; Retraso, tics y pasos
	ld hl,0dd89h		;7801   ; 0xDD89: el retraso del vibrato
	call pon_de_instrumento		;7804   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0dd8fh		;7807   ; 0xDD8F: los tics del vibrato
	call pon_de_instrumento		;780a   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0dd95h		;780d   ; 0xDD95: los pasos del vibrato
	call pon_de_instrumento		;7810   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;7813
instrumento_tremolo:		; Retraso, tics y cuanto
	ld hl,0ddadh		;7815   ; 0xDDAD: el retraso del tremolo
	call pon_de_instrumento		;7818   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0ddb3h		;781b   ; 0xDDB3: los tics del tremolo
	call pon_de_instrumento		;781e   ; la variable HL de la voz del instrumento = el byte siguiente
	ld hl,0ddb9h		;7821   ; 0xDDB9: cuanto sube y baja el tremolo
	call pon_de_instrumento		;7824   ; la variable HL de la voz del instrumento = el byte siguiente
	jr instrumento_sigue		;7827
pon_de_tabla:		; La variable HL de la voz del instrumento = (DE), y DE al siguiente
	ld a,(de)			;7829
	inc de			;782a
	jr pon_voz_instrumento		;782b
pon_de_instrumento:		; La variable HL de la voz del instrumento = el byte siguiente
	call byte_instrumento		;782d   ; el byte siguiente del instrumento
pon_voz_instrumento:		; La variable HL de la voz del instrumento = A
	push de			;7830   ; se guarda
	push hl			;7831
	ld de,(0ddf3h)		;7832   ; 0xDDF3: la voz que recibe el instrumento
	ld d,000h		;7836
	add hl,de			;7838
	ld (hl),a			;7839
	pop hl			;783a
	pop de			;783b
	ret			;783c
lee_voz_instrumento:		; Sin llamar desde nada que se ejecute: la usa 0x78D2
	push de			;783d   ; se guarda
	push hl			;783e
	ld de,(0ddf3h)		;783f   ; 0xDDF3: la voz que recibe el instrumento
	ld d,000h		;7843
	add hl,de			;7845
	ld a,(hl)			;7846
	pop hl			;7847
	pop de			;7848
	ret			;7849
borra_instrumento:		; Sin descenso, envolvente, tremolo, vibrato ni deslizamiento
	xor a			;784a
	ld hl,0dd17h		;784b   ; 0xDD17: el descenso del volumen: cada cuantos tics
	call pon_voz_instrumento		;784e   ; la variable HL de la voz del instrumento = A
	ld hl,0dd41h		;7851   ; 0xDD41: la envolvente: hasta donde sube
	call pon_voz_instrumento		;7854   ; la variable HL de la voz del instrumento = A
	ld hl,0ddb9h		;7857   ; 0xDDB9: cuanto sube y baja el tremolo
	call pon_voz_instrumento		;785a   ; la variable HL de la voz del instrumento = A
	ld hl,0dd95h		;785d   ; 0xDD95: los pasos del vibrato
	call pon_voz_instrumento		;7860   ; la variable HL de la voz del instrumento = A
	ld hl,0dd29h		;7863   ; 0xDD29: el deslizamiento: cada cuantos tics
	jr pon_voz_instrumento		;7866   ; y el deslizamiento, con el mismo cero
orden_f3:		; 0xF3: el volumen maximo de una voz
	ld hl,0de12h		;7868   ; 0xDE12: el volumen maximo
	jr orden_con_voz_1		;786b
orden_f4:		; 0xF4: el transporte de una voz, con signo
	ld hl,0ddfah		;786d   ; 0xDDFA: el transporte
orden_con_voz_1:
	jr orden_con_voz_2		;7870
orden_f5:		; 0xF5: escribe 0xDE1E, que nadie lee
	ld hl,0de1eh		;7872   ; 0xDE1E: (la orden F5 la escribe y nadie la lee)
orden_con_voz_2:
	jr orden_con_voz_3		;7875
orden_f8:		; 0xF8: escribe 0xDE24, que nadie lee
	ld hl,0de24h		;7877   ; 0xDE24: (la orden F8 la escribe y nadie la lee)
orden_con_voz_3:
	jr orden_con_voz_4		;787a
orden_f9:		; 0xF9: la desafinacion de una voz
	ld hl,0de2ah		;787c   ; 0xDE2A: la desafinacion
orden_con_voz_4:
	jr orden_con_voz_5		;787f
orden_fa:		; 0xFA: escribe 0xDE30, que nadie lee
	ld hl,0de30h		;7881   ; 0xDE30: (la orden FA la escribe y nadie la lee)
orden_con_voz_5:
	jr orden_con_voz		;7884
orden_fc:		; 0xFC: la atenuacion de una voz
	ld hl,0de0ch		;7886   ; 0xDE0C: la atenuacion
orden_con_voz:		; Los dos bits altos, la voz; los seis bajos, el valor con signo
	call byte_pista		;7889   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	ld b,a			;788c
	and 0c0h		;788d   ; los dos bits altos
	rlca			;788f   ; son la voz
	rlca			;7890
	push hl			;7891
	ld hl,0dddch		;7892   ; 0xDDDC: 0 la musica, 1 el efecto
	dec (hl)			;7895   ; es el efecto?
	jr nz,orden_con_voz_guarda		;7896
	add a,003h		;7898   ; las voces 3, 4 y 5
orden_con_voz_guarda:
	inc (hl)			;789a   ; 0 la musica, 1 el efecto: uno mas
	pop hl			;789b
	ld e,a			;789c
	ld d,000h		;789d
	add hl,de			;789f
	ld a,b			;78a0
	and 03fh		;78a1   ; los seis bajos
	bit 5,a		;78a3   ; negativo?
	jr z,orden_con_voz_pone		;78a5
	or 0c0h		;78a7   ; con su signo
orden_con_voz_pone:
	ld (hl),a			;78a9
	jp orden_sigue		;78aa   ; A por el byte siguiente
orden_f6:		; 0xF6: el canal del PSG de una voz: 0x35, 0x36 o 0x37
	call byte_pista		;78ad   ; el byte siguiente de la musica o del efecto, segun 0xDDDC
	ld b,a			;78b0
	and 0c0h		;78b1   ; los dos bits altos
	rlca			;78b3   ; son la voz
	rlca			;78b4
	ld hl,0dddch		;78b5   ; 0xDDDC: 0 la musica, 1 el efecto
	dec (hl)			;78b8   ; es el efecto?
	jr nz,orden_f6_pone		;78b9
	add a,003h		;78bb   ; las voces 3, 4 y 5
orden_f6_pone:
	inc (hl)			;78bd   ; 0 la musica, 1 el efecto: uno mas
	ld e,a			;78be
	ld d,000h		;78bf
	ld hl,0de00h		;78c1   ; 0xDE00: el canal de la voz (0x35-0x37)
	add hl,de			;78c4
	ld a,b			;78c5
	and 03fh		;78c6   ; los seis bajos, el canal
	ld (hl),a			;78c8
orden_f7:		; 0xF7: nada
	jr orden_sigue		;78c9
orden_fd:		; 0xFD: la musica volvera a empezar
	ld a,001h		;78cb
	ld (0dddah),a		;78cd   ; 0xDDDA: 1: la musica vuelve a empezar
	jr orden_sigue		;78d0
tono_suelto:		; Sin llamar: una nota con el periodo escrito en la pista. Llama a 0x79C7 y vuelve a leer
	ld hl,0ddf4h		;78d2   ; 0xDDF4: 1: la voz calla
	xor a			;78d5   ; la voz suena
	call pon_voz_instrumento		;78d6   ; la variable HL de la voz del instrumento = A
	ld hl,0de00h		;78d9   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz_instrumento		;78dc   ; sin llamar desde nada que se ejecute
	sub 035h		;78df   ; su canal, 0-2
	ld c,a			;78e1
	add a,008h		;78e2   ; el registro del volumen
	ld d,a			;78e4
	ld hl,0de0ch		;78e5   ; 0xDE0C: la atenuacion
	call lee_voz_instrumento		;78e8   ; sin llamar desde nada que se ejecute
	ld b,a			;78eb
	ld hl,0de12h		;78ec   ; 0xDE12: el volumen maximo
	call lee_voz_instrumento		;78ef   ; sin llamar desde nada que se ejecute
	sub b			;78f2   ; menos la atenuacion
	and 00fh		;78f3
	ld e,a			;78f5
	ld hl,0de18h		;78f6   ; 0xDE18: el volumen que suena
	call pon_voz_instrumento		;78f9   ; la variable HL de la voz del instrumento = A
	call quita_sonido_73AA		;78fc   ; el volumen
	ld d,007h		;78ff   ; el registro 7
	ld e,0b8h		;7901   ; tres tonos, sin ruido
	call quita_sonido_73AA		;7903
	ld hl,0de2ah		;7906   ; 0xDE2A: la desafinacion
	call lee_voz_instrumento		;7909   ; sin llamar desde nada que se ejecute
	ld b,a			;790c
	call byte_pista		;790d   ; el periodo, byte bajo
	sub b			;7910   ; menos la desafinacion
	ld e,a			;7911
	ld hl,0dd71h		;7912   ; 0xDD71: el tono que suena, byte bajo
	call pon_voz_instrumento		;7915   ; la variable HL de la voz del instrumento = A
	ld a,c			;7918
	add a,a			;7919   ; dos registros por canal
	ld d,a			;791a
	call quita_sonido_73AA		;791b
	call byte_pista		;791e   ; y el alto
	ld e,a			;7921
	ld hl,0dd72h		;7922   ; 0xDD72: el tono que suena, byte alto
	call pon_voz_instrumento		;7925   ; la variable HL de la voz del instrumento = A
	inc d			;7928
	call quita_sonido_73AA		;7929
	call nota_cuentas		;792c
orden_sigue:		; A por el byte siguiente
	jp lee_pista		;792f   ; lee bytes hasta una espera, que vuelve en HL
nota:		; Empieza la nota de 0xDDF2: volumen, periodo y todas las cuentas del instrumento
	ld a,(0dddch)		;7932   ; 0xDDDC: 0 la musica, 1 el efecto
	cp 001h		;7935   ; es el efecto?
	jr nz,nota_musica		;7937
	ld hl,0de00h		;7939   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;793c   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;793f   ; su canal, 0-2
	ld e,a			;7941
	ld d,000h		;7942
	ld hl,0ddd7h		;7944   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;7947
	ld (hl),001h		;7948   ; desde ahora es suyo
	jr nota_suena		;794a
nota_musica:
	ld hl,0de00h		;794c   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;794f   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7952   ; su canal, 0-2
	ld e,a			;7954
	ld d,000h		;7955
	ld hl,0ddd7h		;7957   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;795a
	ld a,(hl)			;795b
	or a			;795c
	ret nz			;795d   ; lo tiene un efecto: la nota no suena
nota_suena:
	xor a			;795e   ; la voz suena
	ld hl,0ddf4h		;795f   ; 0xDDF4: 1: la voz calla
	call pon_voz		;7962   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0de00h		;7965   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7968   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;796b   ; su canal, 0-2
	ld c,a			;796d
	add a,008h		;796e   ; el registro del volumen
	ld d,a			;7970
	ld hl,0de0ch		;7971   ; 0xDE0C: la atenuacion
	call lee_voz		;7974   ; la atenuacion
	ld b,a			;7977
	ld hl,0de12h		;7978   ; 0xDE12: el volumen maximo
	call lee_voz		;797b   ; el volumen maximo
	sub b			;797e   ; menos la atenuacion
	call pon_voz		;797f   ; la variable HL de la voz de 0xDDF1 = A
	and 00fh		;7982   ; de 0 a 15
	ld e,a			;7984
	ld hl,0de18h		;7985   ; 0xDE18: el volumen que suena
	call pon_voz		;7988   ; la variable HL de la voz de 0xDDF1 = A
	call quita_sonido_73AA		;798b   ; el volumen
	ld d,007h		;798e   ; el registro 7
	ld e,0b8h		;7990   ; tres tonos, sin ruido
	call quita_sonido_73AA		;7992
	ld a,(0ddf2h)		;7995   ; 0xDDF2: la nota
	add a,a			;7998   ; dos bytes por nota
	ld e,a			;7999
	ld d,000h		;799a
	ld hl,07cf1h		;799c   ; los periodos
	add hl,de			;799f
	ld e,(hl)			;79a0
	inc hl			;79a1
	push hl			;79a2
	ld hl,0de2ah		;79a3   ; 0xDE2A: la desafinacion
	call lee_voz		;79a6   ; la desafinacion
	ld b,a			;79a9
	ld a,e			;79aa
	sub b			;79ab   ; se resta al periodo
	ld e,a			;79ac
	ld hl,0dd71h		;79ad   ; 0xDD71: el tono que suena, byte bajo
	call pon_voz_doble		;79b0
	ld a,c			;79b3
	add a,a			;79b4   ; dos registros por canal
	ld d,a			;79b5
	call quita_sonido_73AA		;79b6   ; el periodo, byte bajo
	pop hl			;79b9
	ld e,(hl)			;79ba
	inc hl			;79bb
	ld a,e			;79bc
	ld hl,0dd72h		;79bd   ; 0xDD72: el tono que suena, byte alto
	call pon_voz_doble		;79c0
	inc d			;79c3
	call quita_sonido_73AA		;79c4   ; y el alto
nota_cuentas:
	xor a			;79c7   ; el primer tramo de la envolvente
	ld hl,0dd6bh		;79c8   ; 0xDD6B: el tramo de la envolvente (0-3)
	call pon_voz		;79cb   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd9bh		;79ce   ; 0xDD9B: hacia donde va el vibrato
	call pon_voz		;79d1   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddbfh		;79d4   ; 0xDDBF: hacia donde va el tremolo
	call pon_voz		;79d7   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd3bh		;79da   ; las cuentas, a su valor
	ld de,0dd65h		;79dd   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;79e0   ; copia la variable HL de la voz en la DE
	ld hl,0dd17h		;79e3   ; 0xDD17: el descenso del volumen: cada cuantos tics
	ld de,0dd1dh		;79e6   ; 0xDD1D: lo que falta para el descenso
	call copia_voz		;79e9   ; copia la variable HL de la voz en la DE
	ld hl,0dd89h		;79ec   ; 0xDD89: el retraso del vibrato
	ld de,0dd7dh		;79ef   ; 0xDD7D: lo que falta para el vibrato
	call copia_voz		;79f2   ; copia la variable HL de la voz en la DE
	ld hl,0ddadh		;79f5   ; 0xDDAD: el retraso del tremolo
	ld de,0dda1h		;79f8   ; 0xDDA1: lo que falta para el tremolo
	call copia_voz		;79fb   ; copia la variable HL de la voz en la DE
	ld hl,0dd29h		;79fe   ; 0xDD29: el deslizamiento: cada cuantos tics
	ld de,0dd2fh		;7a01   ; 0xDD2F: lo que falta para deslizar
	jp copia_voz		;7a04   ; copia la variable HL de la voz en la DE
voces_tic:		; Un tic de las seis voces: las de la musica solo si su canal no lo tiene un efecto, y las del efecto solo si lo tienen
	xor a			;7a07
voces_tic_musica:
	push af			;7a08   ; se guarda
	ld (0ddf1h),a		;7a09   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld hl,0de00h		;7a0c   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7a0f   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7a12   ; su canal, 0-2
	ld h,000h		;7a14
	ld l,a			;7a16
	ld de,0ddd7h		;7a17   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;7a1a
	ld a,(hl)			;7a1b
	or a			;7a1c   ; lo tiene un efecto?
	jr nz,voces_tic_musica_otra		;7a1d
adornos_musica:
	ld hl,0ddf4h		;7a1f   ; 0xDDF4: 1: la voz calla
	call lee_voz		;7a22   ; A = la variable HL de la voz de 0xDDF1
	or a			;7a25   ; calla?
	jr nz,voces_tic_musica_otra		;7a26
	call envolvente_apaga_pone_7B8F		;7a28   ; el tremolo
	call descenso		;7a2b   ; el descenso
	call envolvente		;7a2e   ; la envolvente
	call vibrato		;7a31   ; el vibrato
	call desliza		;7a34   ; el deslizamiento
voces_tic_musica_otra:
	pop af			;7a37
	inc a			;7a38
	cp 003h		;7a39   ; tres voces
	jr nz,voces_tic_musica		;7a3b
voces_tic_efecto:
	push af			;7a3d   ; se guarda
	ld (0ddf1h),a		;7a3e   ; 0xDDF1: la voz: 0-2 musica, 3-5 efecto
	ld hl,0de00h		;7a41   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7a44   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7a47   ; su canal, 0-2
	ld h,000h		;7a49
	ld l,a			;7a4b
	ld de,0ddd7h		;7a4c   ; 0xDDD7: los tres canales: 1 si los tiene un efecto
	add hl,de			;7a4f
	ld a,(hl)			;7a50
	or a			;7a51   ; lo tiene el efecto?
	jr z,voces_tic_efecto_otra		;7a52
adornos_efecto_voz:
	ld hl,0ddf4h		;7a54   ; 0xDDF4: 1: la voz calla
	call lee_voz		;7a57   ; A = la variable HL de la voz de 0xDDF1
	or a			;7a5a   ; calla?
	jr nz,voces_tic_efecto_otra		;7a5b
	call envolvente_apaga_pone_7B8F		;7a5d   ; el tremolo
	call descenso		;7a60   ; el descenso
	call envolvente		;7a63   ; la envolvente
	call vibrato		;7a66   ; el vibrato
	call desliza		;7a69   ; el deslizamiento
voces_tic_efecto_otra:
	pop af			;7a6c
	inc a			;7a6d
	cp 006h		;7a6e   ; hasta la voz 5
	jr nz,voces_tic_efecto		;7a70
	ret			;7a72
descenso:		; El volumen baja uno cada tantos tics
	ld hl,0dd17h		;7a73   ; 0xDD17: el descenso del volumen: cada cuantos tics
	call lee_voz		;7a76   ; A = la variable HL de la voz de 0xDDF1
	or a			;7a79   ; no hay
	ret z			;7a7a
	ld hl,0dd1dh		;7a7b   ; 0xDD1D: lo que falta para el descenso
	call lee_voz		;7a7e   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7a81   ; todavia no
	jp nz,pon_voz		;7a82   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd17h		;7a85   ; 0xDD17: el descenso del volumen: cada cuantos tics
	call lee_voz		;7a88   ; A = la variable HL de la voz de 0xDDF1
	ld hl,0dd1dh		;7a8b   ; 0xDD1D: lo que falta para el descenso
	call pon_voz		;7a8e   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd23h		;7a91   ; 0xDD23: cuanto baja el volumen (se lee y no se usa: baja siempre 1)
	call lee_voz		;7a94   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7a97   ; (se lee y no se usa)
	ld hl,0de18h		;7a98   ; 0xDE18: el volumen que suena
	call lee_voz		;7a9b   ; A = la variable HL de la voz de 0xDDF1
	or a			;7a9e   ; no pasa de cero
	jr z,pon_volumen		;7a9f
	dec a			;7aa1
pon_volumen:		; El volumen de la voz, y al PSG
	ld hl,0de18h		;7aa2   ; 0xDE18: el volumen que suena
	call pon_voz		;7aa5   ; la variable HL de la voz de 0xDDF1 = A
	push af			;7aa8
	ld hl,0de00h		;7aa9   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7aac   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7aaf   ; su canal, 0-2
	add a,008h		;7ab1   ; el registro del volumen
	ld d,a			;7ab3
	pop af			;7ab4
	and 00fh		;7ab5   ; de 0 a 15
	ld e,a			;7ab7
	jp quita_sonido_73AA		;7ab8
envolvente:		; Cuatro tramos: sube hasta un volumen, cae hasta otro, baja despacio hasta un tercero y se apaga
	ld hl,0dd41h		;7abb   ; 0xDD41: la envolvente: hasta donde sube
	call lee_voz		;7abe   ; A = la variable HL de la voz de 0xDDF1
	or a			;7ac1   ; no hay
	ret z			;7ac2
	ld hl,0dd65h		;7ac3   ; 0xDD65: lo que falta para mover la envolvente
	call lee_voz		;7ac6   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7ac9   ; todavia no
	or a			;7aca   ; envolvente: lo que falta: 0?
	jp nz,pon_voz		;7acb   ; la variable HL de la voz de 0xDDF1 = A
tremolo:		; Tras el retraso, el volumen baja unos pasos y los vuelve a subir
	ld hl,0dd6bh		;7ace   ; 0xDD6B: el tramo de la envolvente (0-3)
	call lee_voz		;7ad1   ; A = la variable HL de la voz de 0xDDF1
	cp 001h		;7ad4   ; el segundo tramo
	jr z,envolvente_cae		;7ad6
	cp 002h		;7ad8   ; el tercero
	jr z,envolvente_sosten		;7ada
	cp 003h		;7adc   ; el cuarto
	jp z,envolvente_apaga		;7ade
	ld hl,0dd3bh		;7ae1   ; el primero: sube
	ld de,0dd65h		;7ae4   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7ae7   ; copia la variable HL de la voz en la DE
	ld hl,0dd41h		;7aea   ; 0xDD41: la envolvente: hasta donde sube
	call lee_voz		;7aed   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7af0
	ld hl,0de18h		;7af1   ; 0xDE18: el volumen que suena
	call lee_voz		;7af4   ; A = la variable HL de la voz de 0xDDF1
	inc a			;7af7   ; uno mas
	cp b			;7af8   ; ha llegado?
	jr c,envolvente_pone		;7af9
	ld hl,0dd47h		;7afb   ; 0xDD47: la envolvente: los tics de la caida
	ld de,0dd65h		;7afe   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b01   ; copia la variable HL de la voz en la DE
	ld a,001h		;7b04   ; si: al segundo tramo
	ld hl,0dd6bh		;7b06   ; 0xDD6B: el tramo de la envolvente (0-3)
	call pon_voz		;7b09   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd41h		;7b0c   ; 0xDD41: la envolvente: hasta donde sube
	call lee_voz		;7b0f   ; A = la variable HL de la voz de 0xDDF1
envolvente_pone:
	jr pon_volumen		;7b12
envolvente_cae:		; Falta el `call lee_voz` que si esta en 0x7B58: compara el destino con el destino menos uno, y la caida se hace de golpe
	ld hl,0dd47h		;7b14   ; 0xDD47: la envolvente: los tics de la caida
	ld de,0dd65h		;7b17   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b1a   ; copia la variable HL de la voz en la DE
	ld hl,0dd4dh		;7b1d   ; 0xDD4D: la envolvente: hasta donde cae
	call lee_voz		;7b20   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7b23   ; B = hasta donde
	ld hl,0de18h		;7b24   ; HL si, pero no se lee: A sigue siendo el destino
	dec a			;7b27   ; destino menos uno
	cp b			;7b28   ; siempre es menor
	jr nc,envolvente_cae_pone		;7b29
	ld hl,0dd53h		;7b2b   ; 0xDD53: la envolvente: los tics del sosten
	ld de,0dd65h		;7b2e   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b31   ; copia la variable HL de la voz en la DE
	ld a,002h		;7b34   ; al tercer tramo
	ld hl,0dd6bh		;7b36   ; 0xDD6B: el tramo de la envolvente (0-3)
	call pon_voz		;7b39   ; y el volumen, ya en el destino
	ld hl,0dd4dh		;7b3c   ; 0xDD4D: la envolvente: hasta donde cae
	call lee_voz		;7b3f   ; A = la variable HL de la voz de 0xDDF1
envolvente_cae_pone:
	jp pon_volumen		;7b42   ; el volumen de la voz, y al PSG
envolvente_sosten:
	ld hl,0dd53h		;7b45   ; 0xDD53: la envolvente: los tics del sosten
	ld de,0dd65h		;7b48   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b4b   ; copia la variable HL de la voz en la DE
	ld hl,0dd59h		;7b4e   ; 0xDD59: la envolvente: hasta donde baja el sosten
	call lee_voz		;7b51   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7b54   ; B = hasta donde
	ld hl,0de18h		;7b55   ; 0xDE18: el volumen que suena
	call lee_voz		;7b58   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7b5b   ; uno menos
	cp b			;7b5c   ; ha llegado?
	jr nc,envolvente_sosten_pone		;7b5d
	ld hl,0dd5fh		;7b5f   ; 0xDD5F: la envolvente: los tics del final
	ld de,0dd65h		;7b62   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b65   ; copia la variable HL de la voz en la DE
	ld a,003h		;7b68   ; al cuarto tramo
	ld hl,0dd6bh		;7b6a   ; 0xDD6B: el tramo de la envolvente (0-3)
	call pon_voz		;7b6d   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd59h		;7b70   ; 0xDD59: la envolvente: hasta donde baja el sosten
	call lee_voz		;7b73   ; A = la variable HL de la voz de 0xDDF1
envolvente_sosten_pone:
	jp pon_volumen		;7b76   ; el volumen de la voz, y al PSG
envolvente_apaga:
	ld hl,0dd5fh		;7b79   ; 0xDD5F: la envolvente: los tics del final
	ld de,0dd65h		;7b7c   ; 0xDD65: lo que falta para mover la envolvente
	call copia_voz		;7b7f   ; copia la variable HL de la voz en la DE
	ld hl,0de18h		;7b82   ; 0xDE18: el volumen que suena
	call lee_voz		;7b85   ; A = la variable HL de la voz de 0xDDF1
	or a			;7b88   ; ya es cero
	jr z,envolvente_apaga_pone		;7b89
	dec a			;7b8b   ; uno menos
envolvente_apaga_pone:
	jp pon_volumen		;7b8c   ; el volumen de la voz, y al PSG
envolvente_apaga_pone_7B8F:
	ld hl,0ddb9h		;7b8f   ; 0xDDB9: cuanto sube y baja el tremolo
	call lee_voz		;7b92   ; A = la variable HL de la voz de 0xDDF1
	or a			;7b95   ; no hay
	ret z			;7b96
	ld hl,0dda1h		;7b97   ; 0xDDA1: lo que falta para el tremolo
	call lee_voz		;7b9a   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7b9d   ; tremolo: lo que falta: 1?
	or a			;7b9e   ; todavia no
	jp nz,pon_voz		;7b9f   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddbfh		;7ba2   ; 0xDDBF: hacia donde va el tremolo
	call lee_voz		;7ba5   ; A = la variable HL de la voz de 0xDDF1
	or a			;7ba8   ; que toca?
	jr z,tremolo_sube		;7ba9
	ld hl,0ddb3h		;7bab   ; 0xDDB3: los tics del tremolo
	ld de,0dda1h		;7bae   ; 0xDDA1: lo que falta para el tremolo
	call copia_voz		;7bb1   ; copia la variable HL de la voz en la DE
	ld hl,0ddbfh		;7bb4   ; 0xDDBF: hacia donde va el tremolo
	xor a			;7bb7   ; la proxima, sube
	call pon_voz		;7bb8   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddb9h		;7bbb   ; 0xDDB9: cuanto sube y baja el tremolo
	call lee_voz		;7bbe   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7bc1
	ld hl,0de18h		;7bc2   ; 0xDE18: el volumen que suena
	call lee_voz		;7bc5   ; A = la variable HL de la voz de 0xDDF1
	sub b			;7bc8   ; baja
	jr nc,tremolo_pone		;7bc9
	xor a			;7bcb   ; sin pasar de cero
tremolo_pone:
	jp pon_volumen		;7bcc   ; el volumen de la voz, y al PSG
tremolo_sube:
	ld hl,0ddb3h		;7bcf   ; 0xDDB3: los tics del tremolo
	ld de,0dda1h		;7bd2   ; 0xDDA1: lo que falta para el tremolo
	call copia_voz		;7bd5   ; copia la variable HL de la voz en la DE
	ld hl,0ddbfh		;7bd8   ; 0xDDBF: hacia donde va el tremolo
	ld a,001h		;7bdb   ; la proxima, baja
	call pon_voz		;7bdd   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0ddb9h		;7be0   ; 0xDDB9: cuanto sube y baja el tremolo
	call lee_voz		;7be3   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7be6
	ld hl,0de18h		;7be7   ; 0xDE18: el volumen que suena
	call lee_voz		;7bea   ; A = la variable HL de la voz de 0xDDF1
	add a,b			;7bed   ; sube
	cp 010h		;7bee   ; sin pasar de 15
	jr c,tremolo_sube_pone		;7bf0
	ld a,00fh		;7bf2
tremolo_sube_pone:
	jp pon_volumen		;7bf4   ; el volumen de la voz, y al PSG
vibrato:		; El periodo baja unos pasos y vuelve a subirlos
	ld hl,0dd95h		;7bf7   ; 0xDD95: los pasos del vibrato
	call lee_voz		;7bfa   ; A = la variable HL de la voz de 0xDDF1
	or a			;7bfd   ; no hay
	ret z			;7bfe
	ld hl,0dd7dh		;7bff   ; 0xDD7D: lo que falta para el vibrato
	call lee_voz		;7c02   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7c05   ; vibrato: lo que falta: 1?
	or a			;7c06   ; todavia no
	jp nz,pon_voz		;7c07   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd9bh		;7c0a   ; 0xDD9B: hacia donde va el vibrato
	call lee_voz		;7c0d   ; A = la variable HL de la voz de 0xDDF1
	cp 001h		;7c10   ; hacia donde va?
	jr z,vibrato_sube		;7c12
	ld hl,0dd8fh		;7c14   ; 0xDD8F: los tics del vibrato
	ld de,0dd7dh		;7c17   ; 0xDD7D: lo que falta para el vibrato
	call copia_voz		;7c1a   ; copia la variable HL de la voz en la DE
	ld hl,0dd95h		;7c1d   ; 0xDD95: los pasos del vibrato
	call lee_voz		;7c20   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7c23
	ld hl,0dd83h		;7c24   ; 0xDD83: los pasos dados del vibrato
	call lee_voz		;7c27   ; A = la variable HL de la voz de 0xDDF1
	inc a			;7c2a   ; un paso mas
	call pon_voz		;7c2b   ; la variable HL de la voz de 0xDDF1 = A
	cp b			;7c2e   ; todos?
	jr c,vibrato_baja		;7c2f
	xor a			;7c31   ; la proxima, al reves
	ld hl,0dd83h		;7c32   ; 0xDD83: los pasos dados del vibrato
	call pon_voz		;7c35   ; la variable HL de la voz de 0xDDF1 = A
	inc a			;7c38
	ld hl,0dd9bh		;7c39   ; 0xDD9B: hacia donde va el vibrato
	call pon_voz		;7c3c   ; la variable HL de la voz de 0xDDF1 = A
vibrato_baja:
	ld hl,0dd71h		;7c3f   ; 0xDD71: el tono que suena, byte bajo
	call lee_voz_doble		;7c42   ; lo mismo en una tabla de dos bytes por voz
	ld c,a			;7c45
	ld hl,0dd72h		;7c46   ; 0xDD72: el tono que suena, byte alto
	call lee_voz_doble		;7c49   ; lo mismo en una tabla de dos bytes por voz
	ld b,a			;7c4c
	dec bc			;7c4d   ; el periodo, uno menos: mas agudo
	jr pon_periodo		;7c4e
vibrato_sube:
	ld hl,0dd8fh		;7c50   ; 0xDD8F: los tics del vibrato
	ld de,0dd7dh		;7c53   ; 0xDD7D: lo que falta para el vibrato
	call copia_voz		;7c56   ; copia la variable HL de la voz en la DE
envolvente_baja:
	ld hl,0dd95h		;7c59   ; 0xDD95: los pasos del vibrato
	call lee_voz		;7c5c   ; A = la variable HL de la voz de 0xDDF1
	ld b,a			;7c5f
	ld hl,0dd83h		;7c60   ; 0xDD83: los pasos dados del vibrato
	call lee_voz		;7c63   ; A = la variable HL de la voz de 0xDDF1
	inc a			;7c66   ; un paso mas
	call pon_voz		;7c67   ; la variable HL de la voz de 0xDDF1 = A
	cp b			;7c6a   ; todos?
	jr c,vibrato_sube_periodo		;7c6b
	xor a			;7c6d   ; la proxima, al reves
	ld hl,0dd9bh		;7c6e   ; 0xDD9B: hacia donde va el vibrato
	call pon_voz		;7c71   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd83h		;7c74   ; 0xDD83: los pasos dados del vibrato
	call pon_voz		;7c77   ; la variable HL de la voz de 0xDDF1 = A
vibrato_sube_periodo:
	ld hl,0dd71h		;7c7a   ; 0xDD71: el tono que suena, byte bajo
	call lee_voz_doble		;7c7d   ; lo mismo en una tabla de dos bytes por voz
	ld c,a			;7c80
	ld hl,0dd72h		;7c81   ; 0xDD72: el tono que suena, byte alto
	call lee_voz_doble		;7c84   ; lo mismo en una tabla de dos bytes por voz
	ld b,a			;7c87
	inc bc			;7c88   ; el periodo, uno mas: mas grave
pon_periodo:		; El periodo BC de la voz, y al PSG
	ld a,c			;7c89
	ld hl,0dd71h		;7c8a   ; 0xDD71: el tono que suena, byte bajo
	call pon_voz_doble		;7c8d
	ld a,b			;7c90
	ld hl,0dd72h		;7c91   ; 0xDD72: el tono que suena, byte alto
	call pon_voz_doble		;7c94
	push af			;7c97
	ld hl,0de00h		;7c98   ; 0xDE00: el canal de la voz (0x35-0x37)
	call lee_voz		;7c9b   ; A = la variable HL de la voz de 0xDDF1
	sub 035h		;7c9e   ; su canal, 0-2
	add a,a			;7ca0   ; dos registros por canal
	ld d,a			;7ca1
	pop af			;7ca2
	ld e,c			;7ca3
	call quita_sonido_73AA		;7ca4   ; el byte bajo
	inc d			;7ca7   ; el siguiente registro
	ld e,b			;7ca8
	jp quita_sonido_73AA		;7ca9   ; y el alto
desliza:		; Cada tantos tics suma al periodo una cantidad con signo
	ld hl,0dd29h		;7cac   ; 0xDD29: el deslizamiento: cada cuantos tics
	call lee_voz		;7caf   ; A = la variable HL de la voz de 0xDDF1
	or a			;7cb2   ; no hay
	ret z			;7cb3
	ld hl,0dd2fh		;7cb4   ; 0xDD2F: lo que falta para deslizar
	call lee_voz		;7cb7   ; A = la variable HL de la voz de 0xDDF1
	dec a			;7cba   ; lo que falta para deslizar: 1?
	or a			;7cbb   ; todavia no
	jp nz,pon_voz		;7cbc   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd29h		;7cbf   ; 0xDD29: el deslizamiento: cada cuantos tics
	call lee_voz		;7cc2   ; A = la variable HL de la voz de 0xDDF1
	ld hl,0dd2fh		;7cc5   ; 0xDD2F: lo que falta para deslizar
	call pon_voz		;7cc8   ; la variable HL de la voz de 0xDDF1 = A
	ld hl,0dd35h		;7ccb   ; 0xDD35: cuanto se desliza
	call lee_voz		;7cce   ; A = la variable HL de la voz de 0xDDF1
	bit 7,a		;7cd1   ; negativa?
	jr z,desliza_positivo		;7cd3
	ld d,0ffh		;7cd5   ; con su signo
	jr desliza_suma		;7cd7
desliza_positivo:
	ld d,000h		;7cd9
desliza_suma:
	ld e,a			;7cdb
	ld hl,0dd71h		;7cdc   ; 0xDD71: el tono que suena, byte bajo
	call lee_voz_doble		;7cdf   ; lo mismo en una tabla de dos bytes por voz
	ld c,a			;7ce2
	ld hl,0dd72h		;7ce3   ; 0xDD72: el tono que suena, byte alto
	call lee_voz_doble		;7ce6   ; lo mismo en una tabla de dos bytes por voz
	ld b,a			;7ce9
	ld h,b			;7cea
	ld l,c			;7ceb
	add hl,de			;7cec   ; el periodo nuevo
	ld b,h			;7ced
	ld c,l			;7cee
	jr pon_periodo		;7cef

; ----------------------------------------------------------------------
; DATOS periodos: Los periodos del PSG de 96 notas
;   0x7cf1..0x7db1  (192 bytes)

; ----------------------------------------------------------------------
; ===== LOS DATOS DEL SONIDO =====
; ----------------------------------------------------------------------
DATA_periodos:
	defw 00d5dh,00c9ch,00be7h,00b3ch,00a9bh,00a02h,00973h,008ebh,0086bh,007f2h,00780h,00714h	; 7cf1
	defw 006afh,0064eh,005f4h,0059eh,0054eh,00501h,004bah,00476h,00436h,003f9h,003c0h,0038ah	; 7d09
	defw 00357h,00327h,002fah,002cfh,002a7h,00281h,0025dh,0023bh,0021bh,001fdh,001e0h,001c5h	; 7d21
	defw 001ach,00194h,0017dh,00168h,00153h,00140h,0012eh,0011dh,0010dh,000feh,000f0h,000e3h	; 7d39
	defw 000d6h,000cah,000beh,000b4h,000aah,000a0h,00097h,0008fh,00087h,0007fh,00078h,00071h	; 7d51
	defw 0006bh,00065h,0005fh,0005ah,00055h,00050h,0004ch,00047h,00043h,00040h,0003ch,00039h	; 7d69
	defw 00035h,00032h,00030h,0002dh,0002ah,00028h,00026h,00024h,00022h,00020h,0001eh,0001ch	; 7d81
	defw 0001bh,00019h,00018h,00016h,00015h,00014h,00013h,00012h,00011h,00010h,0000fh,0000eh	; 7d99

; ----------------------------------------------------------------------
; DATOS envolventes: Las cuatro envolventes: tics de la subida, hasta donde,
;   tics de la caida, hasta donde, tics del sosten, hasta donde, tics del
;   final
;   0x7db1..0x7dcd  (28 bytes)
DATA_envolventes:
	defb 004h,00fh,008h,00dh,006h,00ch,00ah	; 7db1
	defb 002h,00fh,015h,00eh,015h,00dh,035h	; 7db8
	defb 005h,00fh,002h,00dh,002h,00ch,002h	; 7dbf
	defb 001h,00fh,002h,00dh,002h,00bh,005h	; 7dc6

; ----------------------------------------------------------------------
; DATOS instrumentos: Los nueve instrumentos
;   0x7dcd..0x7ddf  (18 bytes)
DATA_instrumentos:
	defw 07ddfh,07deah,07df5h,07df9h,07e00h,07e04h,07e0dh,07e16h,07e1fh	; 7dcd

; ----------------------------------------------------------------------
; DATOS instrumentos_datos: Sus ordenes, cada uno hasta 0xFF
;   0x7ddf..0x7e28  (73 bytes)
DATA_instrumentos_datos:
	defb 0f4h,000h,0f2h,00ah,005h,002h,0f1h,00ah,005h,002h,0ffh,0f4h,001h,0f2h,021h,011h	; 7ddf  ..............!.
	defb 001h,0f1h,021h,011h,001h,0ffh,0f0h,003h,001h,0ffh,0f4h,003h,0f2h,004h,004h,004h	; 7def  ..!.............
	defb 0ffh,0f6h,001h,03ch,0ffh,0f7h,004h,0f0h,009h,003h,0f6h,002h,03ch,0ffh,0f7h,002h	; 7dff  ...<........<...
	defb 0f0h,008h,001h,0f6h,002h,03ch,0ffh,0f7h,0ffh,0f0h,002h,001h,0f6h,001h,0fbh,0ffh	; 7e0f  .....<..........
	defb 0f7h,0feh,0f0h,002h,001h,0f6h,001h,0fbh,0ffh	; 7e1f  .........

; ----------------------------------------------------------------------
; DATOS efectos: Los ocho efectos, del 1 al 8
;   0x7e28..0x7e38  (16 bytes)
DATA_efectos:
	defw 07e98h,080f4h,07e67h,07ec2h,07e45h,07e4dh,07e57h,07e38h	; 7e28

; ----------------------------------------------------------------------
; DATOS efecto_8: Efecto 8: los otros disparos
;   0x7e38..0x7e45  (13 bytes)
DATA_efecto_8:
	defb 0f6h,036h,0f2h,008h,03bh,0cch,03bh,0cch,03bh,0cch,03bh,0cch,0feh	; 7e38  .6..;.;.;.;..

; ----------------------------------------------------------------------
; DATOS efecto_5: Efecto 5: soltar una bomba, o un golpe en el escudo
;   0x7e45..0x7e4d  (8 bytes)
DATA_efecto_5:
	defb 0f6h,036h,0f2h,006h,023h,0ffh,060h,0feh	; 7e45  .6..#.`.

; ----------------------------------------------------------------------
; DATOS efecto_6: Efecto 6: sin usar
;   0x7e4d..0x7e57  (10 bytes)
DATA_efecto_6:
	defb 0f6h,036h,0f2h,004h,0f1h,0b4h,000h,013h,0f0h,0feh	; 7e4d  .6........

; ----------------------------------------------------------------------
; DATOS efecto_7: Efecto 7: el disparo normal
;   0x7e57..0x7e67  (16 bytes)
DATA_efecto_7:
	defb 0f6h,036h,0f3h,011h,0f2h,005h,0f4h,00ch,0f1h,0c8h,000h,035h,0d8h,035h,0d8h,0feh	; 7e57  .6.........5.5..

; ----------------------------------------------------------------------
; DATOS efecto_3: Efecto 3: un enemigo derribado
;   0x7e67..0x7e77  (16 bytes)
DATA_efecto_3:
	defb 0f6h,036h,0f2h,004h,0f3h,00fh,0f1h,0c8h,000h,011h,0cch,011h,0cch,011h,0d8h,0feh	; 7e67  .6..............

; ----------------------------------------------------------------------
; DATOS musica_4: Musica 0x84: la nave cae
;   0x7e77..0x7e89  (18 bytes)
DATA_musica_4:
	defb 0f6h,036h,0f3h,00fh,0f2h,006h,0f4h,00ch,0f1h,064h,000h,030h,0cch,030h,0cch,030h	; 7e77  .6.......d.0.0.0
	defb 0d8h,0feh	; 7e87

; ----------------------------------------------------------------------
; DATOS musica_3: Musica 0x83: la pausa
;   0x7e89..0x7e98  (15 bytes)
DATA_musica_3:
	defb 0f6h,036h,0f2h,003h,0f4h,00ch,028h,0f6h,077h,0f2h,043h,064h,0ffh,0c0h,0feh	; 7e89  .6....(.w.Cd...

; ----------------------------------------------------------------------
; DATOS efecto_1: Efecto 1: coger un objeto
;   0x7e98..0x7ec2  (42 bytes)
DATA_efecto_1:
	defb 0f6h,036h,0f3h,004h,0f2h,007h,0f1h,0c8h,000h,038h,0cch,038h,0cch,038h,0cch,038h	; 7e98  .6.......8.8.8.8
	defb 0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h	; 7ea8  .8.8.8.8.8.8.8.8
	defb 0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,0feh	; 7eb8  .8.8.8.8..

; ----------------------------------------------------------------------
; DATOS efecto_4: Efecto 4: sin usar
;   0x7ec2..0x7ece  (12 bytes)
DATA_efecto_4:
	defb 0f6h,037h,0f2h,000h,0f1h,076h,000h,021h,0cch,03fh,0e4h,0feh	; 7ec2  .7...v.!.?..

; ----------------------------------------------------------------------
; DATOS musicas: Las siete musicas, de la 0x80 a la 0x86
;   0x7ece..0x7edc  (14 bytes)
DATA_musicas:
	defw 07f91h,07fe0h,08056h,07e89h,07e77h,07edch,08081h	; 7ece

; ----------------------------------------------------------------------
; DATOS musica_5: Musica 0x85: la fase
;   0x7edc..0x7f91  (181 bytes)
DATA_musica_5:
	defb 0fdh,0f6h,035h,0f2h,000h,021h,0f6h,076h,0f2h,040h,0f6h,0b7h,0f2h,082h,0f3h,08fh	; 7edc  ..5..!.v.@......
	defb 089h,0c9h,061h,0cfh,028h,089h,0c9h,068h,0cfh,084h,0d8h,026h,084h,0c9h,066h,0cfh	; 7eec  ..a.(..h...&..f.
	defb 087h,0d8h,024h,087h,0c9h,064h,0cfh,088h,0d8h,023h,088h,0c9h,063h,0cfh,089h,0c9h	; 7efc  ..$..d...#..c...
	defb 0cfh,024h,084h,0c9h,064h,0cfh,023h,0c9h,063h,0cfh,021h,089h,0c9h,061h,0cfh,01fh	; 7f0c  .$..d.#.c.!..a..
	defb 0c9h,05fh,0cfh,089h,0d8h,01ch,0c9h,05ch,0cfh,087h,0d8h,021h,085h,0c9h,061h,0cfh	; 7f1c  ._.....\...!..a.
	defb 085h,0d8h,085h,0d8h,080h,0f0h,085h,0f0h,080h,0d8h,085h,0c9h,0cfh,085h,0d8h,085h	; 7f2c  ................
	defb 0d8h,085h,0d8h,085h,0d8h,085h,0d8h,085h,0d8h,084h,0d8h,021h,05dh,082h,0d8h,082h	; 7f3c  ...........!]...
	defb 0d8h,085h,0d8h,023h,05fh,089h,0f0h,085h,0d8h,024h,061h,0d8h,082h,0d8h,023h,060h	; 7f4c  ...#_....$a...#`
	defb 0d8h,084h,0d8h,088h,0d8h,024h,061h,0d8h,08bh,0f0h,026h,063h,088h,0f0h,024h,061h	; 7f5c  .....$a...&c..$a
	defb 089h,0d8h,089h,0d8h,089h,0d8h,089h,0d8h,089h,0cch,089h,0cch,089h,0d8h,084h,0d8h	; 7f6c  ................
	defb 088h,0d8h,089h,0d8h,089h,0d8h,089h,0d8h,089h,0d8h,089h,0cch,089h,0cch,089h,0d8h	; 7f7c  ................
	defb 084h,0d8h,088h,0d8h,0feh	; 7f8c

; ----------------------------------------------------------------------
; DATOS musica_0: Musica 0x80: elegir el modo
;   0x7f91..0x7fe0  (79 bytes)
DATA_musica_0:
	defb 0fdh,0f6h,035h,0f2h,000h,0f1h,04bh,000h,029h,0f6h,076h,0f2h,040h,07fh,0f6h,0b7h	; 7f91  ..5...K.).v.@...
	defb 0f2h,082h,0f3h,08fh,08eh,0cch,055h,091h,0c6h,028h,0c6h,029h,0cch,07fh,08eh,0c6h	; 7fa1  ......U..(.)....
	defb 028h,0c6h,026h,055h,091h,0d8h,028h,07fh,08ch,0d2h,026h,0c6h,024h,053h,090h,0d8h	; 7fb1  (.&U..(...&.$S..
	defb 026h,07fh,08ah,0cch,051h,08eh,0c6h,025h,0c6h,026h,0cch,07fh,08ah,0c6h,024h,0c6h	; 7fc1  &...Q..%.&....$.
	defb 022h,051h,08eh,0d8h,024h,07fh,089h,0d2h,022h,0c6h,021h,050h,08dh,0d8h,0feh	; 7fd1  "Q..$...".!P...

; ----------------------------------------------------------------------
; DATOS musica_1: Musica 0x81: la entrada del nombre
;   0x7fe0..0x8056  (118 bytes)
DATA_musica_1:
	defb 0fdh,0f6h,035h,0f2h,001h,03fh,0f6h,076h,0f2h,041h,0f9h,042h,08ch,0c3h,07fh,0d5h	; 7fe0  ..5..?.v.A.B....
	defb 028h,0c3h,068h,0edh,029h,0c3h,069h,0d5h,02bh,0c3h,06bh,0d5h,08ch,0d8h,029h,08eh	; 7ff0  (.h.).i.+.k...).
	defb 0c3h,069h,0d5h,028h,090h,0c3h,068h,0d5h,03fh,093h,0c3h,07fh,0d5h,026h,0c3h,066h	; 8000  .i.(..h.?....&.f
	defb 0edh,028h,0c3h,068h,0d5h,029h,0c3h,069h,0d5h,093h,0d8h,028h,095h,0c3h,068h,0d5h	; 8010  .(.h.).i...(..h.
	defb 026h,097h,0c3h,066h,0d5h,03fh,095h,0c3h,07fh,0d5h,024h,0c3h,064h,0edh,026h,0c3h	; 8020  &..f.?....$.d.&.
	defb 066h,0d5h,028h,0c3h,068h,0d5h,093h,0d8h,026h,097h,0c3h,066h,0d5h,024h,095h,0c3h	; 8030  f.(.h...&..f.$..
	defb 064h,0d5h,023h,093h,0c3h,063h,0d5h,095h,0d8h,093h,0d8h,091h,0d8h,093h,0d8h,090h	; 8040  d.#..c..........
	defb 0d8h,091h,0d8h,08eh,0d8h,0feh	; 8050

; ----------------------------------------------------------------------
; DATOS musica_2: Musica 0x82: GAME OVER
;   0x8056..0x8081  (43 bytes)
DATA_musica_2:
	defb 0f6h,035h,0f2h,000h,0f1h,078h,000h,021h,0f6h,076h,0f2h,040h,05dh,0f6h,0b7h,0f2h	; 8056  .5...x.!.v.@]...
	defb 080h,085h,0ffh,048h,023h,05fh,0d8h,024h,061h,0f0h,026h,063h,0f0h,028h,05fh,08ch	; 8066  ...H#_.$a.&c.(_.
	defb 0d8h,029h,0d8h,028h,0d8h,026h,0d8h,028h,0ffh,060h,0feh	; 8076  .).(.&.(.`.

; ----------------------------------------------------------------------
; DATOS musica_6: Musica 0x86: el jefe
;   0x8081..0x80f4  (115 bytes)
DATA_musica_6:
	defb 0f6h,035h,0f2h,000h,0f1h,096h,000h,03fh,0f6h,076h,0f2h,042h,07fh,0f6h,0b7h,0f2h	; 8081  .5.....?.v.B....
	defb 082h,0f4h,0b4h,08bh,0d8h,097h,0d8h,08bh,0d8h,097h,0d8h,08eh,0d8h,09ah,0d8h,08eh	; 8091  ................
	defb 0d8h,09ah,0d8h,0fdh,090h,0d8h,09ch,0d8h,090h,0d8h,09ch,0d8h,08dh,0d8h,099h,0d8h	; 80a1  ................
	defb 08dh,0d8h,01eh,099h,0d8h,023h,063h,08bh,0d8h,063h,097h,0d8h,063h,08bh,0d8h,021h	; 80b1  .....#c..c..c..!
	defb 063h,097h,0cch,063h,0cch,08eh,0cch,063h,0cch,063h,09ah,0d8h,063h,08eh,0d8h,063h	; 80c1  c..c...c.c..c..c
	defb 09ah,0d8h,063h,090h,0d8h,026h,063h,09ch,0d8h,063h,090h,0d8h,063h,09ch,0cch,063h	; 80d1  ..c..&c..c..c..c
	defb 0cch,026h,08dh,0cch,063h,0cch,03fh,063h,099h,0d8h,025h,063h,08dh,0d8h,03fh,063h	; 80e1  .&..c.?c..%c..?c
	defb 099h,0d8h,0feh	; 80f1

; ----------------------------------------------------------------------
; DATOS efecto_2: Efecto 2: sin usar
;   0x80f4..0x8108  (20 bytes)
DATA_efecto_2:
	defb 0f6h,035h,0f2h,000h,0f1h,076h,000h,021h,0f6h,076h,0f2h,040h,0f9h,043h,061h,0cch	; 80f4  .5...v.!.v.@.Ca.
	defb 03fh,07fh,0e4h,0feh	; 8104

; ----------------------------------------------------------------------
; DATOS tipos: Los 29 tipos: su rutina y su ficha
;   0x8108..0x817c  (116 bytes)

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS: TABLAS =====
; ----------------------------------------------------------------------
DATA_tipos:
	defw 0821ch,0819ch	; 8108  -> enemigo_recto DATA_fichas
	defw 08274h,081a1h	; 810c  -> enemigo_giro_1 0x81a1
	defw 0828dh,081a1h	; 8110  -> enemigo_giro_2 0x81a1
	defw 082a6h,081adh	; 8114  -> enemigo_sube 0x81ad
	defw 082b7h,081adh	; 8118  -> enemigo_sigue 0x81ad
	defw 08494h,08203h	; 811c  -> disparo_lento 0x8203
	defw 08225h,081f9h	; 8120  -> enemigo_caza 0x81f9
	defw 082c4h,081b2h	; 8124  -> enemigo_aparta 0x81b2
	defw 08318h,081bah	; 8128  -> enemigo_final 0x81ba
	defw 084c0h,08208h	; 812c  -> disparo_seguidor 0x8208
	defw 08332h,081c0h	; 8130  -> enemigo_medio 0x81c0
	defw 08353h,081c5h	; 8134  -> enemigo_cerca 0x81c5
	defw 08362h,081cah	; 8138  -> enemigo_quiebro_1 0x81ca
	defw 08388h,081cfh	; 813c  -> enemigo_quieto 0x81cf
	defw 08389h,081cfh	; 8140  -> enemigo_quiebro_2 0x81cf
	defw 083b2h,081d4h	; 8144  -> enemigo_lento 0x81d4
	defw 08225h,081feh	; 8148  -> enemigo_caza 0x81fe
	defw 083bfh,081d9h	; 814c  -> enemigo_sube_baja 0x81d9
	defw 083e1h,081deh	; 8150  -> enemigo_quiebro_3 0x81de
	defw 084c0h,0820dh	; 8154  -> disparo_seguidor 0x820d
	defw 08494h,08208h	; 8158  -> disparo_lento 0x8208
	defw 084cdh,08208h	; 815c  -> disparo_seguidor_2 0x8208
	defw 08407h,081c5h	; 8160  -> enemigo_cerca_2 0x81c5
	defw 084dah,08208h	; 8164  -> disparo_a_ratos 0x8208
	defw 08416h,081e3h	; 8168  -> enemigo_quiebro_4 0x81e3
	defw 08448h,081efh	; 816c  -> enemigo_quiebro_5 0x81ef
	defw 0846eh,081f4h	; 8170  -> enemigo_quiebro_6 0x81f4
	defw 084f1h,08208h	; 8174  -> disparo_despacio 0x8208
	defw 084feh,08203h	; 8178  -> disparo_recto 0x8203

; ----------------------------------------------------------------------
; DATOS objetos_fichas: Las fichas de los cinco objetos que caen
;   0x817c..0x8186  (10 bytes)
DATA_objetos_fichas:
	defw 08212h,08214h,08216h,08218h,0821ah	; 817c

; ----------------------------------------------------------------------
; DATOS jefes: Los dibujos comprimidos de los tres jefes
;   0x8186..0x818c  (6 bytes)
DATA_jefes:
	defw 0adaah,0aef7h,0b06ch	; 8186  -> DATA_jefe_1_rle DATA_jefe_2_rle DATA_jefe_3_rle

; ----------------------------------------------------------------------
; DATOS jefe_bocas: Las cuatro casillas del centro del jefe en sus cuatro
;   dibujos
;   0x818c..0x819c  (16 bytes)
DATA_jefe_bocas:
	defb 0fah,0fbh,0fch,0fdh	; 818c
	defb 0f6h,0f7h,0f8h,0f9h	; 8190
	defb 0f2h,0f3h,0f4h,0f5h	; 8194
	defb 0e7h,0eah,0e9h,0ech	; 8198

; ----------------------------------------------------------------------
; DATOS fichas: Las fichas: dibujo, puntos, color y, en los que se mueven, que
;   dibujo toca en cada paso
;   0x819c..0x8212  (118 bytes)
DATA_fichas:
	defb 025h,08ch,002h,00eh,000h,0a5h,08ch,002h,00fh,000h,000h,001h,001h,002h,002h,001h	; 819c  %...............
	defb 001h,025h,08eh,002h,00fh,000h,0a5h,08eh,002h,00fh,000h,001h,002h,003h,0a5h,090h	; 81ac  .%..............
	defb 003h,00fh,000h,000h,025h,091h,003h,00fh,000h,0a5h,091h,004h,00fh,000h,025h,092h	; 81bc  ....%.........%.
	defb 004h,00fh,000h,0a5h,092h,001h,00fh,000h,025h,093h,003h,00fh,000h,0a5h,093h,002h	; 81cc  ........%.......
	defb 00fh,000h,025h,094h,002h,00fh,000h,0a5h,094h,001h,00fh,000h,000h,000h,000h,001h	; 81dc  ..%.............
	defb 001h,001h,001h,0a5h,095h,004h,00fh,000h,025h,096h,005h,00fh,000h,0a5h,096h,005h	; 81ec  ........%.......
	defb 004h,000h,025h,097h,002h,004h,000h,025h,098h,000h,00ch,000h,025h,08ch,005h,00ch	; 81fc  ..%....%....%...
	defb 000h,025h,08ch,005h,00ch,000h	; 820c

; ----------------------------------------------------------------------
; DATOS objetos_datos: Dibujo y color de los objetos: 0 y 3
;   0x8212..0x821c  (10 bytes)
DATA_objetos_datos:
	defb 000h,003h	; 8212
	defb 000h,003h	; 8214
	defb 000h,003h	; 8216
	defb 000h,003h	; 8218
	defb 000h,003h	; 821a

; ======================================================================
; CODIGO 0x821c..0x8665  (1097 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS RUTINAS DE LOS ENEMIGOS =====
; ----------------------------------------------------------------------
enemigo_recto:		; Tipo 1, la bola: no se desvia y se acerca de nueve en nueve
	xor a			;821c
	ld (0cd03h),a		;821d   ; ficha: cuadro
	ld b,009h		;8220
	jp acerca		;8222   ; B puntos mas cerca, sin pasar de 0
enemigo_caza:		; Tipos 7 y 17: persigue a la nave, y al pasar por las distancias 0xDF y 0xFF suelta uno del tipo 0x1C. Cuanto mas cerca, mas corre
	xor a			;8225
	ld (0cd03h),a		;8226   ; ficha: cuadro
	ld a,(0cd09h)		;8229   ; ficha: distancia
	and 0dfh		;822c   ; a una de las dos distancias?
	cp 0dfh		;822e
	jr nz,enemigo_caza_8255		;8230
	ld c,01ch		;8232   ; tipo 0x1C
	ld a,(0cd09h)		;8234   ; ficha: distancia
	sub 010h		;8237   ; algo mas cerca que el
	ld (0c878h),a		;8239   ; distancia a la que sale
	ld a,(0cd04h)		;823c   ; ficha: altura
	ld e,a			;823f
	ld a,003h		;8240
	ld (0c903h),a		;8242   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	ld a,(0cd07h)		;8245   ; ficha: lado
	ld d,a			;8248
	xor a			;8249
	ld (0cd11h),a		;824a   ; ficha: alcance
	ld a,001h		;824d
	ld (0cd0eh),a		;824f   ; ficha: (se escribe y no se lee)
	call crea_enemigo		;8252   ; una ficha nueva
enemigo_caza_8255:
	call sigue_nave_lado		;8255   ; cuatro puntos de lado hacia la nave
	ld hl,0cd09h		;8258   ; ficha: distancia
	ld a,004h		;825b   ; cuatro pasos menos el tamano
	push hl			;825d
	ld hl,0cd0fh		;825e   ; ficha: tamano
	sub (hl)			;8261
	pop hl			;8262
	ld b,a			;8263
	inc b			;8264   ; solo mira si es 0
	dec b			;8265
	jr nz,enemigo_caza_826B		;8266
	dec (hl)			;8268
	dec (hl)			;8269
	ret			;826a
enemigo_caza_826B:
	sla b		;826b   ; por cuatro
	sla b		;826d
enemigo_caza_826F:
	dec (hl)			;826f
	ret z			;8270
	djnz enemigo_caza_826F		;8271
	ret			;8273
enemigo_giro_1:		; Tipo 2: ocho dibujos, y un cuadrado empezando por la izquierda; dispara
	ld a,(0cd03h)		;8274   ; ficha: cuadro
	inc a			;8277
	cp 008h		;8278   ; ficha: cuadro: llega a 0x08?
	jr c,enemigo_giro_1_827D		;827a
	xor a			;827c
enemigo_giro_1_827D:
	ld (0cd03h),a		;827d   ; ficha: cuadro
	call cuadrado_1		;8280   ; un cuadrado
	ld c,006h		;8283
	call dispara_si		;8285   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;8288
	jp acerca		;828a   ; B puntos mas cerca, sin pasar de 0
enemigo_giro_2:		; Tipo 3: lo mismo al reves
	ld a,(0cd03h)		;828d   ; ficha: cuadro
	inc a			;8290
	cp 008h		;8291   ; ficha: cuadro: llega a 0x08?
	jr c,enemigo_giro_2_8296		;8293
	xor a			;8295
enemigo_giro_2_8296:
	ld (0cd03h),a		;8296   ; ficha: cuadro
	call cuadrado_2		;8299   ; el mismo al reves
	ld c,006h		;829c
	call dispara_si		;829e   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;82a1
	jp acerca		;82a3   ; B puntos mas cerca, sin pasar de 0
enemigo_sube:		; Tipo 4: recto, y sube en el tercer tramo; dispara
	ld b,000h		;82a6
	ld c,001h		;82a8
	call tramo_hacia		;82aa   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;82ad
	call dispara_si		;82af   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;82b2
	jp acerca		;82b4   ; B puntos mas cerca, sin pasar de 0
enemigo_sigue:		; Tipo 5: sigue a la nave y dispara
	call sigue_nave		;82b7   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld c,006h		;82ba
	call dispara_si		;82bc   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;82bf
	jp acerca		;82c1   ; B puntos mas cerca, sin pasar de 0
enemigo_aparta:		; Tipo 8: en dos tramos se inclina hacia la nave y se va de lado; dispara
	ld a,(0cd0fh)		;82c4   ; ficha: tamano
	cp 003h		;82c7   ; el tramo de mas lejos
	jr nz,enemigo_aparta_82DF		;82c9
	ld hl,0cc03h		;82cb   ; nave: lado
	ld a,(0cd07h)		;82ce   ; ficha: lado
	sub (hl)			;82d1
	jr nc,enemigo_aparta_82D8		;82d2
	ld a,001h		;82d4
	jr enemigo_aparta_82DA		;82d6
enemigo_aparta_82D8:
	ld a,002h		;82d8
enemigo_aparta_82DA:
	ld (0cd03h),a		;82da   ; ficha: cuadro
	jr enemigo_aparta_82FC		;82dd
enemigo_aparta_82DF:
	cp 001h		;82df
	jr nz,enemigo_aparta_82F7		;82e1   ; el de cerca
	ld hl,0cc03h		;82e3   ; nave: lado
	ld a,(0cd07h)		;82e6   ; ficha: lado
	sub (hl)			;82e9
	jr nc,enemigo_aparta_82F0		;82ea
	ld a,001h		;82ec
	jr enemigo_aparta_82F2		;82ee
enemigo_aparta_82F0:
	ld a,002h		;82f0
enemigo_aparta_82F2:
	ld (0cd03h),a		;82f2   ; ficha: cuadro
	jr enemigo_aparta_82FC		;82f5
enemigo_aparta_82F7:
	ld c,006h		;82f7
	call dispara_si		;82f9   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
enemigo_aparta_82FC:
	ld a,(0cd03h)		;82fc   ; ficha: cuadro
	ld hl,0cd07h		;82ff   ; ficha: lado
	ld b,000h		;8302
	cp 001h		;8304   ; ficha: cuadro: es 0x01?
	jr nz,enemigo_aparta_830A		;8306
	ld b,0ffh		;8308   ; a la izquierda
enemigo_aparta_830A:
	cp 002h		;830a
	jr nz,enemigo_aparta_8310		;830c
	ld b,001h		;830e   ; a la derecha
enemigo_aparta_8310:
	ld a,(hl)			;8310   ; ficha: lado
	add a,b			;8311
	ld (hl),a			;8312   ; a ficha: lado
	ld b,008h		;8313
	jp acerca		;8315   ; B puntos mas cerca, sin pasar de 0
enemigo_final:		; Tipo 9: recto, y sigue a la nave en los dos ultimos tramos; dispara
	ld a,(0cd03h)		;8318   ; ficha: cuadro
	or a			;831b   ; ficha: cuadro: 0?
	jr nz,enemigo_final_8325		;831c
	ld c,006h		;831e
	call dispara_si		;8320   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	jr enemigo_final_8325		;8323
enemigo_final_8325:
	ld a,(0cd0fh)		;8325   ; ficha: tamano
	cp 002h		;8328   ; ficha: tamano: llega a 0x02?
	call c,sigue_nave		;832a   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,008h		;832d
	jp acerca		;832f   ; B puntos mas cerca, sin pasar de 0
enemigo_medio:		; Tipo 11: en el tramo mas lejano sigue a la nave y dispara; luego, recto
	ld a,(0cd0fh)		;8332   ; ficha: tamano
	cp 003h		;8335   ; ficha: tamano: llega a 0x03?
	jr nc,enemigo_medio_833E		;8337
	ld b,008h		;8339
	jp acerca		;833b   ; B puntos mas cerca, sin pasar de 0
enemigo_medio_833E:
	call sigue_nave		;833e   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld c,006h		;8341
	call dispara_si		;8343   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld a,(0cd0fh)		;8346   ; ficha: tamano
	cp 002h		;8349   ; ficha: tamano: llega a 0x02?
	call c,sigue_nave		;834b   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,008h		;834e
	jp acerca		;8350   ; B puntos mas cerca, sin pasar de 0
enemigo_cerca:		; Tipo 12: recto, y de cerca sigue a la nave
	ld a,(0cd0fh)		;8353   ; ficha: tamano
	cp 002h		;8356   ; ficha: tamano: llega a 0x02?
	jr nc,enemigo_cerca_835D		;8358
	call sigue_nave		;835a   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
enemigo_cerca_835D:
	ld b,008h		;835d
	jp acerca		;835f   ; B puntos mas cerca, sin pasar de 0
enemigo_quiebro_1:		; Tipo 13: a la izquierda, a la derecha dos tramos, y al final sigue a la nave; dispara
	ld a,(0cd0fh)		;8362   ; ficha: tamano
	or a			;8365   ; ficha: tamano: 0?
	call z,sigue_nave		;8366   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;8369
	ld c,001h		;836b
	call tramo_hacia		;836d   ; en el tramo C, ocho puntos hacia B
	ld b,002h		;8370
	ld c,002h		;8372
	call tramo_hacia		;8374   ; en el tramo C, ocho puntos hacia B
	ld b,003h		;8377
	ld c,003h		;8379
	call tramo_hacia		;837b   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;837e
	call dispara_si		;8380   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;8383
	jp acerca		;8385   ; B puntos mas cerca, sin pasar de 0
enemigo_quieto:		; Tipo 14: un `ret`. Ni se mueve ni se acerca
	ret			;8388
enemigo_quiebro_2:		; Tipo 15: sigue de lejos, baja y se va a la derecha; dispara
	ld b,002h		;8389
	ld c,000h		;838b
	call tramo_hacia		;838d   ; en el tramo C, ocho puntos hacia B
	ld b,002h		;8390
	ld c,001h		;8392
	call tramo_hacia		;8394   ; en el tramo C, ocho puntos hacia B
	ld b,001h		;8397
	ld c,002h		;8399
	call tramo_hacia		;839b   ; en el tramo C, ocho puntos hacia B
	ld a,(0cd0fh)		;839e   ; ficha: tamano
	cp 003h		;83a1   ; ficha: tamano: es 0x03?
	jr nz,enemigo_quiebro_2_83A8		;83a3
	call sigue_nave		;83a5   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
enemigo_quiebro_2_83A8:
	ld c,006h		;83a8
	call dispara_si		;83aa   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;83ad
	jp acerca		;83af   ; B puntos mas cerca, sin pasar de 0
enemigo_lento:		; Tipo 16: sigue a la nave, de dos en dos; dispara
	call sigue_nave		;83b2   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld c,006h		;83b5
	call dispara_si		;83b7   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,002h		;83ba
	jp acerca		;83bc   ; B puntos mas cerca, sin pasar de 0
enemigo_sube_baja:		; Tipo 18: sigue a la nave en los dos tramos lejanos, sube y al final baja; dispara
	ld b,001h		;83bf
	ld c,000h		;83c1
	call tramo_hacia		;83c3   ; en el tramo C, ocho puntos hacia B
	ld b,000h		;83c6
	ld c,001h		;83c8
	call tramo_hacia		;83ca   ; en el tramo C, ocho puntos hacia B
	ld a,(0cd0fh)		;83cd   ; ficha: tamano
	cp 002h		;83d0   ; ficha: tamano: llega a 0x02?
	jr c,enemigo_sube_baja_83D7		;83d2
	call sigue_nave		;83d4   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
enemigo_sube_baja_83D7:
	ld c,006h		;83d7
	call dispara_si		;83d9   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;83dc
	jp acerca		;83de   ; B puntos mas cerca, sin pasar de 0
enemigo_quiebro_3:		; Tipo 19: izquierda, arriba, derecha y a por la nave; dispara
	ld a,(0cd0fh)		;83e1   ; ficha: tamano
	or a			;83e4   ; ficha: tamano: 0?
	call z,sigue_nave		;83e5   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;83e8
	ld c,001h		;83ea
	call tramo_hacia		;83ec   ; en el tramo C, ocho puntos hacia B
	ld b,000h		;83ef
	ld c,002h		;83f1
	call tramo_hacia		;83f3   ; en el tramo C, ocho puntos hacia B
	ld b,003h		;83f6
	ld c,003h		;83f8
	call tramo_hacia		;83fa   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;83fd
	call dispara_si		;83ff   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;8402
	jp acerca		;8404   ; B puntos mas cerca, sin pasar de 0
enemigo_cerca_2:		; Tipo 23: como el 12
	ld a,(0cd0fh)		;8407   ; ficha: tamano
	cp 002h		;840a   ; ficha: tamano: llega a 0x02?
	jr nc,enemigo_cerca_2_8411		;840c
	call sigue_nave		;840e   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
enemigo_cerca_2_8411:
	ld b,008h		;8411
	jp acerca		;8413   ; B puntos mas cerca, sin pasar de 0
enemigo_quiebro_4:		; Tipo 25: como el 19, y con ocho dibujos
	ld a,(0cd03h)		;8416   ; ficha: cuadro
	inc a			;8419
	cp 008h		;841a   ; ficha: cuadro: llega a 0x08?
	jr c,enemigo_quiebro_4_841F		;841c
	xor a			;841e
enemigo_quiebro_4_841F:
	ld (0cd03h),a		;841f   ; ficha: cuadro
	ld a,(0cd0fh)		;8422   ; ficha: tamano
	or a			;8425   ; ficha: tamano: 0?
	call z,sigue_nave		;8426   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;8429
	ld c,001h		;842b
	call tramo_hacia		;842d   ; en el tramo C, ocho puntos hacia B
	ld b,000h		;8430
	ld c,002h		;8432
	call tramo_hacia		;8434   ; en el tramo C, ocho puntos hacia B
	ld b,003h		;8437
	ld c,003h		;8439
	call tramo_hacia		;843b   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;843e
	call dispara_si		;8440   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;8443
	jp acerca		;8445   ; B puntos mas cerca, sin pasar de 0
enemigo_quiebro_5:		; Tipo 26: como el 19
	ld a,(0cd0fh)		;8448   ; ficha: tamano
	or a			;844b   ; ficha: tamano: 0?
	call z,sigue_nave		;844c   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;844f
	ld c,001h		;8451
	call tramo_hacia		;8453   ; en el tramo C, ocho puntos hacia B
	ld b,000h		;8456
	ld c,002h		;8458
	call tramo_hacia		;845a   ; en el tramo C, ocho puntos hacia B
	ld b,003h		;845d
	ld c,003h		;845f
	call tramo_hacia		;8461   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;8464
	call dispara_si		;8466   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;8469
	jp acerca		;846b   ; B puntos mas cerca, sin pasar de 0
enemigo_quiebro_6:		; Tipo 27: como el 19
	ld a,(0cd0fh)		;846e   ; ficha: tamano
	or a			;8471   ; ficha: tamano: 0?
	call z,sigue_nave		;8472   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;8475
	ld c,001h		;8477
	call tramo_hacia		;8479   ; en el tramo C, ocho puntos hacia B
	ld b,000h		;847c
	ld c,002h		;847e
	call tramo_hacia		;8480   ; en el tramo C, ocho puntos hacia B
	ld b,003h		;8483
	ld c,003h		;8485
	call tramo_hacia		;8487   ; en el tramo C, ocho puntos hacia B
	ld c,006h		;848a
	call dispara_si		;848c   ; suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld b,008h		;848f
	jp acerca		;8491   ; B puntos mas cerca, sin pasar de 0
disparo_lento:		; Tipos 6 y 21 (los disparos enemigos): cada tramo con su velocidad, y siguen a la nave en los tres primeros
	ld a,(0cd0fh)		;8494   ; ficha: tamano
	cp 002h		;8497   ; ficha: tamano: es 0x02?
	jr nz,disparo_lento_84A3		;8499
	call sigue_nave		;849b   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,004h		;849e
	jp acerca		;84a0   ; B puntos mas cerca, sin pasar de 0
disparo_lento_84A3:
	cp 001h		;84a3
	jr nz,disparo_lento_84AF		;84a5
	call sigue_nave		;84a7   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,003h		;84aa
	jp acerca		;84ac   ; B puntos mas cerca, sin pasar de 0
disparo_lento_84AF:
	cp 003h		;84af
	jr nz,disparo_lento_84BB		;84b1
	call sigue_nave		;84b3   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,004h		;84b6
	jp acerca		;84b8   ; B puntos mas cerca, sin pasar de 0
disparo_lento_84BB:
	ld b,002h		;84bb
	jp acerca		;84bd   ; B puntos mas cerca, sin pasar de 0
disparo_seguidor:		; Tipos 10 y 20: de cerca siguen a la nave
	ld a,(0cd0fh)		;84c0   ; ficha: tamano
	cp 002h		;84c3   ; ficha: tamano: llega a 0x02?
	call c,sigue_nave		;84c5   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,008h		;84c8
	jp acerca		;84ca   ; B puntos mas cerca, sin pasar de 0
disparo_seguidor_2:		; Tipo 22: igual
	ld a,(0cd0fh)		;84cd   ; ficha: tamano
	cp 002h		;84d0   ; ficha: tamano: llega a 0x02?
	call c,sigue_nave		;84d2   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,008h		;84d5
	jp acerca		;84d7   ; B puntos mas cerca, sin pasar de 0
disparo_a_ratos:		; Tipo 24: sigue a la nave en dos de los cuatro tramos
	ld a,(0cd0fh)		;84da   ; ficha: tamano
	or a			;84dd   ; ficha: tamano: 0?
	jr nz,disparo_a_ratos_84E5		;84de
	push af			;84e0
	call sigue_nave		;84e1   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	pop af			;84e4
disparo_a_ratos_84E5:
	cp 002h		;84e5
	jr nz,disparo_a_ratos_84EC		;84e7
	call sigue_nave		;84e9   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
disparo_a_ratos_84EC:
	ld b,008h		;84ec
	jp acerca		;84ee   ; B puntos mas cerca, sin pasar de 0
disparo_despacio:		; Tipo 28: como el 10, de dos en dos
	ld a,(0cd0fh)		;84f1   ; ficha: tamano
	cp 002h		;84f4   ; ficha: tamano: llega a 0x02?
	call c,sigue_nave		;84f6   ; dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de
	ld b,002h		;84f9
	jp acerca		;84fb   ; B puntos mas cerca, sin pasar de 0
disparo_recto:		; Tipo 29: recto
	ld b,008h		;84fe
	jp acerca		;8500   ; B puntos mas cerca, sin pasar de 0

; ----------------------------------------------------------------------
; --- lo que comparten ---
; ----------------------------------------------------------------------
cuadrado_1:		; Un cuadrado: cada tramo, ocho puntos hacia un lado
	ld hl,0cd07h		;8503   ; ficha: lado
	ld a,(0cd0fh)		;8506   ; ficha: tamano
	cp 001h		;8509   ; ficha: tamano: es 0x01?
	jr nz,cuadrado_1_8513		;850b
	push af			;850d
	ld a,(hl)			;850e   ; ficha: lado
	sub 008h		;850f
	ld (hl),a			;8511   ; a ficha: lado
	pop af			;8512
cuadrado_1_8513:
	cp 002h		;8513
	jr nz,cuadrado_1_851D		;8515
	push af			;8517
	ld a,(hl)			;8518   ; ficha: lado
	add a,008h		;8519
	ld (hl),a			;851b   ; a ficha: lado
	pop af			;851c
cuadrado_1_851D:
	ld hl,0cd04h		;851d   ; ficha: altura
	cp 003h		;8520
	jr nz,cuadrado_1_852A		;8522
	push af			;8524
	ld a,(hl)			;8525   ; ficha: altura
	add a,008h		;8526
	ld (hl),a			;8528   ; a ficha: altura
	pop af			;8529
cuadrado_1_852A:
	or a			;852a
	jr nz,cuadrado_1_8538		;852b
	ld a,(hl)			;852d   ; ficha: altura
	sub 008h		;852e
	ld (hl),a			;8530   ; a ficha: altura
	ld hl,0cd07h		;8531   ; ficha: lado
	ld a,(hl)			;8534   ; ficha: lado
	sub 008h		;8535
	ld (hl),a			;8537   ; a ficha: lado
cuadrado_1_8538:
	ret			;8538
cuadrado_2:		; El mismo al reves
	ld hl,0cd07h		;8539   ; ficha: lado
	ld a,(0cd0fh)		;853c   ; ficha: tamano
	cp 001h		;853f   ; ficha: tamano: es 0x01?
	jr nz,cuadrado_2_8549		;8541
	push af			;8543
	ld a,(hl)			;8544   ; ficha: lado
	add a,008h		;8545
	ld (hl),a			;8547   ; a ficha: lado
	pop af			;8548
cuadrado_2_8549:
	cp 002h		;8549
	jr nz,cuadrado_2_8553		;854b
	push af			;854d
	ld a,(hl)			;854e   ; ficha: lado
	sub 008h		;854f
	ld (hl),a			;8551   ; a ficha: lado
	pop af			;8552
cuadrado_2_8553:
	ld hl,0cd04h		;8553   ; ficha: altura
	cp 003h		;8556
	jr nz,cuadrado_2_8560		;8558
	push af			;855a
	ld a,(hl)			;855b   ; ficha: altura
	sub 008h		;855c
	ld (hl),a			;855e   ; a ficha: altura
	pop af			;855f
cuadrado_2_8560:
	or a			;8560
	jr nz,cuadrado_2_856E		;8561
	ld a,(hl)			;8563   ; ficha: altura
	add a,008h		;8564
	ld (hl),a			;8566   ; a ficha: altura
	ld hl,0cd07h		;8567   ; ficha: lado
	ld a,(hl)			;856a   ; ficha: lado
	add a,008h		;856b
	ld (hl),a			;856d   ; a ficha: lado
cuadrado_2_856E:
	ret			;856e
tramo_hacia:		; En el tramo C, ocho puntos hacia B: 0 arriba, 1 abajo, 2 derecha y 3 izquierda
	ld a,(0cd0fh)		;856f   ; ficha: tamano
	sub c			;8572
	jr nz,tramo_hacia_85A3		;8573
	ld a,b			;8575   ; es su tramo
	ld hl,0cd04h		;8576   ; ficha: altura
	or a			;8579
	jr nz,tramo_hacia_8582		;857a
	push af			;857c
	ld a,(hl)			;857d   ; ficha: altura
	add a,008h		;857e
	ld (hl),a			;8580   ; a ficha: altura
	pop af			;8581
tramo_hacia_8582:
	cp 001h		;8582
	jr nz,tramo_hacia_858C		;8584
	push af			;8586
	ld a,(hl)			;8587   ; ficha: altura
	sub 008h		;8588
	ld (hl),a			;858a   ; a ficha: altura
	pop af			;858b
tramo_hacia_858C:
	ld hl,0cd07h		;858c   ; ficha: lado
	cp 002h		;858f
	jr nz,tramo_hacia_8599		;8591
	push af			;8593
	ld a,(hl)			;8594   ; ficha: lado
	add a,008h		;8595
	ld (hl),a			;8597   ; a ficha: lado
	pop af			;8598
tramo_hacia_8599:
	cp 003h		;8599
	jr nz,tramo_hacia_85A3		;859b
	push af			;859d
	ld a,(hl)			;859e   ; ficha: lado
	sub 008h		;859f
	ld (hl),a			;85a1   ; a ficha: lado
	pop af			;85a2
tramo_hacia_85A3:
	ret			;85a3
sigue_nave:		; Dos puntos de lado y cuatro de altura hacia la nave, si esta a mas de ocho
	ld hl,0cd08h		;85a4   ; ficha: columna
	ld a,(0cc03h)		;85a7   ; la columna de la nave
	add a,058h		;85aa
	ld b,a			;85ac
	ld a,(hl)			;85ad   ; ficha: columna
	ld hl,0cd07h		;85ae   ; ficha: lado
	push af			;85b1
	push bc			;85b2
	sub b			;85b3
	jr nc,sigue_nave_85B8		;85b4
	neg		;85b6   ; sin signo
sigue_nave_85B8:
	cp 008h		;85b8   ; a menos de ocho, no
	jr nc,sigue_nave_85C0		;85ba
	pop bc			;85bc
	pop af			;85bd
	jr sigue_nave_85D3		;85be
sigue_nave_85C0:
	pop bc			;85c0
	pop af			;85c1
	cp b			;85c2
	jr nc,sigue_nave_85CD		;85c3
	push af			;85c5
	ld a,(hl)			;85c6   ; ficha: lado
	add a,002h		;85c7
	ld (hl),a			;85c9   ; a ficha: lado
	pop af			;85ca
	jr sigue_nave_85D3		;85cb
sigue_nave_85CD:
	push af			;85cd   ; se guarda
	ld a,(hl)			;85ce   ; ficha: lado
	sub 002h		;85cf
	ld (hl),a			;85d1   ; a ficha: lado
	pop af			;85d2
sigue_nave_85D3:
	ld hl,0cd04h		;85d3   ; ficha: altura
	ld a,(0cc02h)		;85d6   ; su altura
	ld b,a			;85d9
	inc b			;85da
	ld a,(hl)			;85db   ; ficha: altura
	push af			;85dc
	push bc			;85dd
	sub b			;85de
	jr nc,sigue_nave_85E3		;85df
	neg		;85e1   ; sin signo
sigue_nave_85E3:
	cp 008h		;85e3
	jr nc,sigue_nave_85EA		;85e5
	pop bc			;85e7
	pop af			;85e8
	ret			;85e9
sigue_nave_85EA:
	pop bc			;85ea
	pop af			;85eb
	cp b			;85ec
	jr c,sigue_nave_85F5		;85ed
	push af			;85ef
	ld a,(hl)			;85f0   ; ficha: altura
	sub 004h		;85f1
	ld (hl),a			;85f3   ; a ficha: altura
	pop af			;85f4
sigue_nave_85F5:
	cp b			;85f5
	jr nc,sigue_nave_85FE		;85f6
	push af			;85f8
	ld a,(hl)			;85f9   ; ficha: altura
	add a,004h		;85fa
	ld (hl),a			;85fc   ; a ficha: altura
	pop af			;85fd
sigue_nave_85FE:
	ret			;85fe
sigue_nave_lado:		; Cuatro puntos de lado hacia la nave
	ld hl,0cd08h		;85ff   ; ficha: columna
	ld a,(0cc03h)		;8602   ; nave: lado
	add a,058h		;8605
	ld b,a			;8607
	ld a,(hl)			;8608   ; ficha: columna
	ld hl,0cd07h		;8609   ; ficha: lado
	push af			;860c
	push bc			;860d
	sub b			;860e
	jr nc,sigue_nave_lado_8613		;860f
	neg		;8611   ; sin signo
sigue_nave_lado_8613:
	cp 008h		;8613
	jr nc,sigue_nave_lado_861A		;8615
	pop bc			;8617
	pop af			;8618
	ret			;8619
sigue_nave_lado_861A:
	pop bc			;861a
	pop af			;861b
	cp b			;861c
	jr nc,sigue_nave_lado_8627		;861d
	push af			;861f
	ld a,(hl)			;8620   ; ficha: lado
	add a,004h		;8621
	ld (hl),a			;8623   ; a ficha: lado
	pop af			;8624
	jr sigue_nave_lado_862D		;8625
sigue_nave_lado_8627:
	push af			;8627   ; se guarda
	ld a,(hl)			;8628   ; ficha: lado
	sub 004h		;8629
	ld (hl),a			;862b   ; a ficha: lado
	pop af			;862c
sigue_nave_lado_862D:
	ret			;862d
dispara_si:		; Suelta uno del tipo C al pasar por las distancias 0xDF y 0xBF
	ld hl,0cd09h		;862e   ; ficha: distancia
	ld a,(hl)			;8631   ; ficha: distancia
	cp 0dfh		;8632   ; ficha: distancia: es 0xDF?
	call z,dispara		;8634   ; un enemigo del tipo C en el sitio de este
	cp 0bfh		;8637
	call z,dispara		;8639   ; un enemigo del tipo C en el sitio de este
	ret			;863c
dispara:		; Un enemigo del tipo C en el sitio de este
	ld a,(0cd09h)		;863d   ; ficha: distancia
	ld (0c878h),a		;8640   ; distancia a la que sale
	ld a,(0cd04h)		;8643   ; ficha: altura
	ld e,a			;8646
	ld a,003h		;8647
	ld (0c903h),a		;8649   ; de donde sale el enemigo: la orden menos 1; 4, del jefe
	ld a,(0cd07h)		;864c   ; ficha: lado
	ld d,a			;864f
	xor a			;8650
	ld (0cd11h),a		;8651   ; ficha: alcance
	ld a,001h		;8654
	ld (0cd0eh),a		;8656   ; ficha: (se escribe y no se lee)
	call crea_enemigo		;8659   ; una ficha nueva
	ret			;865c
acerca:		; B puntos mas cerca, sin pasar de 0
	ld hl,0cd09h		;865d   ; ficha: distancia
acerca_8660:
	dec (hl)			;8660   ; ficha: distancia: uno menos
	ret z			;8661
	djnz acerca_8660		;8662
	ret			;8664

; ----------------------------------------------------------------------
; DATOS nave_dibujos: La nave en sus cinco posturas, de 16x16 y dos colores
;   0x8665..0x87a5  (320 bytes)

; ----------------------------------------------------------------------
; ===== DIBUJOS =====
; ----------------------------------------------------------------------
DATA_nave_dibujos:
	defb 000h,000h,000h,000h,000h,003h,01fh,072h,0e1h,01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f8h,04eh,087h,078h,000h,000h,000h,000h,000h,000h	; 8665  .......r...............N.x......
	defb 000h,000h,000h,000h,000h,000h,000h,00dh,01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h,078h,000h,000h,000h,000h,000h,000h,000h	; 8685  ........................x.......
	defb 000h,000h,000h,00fh,019h,017h,017h,01fh,01fh,039h,031h,032h,07ch,060h,040h,000h,000h,00eh,07ch,0f8h,0c8h,088h,090h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h	; 86a5  .........912|`@...|.............
	defb 000h,000h,000h,000h,006h,008h,008h,000h,000h,006h,00eh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,030h,070h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86c5  ....................0p`.........
	defb 000h,070h,03eh,01fh,013h,011h,009h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,098h,0e8h,0e8h,0f8h,0f8h,09ch,08ch,04ch,03eh,006h,002h,000h	; 86e5  .p>........................L>...
	defb 000h,000h,000h,000h,00ch,00eh,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,010h,010h,000h,000h,060h,070h,030h,000h,000h,000h,000h	; 8705  ....................`....`p0....
	defb 000h,000h,000h,000h,000h,000h,01eh,0e1h,072h,03fh,00bh,005h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,078h,087h,04eh,0fch,0d0h,0a0h,0c0h,080h,000h,000h	; 8725  ........r?............x.N.......
	defb 000h,000h,000h,000h,000h,000h,000h,01eh,00dh,000h,004h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,0b0h,000h,020h,040h,000h,000h,000h,000h	; 8745  .......................x.. @....
	defb 000h,000h,001h,003h,005h,00bh,03fh,072h,0e1h,01eh,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0a0h,0d0h,0fch,04eh,087h,078h,000h,000h,000h,000h,000h,000h	; 8765  ......?r...............N.x......
	defb 000h,000h,000h,000h,002h,004h,000h,00dh,01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,020h,000h,0b0h,078h,000h,000h,000h,000h,000h,000h,000h	; 8785  ....................@ ..x.......

; ----------------------------------------------------------------------
; DATOS sombras: La sombra, en cuatro tamanos
;   0x87a5..0x8825  (128 bytes)
DATA_sombras:
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; 87a5  ................................
	defb 000h,000h,000h,000h,000h,003h,007h,007h,007h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0e0h,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h	; 87c5  ................................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 87e5  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 8805  ................................

; ----------------------------------------------------------------------
; DATOS armas_dibujos: Los disparos y las bombas, cada uno en cuatro tamanos
;   0x8825..0x8c25  (1024 bytes)
DATA_armas_dibujos:
	defb 000h,000h,000h,000h,000h,000h,000h,030h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,00ch,000h,000h,000h,000h,000h,000h,000h	; 8825  .......00.......................
	defb 000h,000h,000h,000h,000h,000h,000h,018h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,000h,000h,000h,000h,000h,000h,000h	; 8845  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,030h,000h,000h,000h,000h,000h,000h,000h	; 8865  .......................00.......
	defb 000h,000h,000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h,000h,000h	; 8885  .......................``.......
	defb 000h,000h,000h,000h,000h,000h,060h,0f0h,0f0h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,00fh,00fh,006h,000h,000h,000h,000h,000h,000h	; 88a5  ......`..`......................
	defb 000h,000h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h,000h,000h,000h,000h	; 88c5  .......<<..............<<.......
	defb 000h,000h,000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h,000h,000h	; 88e5  .......................``.......
	defb 000h,000h,000h,000h,000h,000h,000h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,040h,000h,000h,000h,000h,000h,000h,000h	; 8905  .......................@@.......
	defb 030h,078h,078h,030h,000h,000h,000h,000h,000h,000h,000h,000h,060h,0f0h,0f0h,060h,00ch,01eh,01eh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,006h,00fh,00fh,006h	; 8925  0xx0........`..`................
	defb 000h,000h,00ch,01eh,01eh,00ch,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h,000h,000h,030h,078h,078h,030h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h	; 8945  ...........<<.....0xx0.....<<...
	defb 000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h	; 8965  ....................``....``....
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,080h,080h,000h,000h,000h,000h,000h	; 8985  ................................
	defb 000h,000h,000h,000h,000h,001h,007h,00eh,03eh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,070h,07ch,0e0h,080h,000h,000h,000h,000h,000h	; 89a5  ........>..............p|.......
	defb 000h,000h,000h,000h,000h,000h,001h,003h,00eh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,070h,0c0h,000h,000h,000h,000h,000h,000h	; 89c5  ........................p.......
	defb 000h,000h,000h,000h,000h,000h,000h,001h,006h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,060h,080h,000h,000h,000h,000h,000h,000h	; 89e5  ........................`.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h	; 8a05  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,01fh,07ch,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0f8h,03eh,007h,000h,000h,000h,000h	; 8a25  ..........|...............>.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,01fh,07ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0f8h,03eh,000h,000h,000h,000h,000h	; 8a45  ..........|...............>.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,007h,01ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,038h,000h,000h,000h,000h,000h	; 8a65  ..........................8.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,000h,000h,000h,000h,000h	; 8a85  ..........................`.....
	defb 000h,000h,000h,000h,000h,00fh,03fh,0ffh,0ffh,03fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0fch,0ffh,0ffh,0fch,0f0h,000h,000h,000h,000h,000h	; 8aa5  ......?..?......................
	defb 000h,000h,000h,000h,000h,003h,00fh,03fh,03fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0fch,0fch,0f0h,0c0h,000h,000h,000h,000h,000h	; 8ac5  .......??.......................
	defb 000h,000h,000h,000h,000h,000h,003h,00fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0f0h,0c0h,000h,000h,000h,000h,000h,000h	; 8ae5  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h	; 8b05  ................................
	defb 000h,000h,000h,000h,000h,000h,018h,03ch,066h,03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,066h,03ch,018h,000h,000h,000h,000h,000h	; 8b25  .......<f<.............<f<......
	defb 000h,000h,000h,000h,000h,000h,000h,03ch,07eh,03ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03ch,07eh,03ch,000h,000h,000h,000h,000h,000h	; 8b45  .......<~<.............<~<......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,01eh,01ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,038h,000h,000h,000h,000h,000h,000h	; 8b65  ........................x8......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,000h,000h,000h,000h,000h,000h	; 8b85  ................................
	defb 000h,000h,000h,000h,000h,003h,01fh,07fh,0f3h,07fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f8h,0feh,0cfh,0feh,000h,000h,000h,000h,000h,000h	; 8ba5  ................................
	defb 000h,000h,000h,000h,000h,003h,01fh,03fh,077h,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f8h,0fch,0eeh,0f8h,000h,000h,000h,000h,000h,000h	; 8bc5  .......?w.......................
	defb 000h,000h,000h,000h,000h,001h,007h,00fh,01fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f8h,0f0h,000h,000h,000h,000h,000h,000h	; 8be5  ................................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0c0h,000h,000h,000h,000h,000h,000h	; 8c05  ................................

; ----------------------------------------------------------------------
; DATOS enemigos_dibujos: Los enemigos, cada uno en cuatro tamanos de 16x16;
;   el primero es la bola
;   0x8c25..0x98a5  (3200 bytes)
DATA_enemigos_dibujos:
	defb 007h,01fh,03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,07eh,03ch,01fh,007h,0e0h,0f8h,0fch,0feh,0feh,0ffh,0fbh,0fbh,0f3h,0f3h,0e7h,086h,00eh,03ch,0f8h,0e0h	; 8c25  ..?.........~<...............<..
	defb 000h,000h,003h,00fh,01fh,01fh,03fh,03fh,03fh,03fh,01fh,01fh,00eh,003h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0ech,0ech,0c8h,098h,030h,0c0h,000h,000h	; 8c45  ......????..................0...
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,006h,003h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0d0h,0b0h,060h,0c0h,000h,000h,000h,000h	; 8c65  ..........................`.....
	defb 000h,000h,000h,000h,000h,001h,003h,007h,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0a0h,040h,080h,000h,000h,000h,000h,000h	; 8c85  .........................@......
	defb 000h,000h,018h,004h,0e2h,03ah,01dh,00bh,005h,003h,002h,001h,001h,000h,000h,000h,000h,000h,018h,020h,047h,05ch,0b8h,0d0h,0a0h,0c0h,040h,080h,080h,000h,000h,000h	; 8ca5  .....:............. G\....@.....
	defb 000h,000h,000h,000h,004h,032h,01dh,00bh,005h,003h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,020h,04ch,0b8h,0d0h,0a0h,0c0h,040h,080h,000h,000h,000h,000h	; 8cc5  .....2.............. L....@.....
	defb 000h,000h,000h,000h,000h,002h,009h,007h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,090h,0e0h,040h,080h,000h,000h,000h,000h,000h,000h	; 8ce5  .....................@..@.......
	defb 000h,000h,000h,000h,000h,000h,002h,005h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0a0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 8d05  ......................@.........
	defb 000h,000h,018h,004h,002h,002h,00dh,0fbh,01dh,007h,002h,001h,001h,000h,000h,000h,000h,000h,018h,020h,040h,040h,0b0h,0dfh,0b8h,0e0h,040h,080h,080h,000h,000h,000h	; 8d25  ................... @@....@.....
	defb 000h,000h,000h,000h,004h,002h,005h,03bh,005h,003h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,020h,040h,0a0h,0dch,0a0h,0c0h,040h,080h,000h,000h,000h,000h	; 8d45  .......;............ @....@.....
	defb 000h,000h,000h,000h,000h,002h,001h,003h,00fh,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,0c0h,0f0h,040h,080h,000h,000h,000h,000h,000h	; 8d65  .....................@...@......
	defb 000h,000h,000h,000h,000h,000h,002h,001h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,0e0h,080h,000h,000h,000h,000h,000h,000h	; 8d85  ......................@.........
	defb 000h,000h,018h,004h,002h,002h,005h,00bh,00dh,00fh,01ah,031h,0e1h,000h,000h,000h,000h,000h,018h,020h,040h,040h,0a0h,0d0h,0b0h,0f0h,058h,08ch,087h,000h,000h,000h	; 8da5  ...........1....... @@....X.....
	defb 000h,000h,000h,000h,004h,002h,001h,003h,005h,00fh,01ah,031h,000h,000h,000h,000h,000h,000h,000h,000h,020h,040h,080h,0c0h,0a0h,0f0h,058h,08ch,000h,000h,000h,000h	; 8dc5  ...........1........ @....X.....
	defb 000h,000h,000h,000h,000h,002h,001h,003h,005h,00ah,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,0c0h,0a0h,050h,080h,000h,000h,000h,000h,000h	; 8de5  .....................@...P......
	defb 000h,000h,000h,000h,000h,002h,001h,003h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,0c0h,0a0h,000h,000h,000h,000h,000h,000h,000h	; 8e05  .....................@..........
	defb 000h,000h,000h,000h,000h,000h,007h,018h,03fh,07fh,079h,07fh,03fh,01fh,078h,0c7h,000h,000h,000h,000h,000h,000h,0e0h,018h,0fch,0feh,09eh,0feh,0fch,0f8h,01eh,0e3h	; 8e25  ........?.y.?.x.................
	defb 000h,000h,000h,000h,000h,000h,000h,003h,00ch,01fh,03fh,039h,03fh,01fh,038h,067h,000h,000h,000h,000h,000h,000h,000h,0c0h,030h,0f8h,0fch,09ch,0fch,0f8h,01ch,0e6h	; 8e45  ..........?9?.8g........0.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,00fh,00dh,007h,01eh,031h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0f0h,0b0h,0e0h,078h,08ch	; 8e65  ...............1..........`...x.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,007h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,098h	; 8e85  ................................
	defb 000h,000h,038h,060h,0e0h,0d3h,0cfh,0cfh,0ceh,0cch,0cch,0ceh,0d3h,0e0h,060h,038h,000h,000h,01ch,006h,007h,0cbh,0f3h,0f3h,073h,033h,033h,073h,0cbh,007h,006h,01ch	; 8ea5  ..8`..........`8........s33s....
	defb 000h,000h,000h,00ch,010h,030h,02bh,027h,026h,026h,02bh,030h,010h,00ch,000h,000h,000h,000h,000h,030h,008h,00ch,0d4h,0e4h,064h,064h,0d4h,00ch,008h,030h,000h,000h	; 8ec5  .....0+'&&+0.......0....dd...0..
	defb 000h,000h,000h,000h,000h,004h,008h,015h,013h,015h,008h,004h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,010h,0a8h,0c8h,0a8h,010h,020h,000h,000h,000h,000h	; 8ee5  ..................... ..... ....
	defb 000h,000h,000h,000h,000h,000h,002h,005h,005h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0a0h,0a0h,040h,000h,000h,000h,000h,000h,000h	; 8f05  ......................@..@......
	defb 000h,001h,003h,000h,000h,001h,023h,067h,047h,07fh,067h,073h,039h,01dh,00fh,007h,000h,0f0h,078h,05ch,04eh,0e7h,0f3h,0ffh,093h,016h,030h,0e0h,000h,040h,0c0h,080h	; 8f25  ......#gG.gs9.....x\N.....0..@..
	defb 000h,000h,000h,000h,001h,000h,000h,008h,011h,01fh,011h,018h,00ch,007h,003h,000h,000h,000h,000h,0f0h,058h,04ch,046h,0e6h,0f2h,09ch,0b0h,0e0h,040h,040h,080h,000h	; 8f45  ....................XLF.....@@..
	defb 000h,000h,000h,000h,001h,000h,000h,009h,00fh,00bh,005h,003h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0d0h,0f0h,090h,000h,000h,080h,000h,000h,000h,000h	; 8f65  ................................
	defb 000h,000h,000h,000h,000h,001h,000h,005h,006h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,040h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f85  .......................@........
	defb 000h,00fh,01eh,03ah,072h,0e7h,0cfh,0ffh,0c9h,068h,00ch,007h,000h,002h,003h,001h,000h,080h,0c0h,000h,000h,080h,0c4h,0e6h,0e2h,0feh,0e6h,0ceh,09ch,0b8h,0f0h,0e0h	; 8fa5  ...:r....h......................
	defb 000h,000h,000h,00fh,01ah,032h,062h,067h,04fh,039h,00dh,007h,002h,002h,001h,000h,000h,000h,000h,000h,080h,000h,000h,010h,088h,0f8h,088h,018h,030h,0e0h,0c0h,000h	; 8fc5  .....2bgO9..................0...
	defb 000h,000h,000h,000h,003h,005h,00bh,00fh,009h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,090h,0f0h,0d0h,0a0h,0c0h,000h,000h,000h,000h	; 8fe5  ................................
	defb 000h,000h,000h,000h,000h,001h,003h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,0a0h,060h,0c0h,000h,000h,000h,000h,000h,000h	; 9005  ........................`.......
	defb 00fh,01fh,038h,024h,023h,003h,007h,006h,006h,007h,003h,023h,024h,038h,01fh,00fh,0fch,0feh,007h,009h,0f1h,0f0h,038h,018h,018h,038h,0f0h,0f1h,009h,007h,0feh,0fch	; 9025  ..8$#......#$8........8..8......
	defb 000h,000h,007h,00ch,012h,011h,003h,003h,003h,003h,011h,012h,00ch,007h,000h,000h,000h,000h,0f0h,018h,024h,0c4h,0e0h,060h,060h,0e0h,0c4h,024h,018h,0f0h,000h,000h	; 9045  ....................$..``..$....
	defb 000h,000h,000h,001h,002h,005h,000h,001h,001h,000h,005h,002h,001h,000h,000h,000h,000h,000h,000h,0c0h,020h,050h,080h,0c0h,0c0h,080h,050h,020h,0c0h,000h,000h,000h	; 9065  .................... P....P ....
	defb 000h,000h,000h,000h,000h,001h,002h,001h,001h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,080h,080h,040h,080h,000h,000h,000h,000h,000h	; 9085  ......................@..@......
	defb 000h,03ch,07eh,066h,066h,07eh,03dh,003h,003h,03dh,07eh,066h,066h,07eh,03ch,000h,000h,03ch,07eh,066h,066h,07eh,0bch,0c0h,0c0h,0bch,07eh,066h,066h,07eh,03ch,000h	; 90a5  .<~ff~=..=~ff~<..<~ff~....~ff~<.
	defb 000h,000h,003h,00dh,01dh,01dh,022h,03ch,03ch,022h,01dh,01dh,00dh,003h,000h,000h,000h,000h,0c0h,0b0h,0b8h,0b8h,044h,03ch,03ch,044h,0b8h,0b8h,0b0h,0c0h,000h,000h	; 90c5  ......"<<"............D<<D......
	defb 000h,000h,000h,000h,003h,005h,00bh,00eh,00eh,00bh,005h,003h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0d0h,070h,070h,0d0h,0a0h,0c0h,000h,000h,000h,000h	; 90e5  .......................pp.......
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 9105  ................................
	defb 001h,002h,007h,006h,007h,03bh,07dh,0aeh,0aeh,07dh,03bh,007h,006h,007h,002h,001h,080h,040h,0e0h,060h,0e0h,0dch,0beh,075h,075h,0beh,0dch,0e0h,060h,0e0h,040h,080h	; 9125  .....;}..};......@.`...uu...`.@.
	defb 000h,000h,001h,002h,003h,003h,01dh,02eh,02eh,01dh,003h,003h,002h,001h,000h,000h,000h,000h,080h,040h,0c0h,0c0h,0b8h,074h,074h,0b8h,0c0h,0c0h,040h,080h,000h,000h	; 9145  ...................@...tt...@...
	defb 000h,000h,000h,000h,001h,003h,005h,00eh,00eh,005h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0a0h,070h,070h,0a0h,0c0h,080h,000h,000h,000h,000h	; 9165  .......................pp.......
	defb 000h,000h,000h,000h,000h,000h,001h,002h,002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,040h,080h,000h,000h,000h,000h,000h,000h	; 9185  .......................@@.......
	defb 0ffh,080h,0bfh,0afh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0afh,0bfh,080h,0ffh,0ffh,001h,0fdh,0f5h,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0f5h,0fdh,001h,0ffh	; 91a5  ................................
	defb 000h,000h,03fh,020h,02fh,02bh,02fh,02fh,02fh,02fh,02bh,02fh,020h,03fh,000h,000h,000h,000h,0fch,004h,0f4h,0d4h,0f4h,0f4h,0f4h,0f4h,0d4h,0f4h,004h,0fch,000h,000h	; 91c5  ..? /+////+/ ?..................
	defb 000h,000h,000h,000h,00fh,008h,00bh,00bh,00bh,00bh,008h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,010h,0d0h,0d0h,0d0h,0d0h,010h,0f0h,000h,000h,000h,000h	; 91e5  ................................
	defb 000h,000h,000h,000h,000h,000h,003h,002h,002h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,040h,040h,0c0h,000h,000h,000h,000h,000h,000h	; 9205  .......................@@.......
	defb 000h,000h,000h,000h,001h,045h,03ah,09dh,07eh,07fh,067h,033h,01dh,007h,000h,000h,000h,000h,000h,000h,080h,0a2h,05ch,0b9h,07eh,0feh,0e6h,0cch,0b8h,0e0h,000h,000h	; 9225  .....E:.~.g3..........\.~.......
	defb 000h,000h,000h,000h,000h,001h,022h,01bh,05eh,03fh,037h,01bh,005h,000h,000h,000h,000h,000h,000h,000h,000h,080h,044h,0d8h,07ah,0fch,0ech,0d8h,0a0h,000h,000h,000h	; 9245  ......".^?7...........D.z.......
	defb 000h,000h,000h,000h,000h,000h,000h,008h,01dh,00eh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,0b8h,070h,0e0h,080h,000h,000h,000h,000h	; 9265  .........................p......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,005h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h,0c0h,080h,000h,000h,000h,000h,000h	; 9285  ................................
	defb 000h,000h,000h,000h,000h,000h,001h,007h,09fh,0e7h,073h,01dh,007h,00ch,018h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f9h,0e7h,0ceh,0b8h,0e0h,030h,018h,000h	; 92a5  ..........s..................0..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,023h,037h,01bh,00dh,007h,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c4h,0ech,0d8h,0b0h,0e0h,030h,000h,000h	; 92c5  ........#7...................0..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,00bh,00dh,007h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0d0h,0b0h,0e0h,040h,000h,000h,000h	; 92e5  ............................@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,040h,000h,000h,000h,000h	; 9305  ...........................@....
	defb 000h,000h,000h,000h,001h,021h,072h,0feh,097h,062h,007h,00eh,01fh,01eh,00fh,003h,000h,000h,000h,000h,080h,084h,04eh,07fh,0e9h,046h,0e0h,070h,0f8h,078h,0f0h,0c0h	; 9325  .....!r..b............N..F.p.x..
	defb 000h,000h,000h,000h,000h,000h,011h,03ah,077h,072h,027h,00fh,00fh,006h,003h,000h,000h,000h,000h,000h,000h,000h,088h,05ch,0eeh,04eh,0e4h,0f0h,0f0h,060h,0c0h,000h	; 9345  .......:wr'............\.N...`..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,006h,00dh,00bh,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,060h,0b0h,0d0h,0c0h,080h,000h,000h,000h	; 9365  ........................`.......
	defb 000h,000h,000h,000h,000h,000h,000h,001h,002h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,080h,080h,000h,000h,000h,000h,000h	; 9385  ........................@.......
	defb 000h,001h,002h,007h,003h,01fh,03eh,07dh,0feh,0f9h,098h,0f0h,090h,060h,000h,000h,000h,080h,040h,0e0h,0c0h,0f8h,07ch,0beh,07fh,09fh,019h,00fh,009h,006h,000h,000h	; 93a5  ......>}.....`....@...|.........
	defb 000h,000h,001h,002h,001h,00fh,01eh,03dh,078h,048h,078h,030h,000h,000h,000h,000h,000h,000h,080h,040h,080h,0f0h,078h,0bch,01eh,012h,01eh,00ch,000h,000h,000h,000h	; 93c5  .......=xHx0.......@..x.........
	defb 000h,000h,000h,000h,001h,002h,00fh,01dh,038h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,0f0h,0b8h,01ch,018h,000h,000h,000h,000h,000h,000h	; 93e5  ........8............@..........
	defb 000h,000h,000h,000h,000h,001h,007h,00dh,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0b0h,010h,000h,000h,000h,000h,000h,000h,000h	; 9405  ................................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,00bh,005h,0eah,079h,01dh,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h,080h,0d0h,0a0h,057h,09eh,0b8h,0e0h,0c0h,080h	; 9425  ...........y..............W.....
	defb 000h,000h,000h,000h,000h,000h,000h,001h,001h,003h,06eh,039h,00dh,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,076h,09ch,0b0h,0c0h,080h,000h	; 9445  ..........n9..............v.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,03ah,01dh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,05ch,0b8h,0e0h,080h,000h,000h	; 9465  ..........:...............\.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,005h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h,0c0h,080h,000h,000h,000h	; 9485  ................................
	defb 000h,000h,000h,006h,003h,001h,03bh,0ffh,0ffh,039h,001h,001h,001h,000h,000h,000h,000h,000h,000h,060h,0c0h,080h,0dch,0ffh,0ffh,09ch,080h,080h,080h,000h,000h,000h	; 94a5  ......;..9.........`............
	defb 000h,000h,000h,004h,002h,001h,01bh,07fh,07fh,019h,001h,000h,000h,000h,000h,000h,000h,000h,000h,020h,040h,080h,0d8h,0feh,0feh,098h,080h,000h,000h,000h,000h,000h	; 94c5  ................... @...........
	defb 000h,000h,000h,000h,000h,002h,005h,01fh,01fh,005h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0a0h,0f8h,0f8h,0a0h,080h,000h,000h,000h,000h,000h	; 94e5  .....................@..........
	defb 000h,000h,000h,000h,000h,002h,001h,007h,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,0e0h,0e0h,080h,000h,000h,000h,000h,000h,000h	; 9505  .....................@..........
	defb 000h,000h,000h,006h,083h,0e1h,03bh,00fh,00fh,019h,031h,0c1h,081h,000h,000h,000h,000h,000h,000h,060h,0c1h,087h,0dch,0f0h,0f0h,098h,08ch,083h,081h,000h,000h,000h	; 9525  ......;...1........`............
	defb 000h,000h,000h,004h,002h,061h,03bh,00fh,00fh,019h,031h,040h,000h,000h,000h,000h,000h,000h,000h,020h,040h,086h,0dch,0f0h,0f0h,098h,08ch,002h,000h,000h,000h,000h	; 9545  .....a;...1@....... @...........
	defb 000h,000h,000h,000h,000h,012h,009h,007h,007h,009h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,048h,090h,0e0h,0e0h,090h,088h,000h,000h,000h,000h,000h	; 9565  .....................H..........
	defb 000h,000h,000h,000h,000h,002h,005h,003h,003h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,0a0h,0c0h,0c0h,0a0h,000h,000h,000h,000h,000h,000h	; 9585  .....................@..........
	defb 000h,000h,000h,007h,01fh,078h,0e0h,0c3h,0c3h,0e0h,078h,01fh,007h,000h,000h,000h,000h,000h,000h,0e0h,0f8h,01eh,007h,0c3h,0c3h,007h,01eh,0f8h,0e0h,000h,000h,000h	; 95a5  .....x....x.....................
	defb 000h,000h,000h,000h,007h,01fh,07fh,0f8h,0f8h,07fh,01fh,007h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0f8h,0feh,01fh,01fh,0feh,0f8h,0e0h,000h,000h,000h,000h	; 95c5  ................................
	defb 000h,000h,000h,000h,001h,007h,01fh,03eh,03eh,01fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f8h,07ch,07ch,0f8h,0e0h,080h,000h,000h,000h,000h	; 95e5  .......>>..............||.......
	defb 000h,000h,000h,000h,000h,001h,007h,00fh,00fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f0h,0e0h,080h,000h,000h,000h,000h,000h	; 9605  ................................
	defb 000h,01fh,01fh,070h,06fh,06fh,06fh,06fh,06fh,06fh,06fh,06fh,070h,01fh,01fh,000h,000h,0f8h,0f8h,00eh,0f6h,0f6h,0f6h,0f6h,0d6h,0d6h,016h,0f6h,00eh,0f8h,0f8h,000h	; 9625  ...poooooooop...................
	defb 000h,000h,01fh,030h,02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh,030h,01fh,000h,000h,000h,000h,0f8h,00ch,0f4h,0f4h,0f4h,0f4h,0d4h,0d4h,014h,0f4h,00ch,0f8h,000h,000h	; 9645  ...0////////0...................
	defb 000h,000h,000h,00fh,018h,017h,017h,017h,017h,017h,017h,018h,00fh,000h,000h,000h,000h,000h,000h,0f0h,018h,0e8h,0e8h,0e8h,0a8h,028h,0e8h,018h,0f0h,000h,000h,000h	; 9665  .........................(......
	defb 000h,000h,000h,000h,007h,00ch,00bh,00bh,00bh,00bh,00ch,007h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,030h,0d0h,0d0h,050h,0d0h,030h,0e0h,000h,000h,000h,000h	; 9685  .....................0..P.0.....
	defb 000h,000h,000h,000h,000h,000h,000h,005h,007h,00eh,07fh,013h,073h,0f0h,0feh,0feh,000h,000h,000h,000h,000h,000h,000h,0a0h,0e0h,070h,0feh,0c8h,0ceh,00fh,07fh,07fh	; 96a5  ............s............p......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,00fh,03eh,01dh,03dh,07ch,07eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,0a0h,0f0h,07ch,0b8h,0bch,03eh,07eh	; 96c5  ...........>.=|~...........|..>~
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,03dh,01ch,03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0bch,038h,0fch	; 96e5  .............=.?............`.8.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0fch	; 9705  ...............?..............`.
	defb 000h,000h,003h,007h,002h,01eh,03fh,07ch,08fh,0f8h,09fh,0f7h,090h,060h,000h,000h,000h,000h,0c0h,0e0h,040h,078h,0fch,03eh,0f1h,01fh,0f9h,0efh,009h,006h,000h,000h	; 9725  ......?|.....`......@x.>........
	defb 000h,000h,000h,001h,003h,001h,007h,01eh,03fh,02ch,03fh,029h,010h,000h,000h,000h,000h,000h,000h,080h,0c0h,080h,0e0h,078h,0fch,034h,0fch,094h,008h,000h,000h,000h	; 9745  ........?,?)...........x.4......
	defb 000h,000h,000h,000h,001h,002h,003h,00eh,017h,01dh,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,0c0h,070h,0e8h,0b8h,010h,000h,000h,000h,000h,000h	; 9765  .....................@.p........
	defb 000h,000h,000h,000h,000h,000h,001h,002h,007h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,0e0h,060h,000h,000h,000h,000h,000h,000h	; 9785  .......................@.`......
	defb 003h,00fh,01fh,01fh,03fh,03fh,01fh,01fh,00fh,00fh,003h,003h,001h,001h,000h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0c0h,0c0h,080h,080h,000h,000h	; 97a5  ....??..........................
	defb 003h,00fh,01fh,03fh,03fh,01fh,01fh,00fh,007h,007h,003h,001h,001h,001h,000h,000h,0c0h,0f0h,0f8h,0fch,0fch,0fch,0f8h,0f0h,0e0h,0e0h,0c0h,080h,080h,080h,000h,000h	; 97c5  ...??...........................
	defb 003h,00fh,01fh,01fh,01fh,00fh,00fh,007h,003h,001h,001h,001h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,0c0h,080h,080h,080h,000h,000h,000h,000h	; 97e5  ................................
	defb 003h,00fh,01fh,01fh,01fh,00fh,003h,001h,001h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f0h,0c0h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 9805  ................................
	defb 000h,000h,000h,000h,000h,038h,07ch,0feh,0feh,07ch,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch,03eh,07fh,07fh,03eh,01ch,000h,000h,000h,000h,000h	; 9825  .....8|..|8...........>..>......
	defb 000h,000h,000h,000h,000h,000h,03ch,07eh,07eh,03ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03ch,07eh,07eh,03ch,000h,000h,000h,000h,000h,000h	; 9845  ......<~~<............<~~<......
	defb 000h,000h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h,000h,000h,000h,000h	; 9865  .......<<..............<<.......
	defb 000h,000h,000h,000h,000h,000h,000h,01ch,01ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,038h,038h,000h,000h,000h,000h,000h,000h,000h	; 9885  .......................88.......

; ----------------------------------------------------------------------
; DATOS explosion_rle: La explosion de los enemigos, en sus cuatro tamanos y
;   cuatro pasos, comprimida
;   0x98a5..0x9a59  (436 bytes)
DATA_explosion_rle:
	defb 000h,000h,002h,010h,003h,004h,028h,008h,008h,028h,004h,003h,010h,002h,001h,000h	; 98a5  ......(..(......
	defb 004h,040h,008h,0c0h,020h,014h,010h,010h,014h,020h,0c0h,008h,040h,000h,000h,000h	; 98b5  .@.. .... ..@...
	defb 002h,020h,002h,008h,003h,056h,004h,004h,056h,003h,008h,002h,020h,002h,000h,000h	; 98c5  . ...V..V... ...
	defb 040h,004h,040h,010h,0c0h,06ah,020h,020h,06ah,0c0h,010h,040h,004h,040h,000h,004h	; 98d5  @.@..j  j..@.@..
	defb 040h,002h,010h,000h,080h,021h,003h,003h,021h,080h,000h,010h,002h,040h,004h,020h	; 98e5  @....!..!....@. 
	defb 002h,040h,008h,000h,001h,001h,001h,084h,0c0h,0c0h,084h,001h,001h,001h,000h,008h	; 98f5  .@..............
	defb 040h,002h,020h,000h,004h,020h,000h,000h,040h,001h,000h,004h,040h,000h,000h,020h	; 9905  @. .. ..@...@.. 
	defb 004h,000h,000h,020h,004h,000h,000h,002h,001h,000h,004h,002h,000h,000h,004h,020h	; 9915  ... ........... 
	defb 001h,000h,004h,002h,008h,003h,014h,004h,004h,014h,003h,008h,002h,001h,000h,006h	; 9925  ................
	defb 040h,010h,0c0h,028h,020h,020h,028h,0c0h,010h,040h,001h,000h,005h,002h,010h,002h	; 9935  @..(  (..@......
	defb 005h,02ah,004h,004h,02ah,005h,002h,010h,002h,001h,000h,004h,040h,008h,040h,0a0h	; 9945  .*..*.......@.@.
	defb 054h,020h,020h,054h,0a0h,040h,008h,040h,000h,000h,000h,002h,020h,000h,002h,000h	; 9955  T  T.@.@.... ...
	defb 048h,001h,001h,002h,048h,000h,002h,000h,020h,002h,000h,000h,040h,004h,000h,040h	; 9965  H...H... ...@..@
	defb 000h,012h,080h,080h,012h,000h,040h,000h,004h,040h,000h,000h,000h,004h,010h,000h	; 9975  ......@..@......
	defb 020h,001h,000h,004h,020h,000h,010h,004h,001h,000h,004h,020h,008h,000h,004h,001h	; 9985   ... ...... ....
	defb 000h,004h,004h,000h,008h,020h,001h,000h,006h,001h,001h,001h,004h,001h,001h,001h	; 9995  ..... ..........
	defb 00ah,00ah,001h,001h,001h,004h,001h,001h,001h,001h,000h,008h,080h,020h,080h,050h	; 99a5  ............. .P
	defb 050h,080h,020h,080h,001h,000h,008h,002h,000h,009h,002h,002h,009h,000h,002h,001h	; 99b5  P. .............
	defb 000h,008h,040h,000h,090h,040h,040h,090h,000h,040h,001h,000h,008h,002h,000h,008h	; 99c5  ..@..@@..@......
	defb 001h,001h,002h,008h,000h,002h,001h,000h,008h,040h,000h,010h,080h,080h,010h,000h	; 99d5  .........@......
	defb 040h,001h,000h,007h,002h,008h,000h,010h,000h,000h,010h,000h,008h,002h,001h,000h	; 99e5  @...............
	defb 006h,040h,010h,000h,008h,000h,000h,008h,000h,010h,040h,001h,000h,009h,002h,001h	; 99f5  .@........@.....
	defb 001h,002h,002h,001h,000h,00ch,040h,080h,080h,040h,001h,000h,00bh,001h,001h,001h	; 9a05  ......@..@......
	defb 004h,001h,001h,002h,004h,001h,001h,001h,001h,000h,00ah,080h,020h,080h,080h,020h	; 9a15  ............ .. 
	defb 080h,001h,000h,009h,002h,000h,008h,001h,001h,002h,008h,000h,002h,001h,000h,008h	; 9a25  ................
	defb 040h,000h,010h,080h,080h,010h,000h,040h,001h,000h,008h,002h,000h,008h,000h,000h	; 9a35  @......@........
	defb 008h,000h,002h,001h,000h,008h,040h,000h,010h,000h,000h,010h,000h,040h,001h,000h	; 9a45  ......@......@..
	defb 004h,001h,000h,000h	; 9a55

; ----------------------------------------------------------------------
; DATOS nave_explosion_rle: El primer dibujo de la explosion de la nave,
;   comprimido
;   0x9a59..0x9ab2  (89 bytes)
DATA_nave_explosion_rle:
	defb 001h,000h,018h,00ah,014h,040h,015h,080h,013h,027h,097h,001h,000h,010h,097h,027h	; 9a59  .....@...'.....'
	defb 013h,080h,015h,040h,014h,00ah,001h,000h,010h,050h,028h,002h,0a8h,001h,001h,001h	; 9a69  ...@.....P(.....
	defb 0c8h,0e4h,0e9h,001h,000h,010h,0e9h,0e4h,0c8h,001h,001h,001h,0a8h,002h,028h,050h	; 9a79  ..............(P
	defb 001h,000h,018h,001h,000h,01ch,001h,001h,001h,007h,007h,00fh,001h,000h,010h,00fh	; 9a89  ................
	defb 007h,007h,001h,001h,001h,001h,000h,018h,080h,0e0h,0e0h,0f0h,001h,000h,010h,0f0h	; 9a99  ................
	defb 0e0h,0e0h,080h,001h,000h,01ch,001h,000h,000h	; 9aa9  .........

; ----------------------------------------------------------------------
; DATOS nave_explosion: Los otros dos de la explosion de la nave
;   0x9ab2..0x9cb2  (512 bytes)
DATA_nave_explosion:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,002h,000h,004h,000h,004h,004h,000h,000h,000h,000h,000h,005h,028h,042h,009h,014h,043h,00fh,09fh,015h,03bh,0bfh	; 9ab2  ......................(B..C...;.
	defb 004h,004h,000h,004h,000h,002h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,0b7h,03fh,01bh,09eh,00fh,043h,014h,009h,042h,028h,005h,000h,000h,000h,000h,000h	; 9ad2  .................?...C..B(......
	defb 000h,000h,000h,000h,000h,0a0h,014h,042h,090h,028h,0c2h,0f0h,0f9h,0d8h,0bch,0edh,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,040h,000h,020h,000h,020h,020h	; 9af2  .......B.(................@. .  
	defb 0fdh,0dch,0b8h,0e9h,0f0h,0c2h,028h,090h,042h,014h,0a0h,000h,000h,000h,000h,000h,020h,020h,000h,020h,000h,040h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b12  ......(.B.......  . .@..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,007h,01fh,01fh,03fh,03fh,07fh	; 9b32  .............................??.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,07fh,03fh,03fh,01fh,01fh,007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b52  .................??.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f8h,0f8h,0fch,0fch,0feh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b72  ................................
	defb 0feh,0fch,0fch,0f8h,0f8h,0e0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9b92  ................................
	defb 000h,000h,000h,002h,000h,002h,009h,014h,001h,028h,002h,050h,014h,040h,025h,045h,000h,005h,050h,009h,0a0h,005h,028h,043h,00fh,036h,07fh,06bh,0ffh,0aah,0ffh,0edh	; 9bb2  .........(.P.@%E..P...(C.6.k....
	defb 045h,025h,040h,014h,050h,002h,028h,001h,014h,009h,002h,000h,002h,000h,000h,000h,0ddh,07eh,0d7h,0fbh,05eh,07dh,03ah,00fh,043h,028h,005h,0a0h,009h,050h,005h,000h	; 9bd2  E%@.P.(..........~..^}:.C(...P..
	defb 000h,0a0h,00ah,090h,005h,0a0h,014h,0c2h,0f0h,0ach,0fah,06eh,0ffh,0abh,0fdh,0b7h,000h,000h,000h,040h,000h,040h,090h,028h,080h,014h,040h,00ah,028h,002h,0a4h,0a2h	; 9bf2  ...........n.......@.@.(..@.(...
	defb 06dh,0dfh,0abh,0ffh,0d6h,07eh,0bch,0f0h,0c2h,014h,0a0h,005h,090h,00ah,0a0h,000h,0a2h,0a4h,002h,028h,00ah,040h,014h,080h,028h,090h,040h,000h,040h,000h,000h,000h	; 9c12  m....~.............(.@..(.@.@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,007h,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9c32  .........................?......
	defb 001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,03fh,01fh,007h,000h,000h,000h,000h,000h,000h,000h	; 9c52  ......................?.........
	defb 000h,000h,000h,000h,000h,000h,000h,0e0h,0f8h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h	; 9c72  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fch,0f8h,0e0h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9c92  ................................

; ----------------------------------------------------------------------
; DATOS objetos_rle: El objeto que cae, en cuatro tamanos, comprimido
;   0x9cb2..0x9d0b  (89 bytes)
DATA_objetos_rle:
	defb 001h,000h,004h,03fh,07fh,001h,0ffh,004h,07fh,03fh,001h,000h,008h,0fch,0feh,0ffh	; 9cb2  ...?.....?......
	defb 0ffh,0e3h,0c7h,08eh,0fch,001h,000h,004h,001h,000h,004h,01fh,03fh,001h,07fh,004h	; 9cc2  ............?...
	defb 03fh,01fh,001h,000h,008h,0f8h,0fch,0feh,0feh,0e2h,0c6h,08ch,0f8h,001h,000h,004h	; 9cd2  ?...............
	defb 001h,000h,005h,007h,00fh,01fh,01fh,00fh,007h,001h,000h,00ah,0e0h,0f0h,0f8h,098h	; 9ce2  ................
	defb 030h,0e0h,001h,000h,005h,001h,000h,006h,007h,00fh,00fh,007h,001h,000h,00ch,0e0h	; 9cf2  0...............
	defb 0f0h,030h,0e0h,001h,000h,006h,001h,000h,000h	; 9d02  .0.......

; ----------------------------------------------------------------------
; DATOS cielo_rle: El mapa del cielo, comprimido
;   0x9d0b..0x9d11  (6 bytes)
DATA_cielo_rle:
	defb 001h,080h,02ch,001h,000h,000h	; 9d0b

; ----------------------------------------------------------------------
; DATOS panel_rle: El panel de la derecha, 24 filas de 10, comprimido
;   0x9d11..0x9dba  (169 bytes)
DATA_panel_rle:
	defb 030h,001h,037h,008h,036h,031h,001h,038h,008h,035h,031h,001h,038h,008h,035h,031h	; 9d11  0.7.61.8.51.8.51
	defb 001h,038h,008h,035h,031h,001h,038h,008h,035h,031h,001h,038h,008h,035h,031h,001h	; 9d21  .8.51.8.51.8.51.
	defb 038h,008h,035h,031h,043h,044h,03ah,03ah,039h,039h,039h,039h,035h,031h,045h,046h	; 9d31  8.51CD::999951EF
	defb 039h,039h,039h,039h,039h,039h,035h,031h,03bh,03ch,03fh,040h,04fh,050h,051h,052h	; 9d41  99999951;<?@OPQR
	defb 035h,031h,03dh,03eh,041h,042h,057h,058h,059h,05ah,035h,031h,047h,048h,04bh,04ch	; 9d51  51=>ABWXYZ51GHKL
	defb 053h,054h,055h,056h,035h,031h,049h,04ah,04dh,04eh,057h,058h,059h,05ah,035h,032h	; 9d61  STUV51IJMNWXYZ52
	defb 001h,033h,008h,034h,01dh,015h,023h,023h,011h,017h,015h,039h,039h,039h,001h,039h	; 9d71  .3.4..##...999.9
	defb 00ah,001h,039h,00ah,030h,001h,037h,008h,036h,031h,03dh,03ah,03bh,03bh,03bh,03bh	; 9d81  ..9.0.7.61=:;;;;
	defb 03ch,03dh,035h,031h,001h,038h,008h,035h,031h,03dh,03ah,03bh,03bh,03bh,03bh,03ch	; 9d91  <=51.8.51=:;;;;<
	defb 03dh,035h,031h,001h,038h,008h,035h,031h,03dh,03ah,03bh,03bh,03bh,03bh,03ch,03dh	; 9da1  =51.8.51=:;;;;<=
	defb 035h,032h,001h,033h,008h,034h,001h,000h,000h	; 9db1  52.3.4...

; ----------------------------------------------------------------------
; DATOS jefe_mapa: El jefe: seis filas de 22 casillas
;   0x9dba..0x9e3e  (132 bytes)
DATA_jefe_mapa:
	defb 080h,080h,080h,080h,080h,080h,080h,0c2h,0c3h,0c6h,0c7h,0cah,0cbh,0ceh,0cfh,080h,080h,080h,080h,080h,080h,080h	; 9dba  ......................
	defb 080h,080h,080h,080h,080h,080h,080h,0c4h,0c5h,0c8h,0c9h,0cch,0cdh,0d0h,0d1h,080h,080h,080h,080h,080h,080h,080h	; 9dd0  ......................
	defb 080h,080h,080h,080h,080h,080h,080h,0d2h,0d3h,0d6h,0d7h,0dah,0dbh,0deh,0dfh,080h,080h,080h,080h,080h,080h,080h	; 9de6  ......................
	defb 080h,080h,080h,080h,080h,080h,080h,0d4h,0d5h,0d8h,0d9h,0dch,0ddh,0e0h,0e1h,080h,080h,080h,080h,080h,080h,080h	; 9dfc  ......................
	defb 080h,080h,080h,080h,080h,080h,080h,0e2h,0e3h,0e6h,0e7h,0eah,0ebh,0eeh,0efh,080h,080h,080h,080h,080h,080h,080h	; 9e12  ......................
	defb 080h,080h,080h,080h,080h,080h,080h,0e4h,0e5h,0e8h,0e9h,0ech,0edh,0f0h,0f1h,080h,080h,080h,080h,080h,080h,080h	; 9e28  ......................

; ----------------------------------------------------------------------
; DATOS horizonte: Los cuatro juegos de figuras del horizonte: pasos y las dos
;   casillas
;   0x9e3e..0x9e4e  (16 bytes)
DATA_horizonte:
	defb 002h,082h,084h,000h	; 9e3e
	defb 002h,092h,094h,000h	; 9e42
	defb 002h,0a2h,0a4h,000h	; 9e46
	defb 002h,0b2h,0b4h,000h	; 9e4a

; ----------------------------------------------------------------------
; DATOS letras: Las 48 letras
;   0x9e4e..0x9fce  (384 bytes)
DATA_letras:
	defb 038h,04ch,0c6h,0c6h,0c6h,064h,038h,000h	; 9e4e  8L...d8.
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; 9e56  .8....~.
	defb 07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h	; 9e5e  |..<x...
	defb 07eh,00ch,018h,03ch,006h,0c6h,07ch,000h	; 9e66  ~..<..|.
	defb 01ch,03ch,06ch,0cch,0feh,00ch,00ch,000h	; 9e6e  .<l.....
	defb 0fch,0c0h,0fch,006h,006h,0c6h,07ch,000h	; 9e76  ......|.
	defb 03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h	; 9e7e  <`....|.
	defb 0feh,0c6h,00ch,018h,030h,030h,030h,000h	; 9e86  ....000.
	defb 078h,0c4h,0e4h,078h,09eh,086h,07ch,000h	; 9e8e  x..x..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; 9e96  |..~..x.
	defb 018h,018h,018h,0f8h,0f8h,000h,000h,000h	; 9e9e  ........
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h	; 9ea6  ........
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; 9eae  ........
	defb 092h,044h,028h,092h,028h,044h,092h,000h	; 9eb6  .D(.(D..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9ebe  ........
	defb 038h,038h,038h,030h,030h,000h,030h,000h	; 9ec6  88800.0.
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; 9ece  <B....B<
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 9ed6  8l......
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; 9ede  ........
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; 9ee6  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; 9eee  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 9ef6  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; 9efe  ........
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; 9f06  >`...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 9f0e  ........
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; 9f16  ~.....~.
	defb 006h,006h,006h,006h,006h,0c6h,07ch,000h	; 9f1e  ......|.
	defb 0c6h,0cch,0d8h,0f0h,0f8h,0dch,0ceh,000h	; 9f26  ........
	defb 060h,060h,060h,060h,060h,060h,07eh,000h	; 9f2e  ``````~.
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 9f36  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 9f3e  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 9f46  |.....|.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 9f4e  ........
	defb 07ch,0c6h,0c6h,0c6h,0deh,0cch,07ah,000h	; 9f56  |.....z.
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; 9f5e  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; 9f66  x..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 9f6e  ~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 9f76  ......|.
	defb 0c6h,0c6h,0c6h,0eeh,07ch,038h,010h,000h	; 9f7e  ....|8..
	defb 0c6h,0c6h,0d6h,0feh,0feh,0eeh,0c6h,000h	; 9f86  ........
	defb 0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h	; 9f8e  ..|8|...
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; 9f96  fff<....
	defb 0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; 9f9e  ...8p...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9fa6  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,000h	; 9fae  ........
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; 9fb6  .....00.
	defb 038h,07ch,0feh,0feh,0feh,07ch,038h,000h	; 9fbe  8|...|8.
	defb 010h,010h,0feh,07ch,038h,07ch,0c6h,000h	; 9fc6  ...|8|..

; ----------------------------------------------------------------------
; DATOS logo_namcot: El logotipo de namcot, nueve casillas
;   0x9fce..0xa016  (72 bytes)
DATA_logo_namcot:
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; 9fce  ........
	defb 0f8h,0fch,00ch,00ch,00ch,00ch,00ch,00ch	; 9fd6  ........
	defb 07fh,07fh,003h,07fh,0ffh,0c3h,0ffh,07fh	; 9fde  ........
	defb 01fh,09fh,099h,099h,099h,099h,099h,099h	; 9fe6  ........
	defb 0f0h,0f9h,099h,099h,099h,099h,099h,098h	; 9fee  ........
	defb 0feh,0feh,080h,080h,080h,080h,0feh,0feh	; 9ff6  ........
	defb 03fh,07fh,060h,060h,060h,060h,07fh,03fh	; 9ffe  ?.````.?
	defb 08fh,0cfh,0c1h,0c1h,0c1h,0c1h,0c1h,081h	; a006  ........
	defb 0f0h,0f0h,080h,080h,080h,080h,080h,080h	; a00e  ........

; ----------------------------------------------------------------------
; DATOS suelo_rle: El suelo, 176 casillas, comprimido
;   0xa016..0xa282  (620 bytes)
DATA_suelo_rle:
	defb 01fh,001h,0ffh,006h,0f8h,0c0h,001h,000h,008h,001h,001h,001h,007h,01fh,07fh,001h	; a016  ................
	defb 0ffh,00bh,0ffh,0ffh,0ffh,0feh,0fch,0f0h,0e0h,080h,001h,000h,018h,001h,0ffh,004h	; a026  ................
	defb 0fch,0e0h,001h,000h,008h,007h,01fh,07fh,001h,0ffh,00dh,0fch,0f8h,0f0h,0c0h,080h	; a036  ................
	defb 001h,000h,01ch,001h,001h,001h,0ffh,0feh,0f0h,080h,001h,000h,006h,003h,00fh,03fh	; a046  ...............?
	defb 001h,0ffh,00bh,0feh,0fch,0f0h,0e0h,080h,000h,000h,000h,001h,000h,016h,001h,001h	; a056  ................
	defb 001h,003h,007h,00fh,01fh,03fh,03fh,07fh,0ffh,0ffh,080h,001h,000h,005h,001h,001h	; a066  .....??.........
	defb 001h,00fh,03fh,001h,0ffh,00ah,0fch,0f8h,0f0h,0c0h,080h,001h,000h,008h,001h,000h	; a076  ..?.............
	defb 00dh,001h,001h,001h,003h,007h,00fh,01fh,03fh,07fh,07fh,001h,0ffh,00bh,000h,000h	; a086  ........?.......
	defb 001h,001h,001h,007h,01fh,07fh,001h,0ffh,007h,0feh,0fch,0f0h,0e0h,080h,001h,000h	; a096  ................
	defb 00eh,000h,000h,000h,001h,001h,002h,003h,007h,00fh,01fh,03fh,07fh,001h,0ffh,015h	; a0a6  ...........?....
	defb 01fh,07fh,001h,0ffh,006h,0feh,0f8h,0f0h,0c0h,080h,001h,000h,00dh,001h,001h,001h	; a0b6  ................
	defb 003h,003h,007h,00fh,01fh,03fh,07fh,001h,0ffh,01eh,0ffh,0ffh,0feh,0fch,0f0h,0e0h	; a0c6  .....?..........
	defb 080h,001h,000h,00ah,001h,001h,001h,003h,007h,007h,00fh,01fh,03fh,07fh,001h,0ffh	; a0d6  ............?...
	defb 007h,001h,0ffh,01eh,0feh,0feh,0c0h,080h,001h,000h,006h,001h,001h,001h,003h,007h	; a0e6  ................
	defb 00fh,00fh,01fh,03fh,07fh,001h,0ffh,010h,001h,0ffh,00bh,0feh,0feh,0fch,0fch,0fch	; a0f6  ...?............
	defb 0f8h,0f8h,0f0h,0f0h,0f0h,0e0h,0e0h,0c0h,0c0h,080h,080h,080h,001h,000h,004h,003h	; a106  ................
	defb 007h,00fh,01fh,01fh,03fh,07fh,001h,0ffh,011h,0feh,0feh,0fch,0fch,0f8h,0f8h,0f8h	; a116  ....?...........
	defb 0f0h,0f0h,0e0h,0e0h,0e0h,0c0h,0c0h,080h,080h,001h,000h,018h,001h,0ffh,004h,0feh	; a126  ................
	defb 0feh,0feh,0fch,0fch,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h,0e0h,0c0h,0c0h,0c0h,080h,080h	; a136  ................
	defb 001h,000h,00bh,001h,000h,020h,080h,080h,001h,000h,01eh,001h,000h,020h,001h,07fh	; a146  ..... ....... ..
	defb 020h,001h,07fh,020h,080h,080h,0c0h,0c0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch	; a156   .. ............
	defb 0fch,0fch,0feh,0feh,001h,0ffh,010h,001h,0ffh,020h,00fh,007h,003h,001h,001h,002h	; a166  ......... ......
	defb 001h,000h,00eh,080h,080h,0c0h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0f8h,0fch	; a176  ................
	defb 0fch,0feh,0feh,0feh,001h,0ffh,01ch,001h,0ffh,006h,07fh,03fh,01fh,00fh,007h,003h	; a186  ...........?....
	defb 003h,001h,001h,001h,001h,000h,012h,001h,000h,006h,080h,080h,0c0h,0c0h,0c0h,0e0h	; a196  ................
	defb 0e0h,0f0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0fch,0feh,0feh,001h,0ffh,009h,000h,0c0h	; a1a6  ................
	defb 0e0h,0f8h,0fch,001h,0ffh,00ah,07fh,03fh,01fh,00fh,007h,007h,003h,001h,001h,001h	; a1b6  .......?........
	defb 001h,000h,009h,001h,000h,019h,080h,080h,080h,0c0h,0c0h,0e0h,0e0h,001h,000h,006h	; a1c6  ................
	defb 080h,0c0h,0f0h,0f8h,0feh,001h,0ffh,00dh,07fh,03fh,01fh,00fh,00fh,007h,003h,001h	; a1d6  .........?......
	defb 001h,001h,001h,000h,020h,0ffh,03fh,00fh,003h,001h,000h,008h,0c0h,0e0h,0f8h,0fch	; a1e6  .... .?.........
	defb 001h,0ffh,010h,0ffh,07fh,03fh,01fh,01fh,00fh,007h,003h,001h,001h,001h,001h,000h	; a1f6  .....?..........
	defb 017h,001h,0ffh,005h,03fh,007h,001h,001h,001h,001h,000h,009h,080h,0e0h,0f0h,0f8h	; a206  ....?...........
	defb 0feh,001h,0ffh,00ah,001h,0ffh,00ah,07fh,03fh,03fh,01fh,00fh,007h,003h,001h,001h	; a216  ........??......
	defb 001h,001h,000h,00eh,0c0h,0f8h,001h,0ffh,006h,07fh,01fh,007h,001h,000h,00ch,0c0h	; a226  ................
	defb 0e0h,0f8h,0fch,001h,0ffh,005h,001h,0ffh,013h,07fh,07fh,03fh,01fh,00fh,007h,003h	; a236  ...........?....
	defb 001h,001h,001h,001h,000h,005h,000h,000h,000h,0e0h,0fch,001h,0ffh,007h,03fh,00fh	; a246  ..............?.
	defb 003h,001h,000h,00dh,080h,0e0h,0f0h,0f8h,0feh,001h,0ffh,01ch,07fh,03fh,03fh,001h	; a256  .............??.
	defb 000h,005h,080h,0f0h,0feh,001h,0ffh,008h,03fh,007h,001h,001h,001h,001h,000h,00dh	; a266  ........?.......
	defb 000h,000h,0c0h,0e0h,0f8h,0fch,001h,0ffh,01ah,001h,000h,000h	; a276  ............

; ----------------------------------------------------------------------
; DATOS fondo_formas: Las piezas del horizonte y del cielo de las seis fases
;   0xa282..0xa892  (1552 bytes)
DATA_fondo_formas:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a282  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a28a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a292  ........
	defb 000h,018h,018h,03ch,03ch,07eh,07eh,018h	; a29a  ...<<~~.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a2a2  ........
	defb 000h,018h,018h,03ch,03ch,07eh,07eh,018h	; a2aa  ...<<~~.
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; a2b2  ........
	defb 03ch,03ch,07eh,07eh,0ffh,0ffh,018h,018h	; a2ba  <<~~....
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; a2c2  ........
	defb 03ch,03ch,07eh,07eh,0ffh,0ffh,018h,018h	; a2ca  <<~~....
	defb 000h,000h,000h,018h,018h,03ch,03ch,07eh	; a2d2  .....<<~
	defb 07eh,0ffh,0ffh,0ffh,0ffh,018h,018h,018h	; a2da  ~.......
	defb 000h,000h,000h,018h,018h,03ch,03ch,07eh	; a2e2  .....<<~
	defb 07eh,0ffh,0ffh,0ffh,0ffh,018h,018h,018h	; a2ea  ~.......
	defb 018h,018h,03ch,03ch,03ch,07eh,07eh,07eh	; a2f2  ..<<<~~~
	defb 0ffh,0ffh,0ffh,0ffh,018h,018h,018h,018h	; a2fa  ........
	defb 018h,018h,03ch,03ch,03ch,07eh,07eh,07eh	; a302  ..<<<~~~
	defb 0ffh,0ffh,0ffh,0ffh,018h,018h,018h,018h	; a30a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a312  ........
	defb 000h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a31a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a322  ........
	defb 000h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a32a  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,099h	; a332  ........
	defb 099h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a33a  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,099h	; a342  ........
	defb 099h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a34a  ........
	defb 000h,000h,000h,0ffh,099h,099h,0ffh,099h	; a352  ........
	defb 099h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a35a  ........
	defb 000h,000h,000h,0ffh,099h,099h,0ffh,099h	; a362  ........
	defb 099h,0ffh,099h,099h,0ffh,099h,099h,0ffh	; a36a  ........
	defb 0ffh,099h,099h,0ffh,099h,099h,0ffh,099h	; a372  ........
	defb 099h,0ffh,099h,099h,0ffh,0ffh,0e7h,0e7h	; a37a  ........
	defb 0ffh,099h,099h,0ffh,099h,099h,0ffh,099h	; a382  ........
	defb 099h,0ffh,099h,099h,0ffh,0ffh,0e7h,0e7h	; a38a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a392  ........
	defb 000h,001h,001h,003h,003h,007h,007h,00fh	; a39a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a3a2  ........
	defb 000h,080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h	; a3aa  ........
	defb 000h,000h,000h,000h,000h,000h,001h,001h	; a3b2  ........
	defb 003h,003h,007h,007h,00fh,00fh,01fh,01fh	; a3ba  ........
	defb 000h,000h,000h,000h,000h,000h,080h,080h	; a3c2  ........
	defb 0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h	; a3ca  ........
	defb 000h,000h,000h,001h,001h,003h,003h,007h	; a3d2  ........
	defb 007h,00fh,00fh,01fh,01fh,03fh,03fh,07fh	; a3da  .....??.
	defb 000h,000h,000h,080h,080h,0c0h,0c0h,0e0h	; a3e2  ........
	defb 0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0fch,0feh	; a3ea  ........
	defb 001h,003h,003h,007h,007h,00fh,00fh,01fh	; a3f2  ........
	defb 01fh,03fh,03fh,07fh,07fh,0ffh,0ffh,0ffh	; a3fa  .??.....
	defb 080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h	; a402  ........
	defb 0f8h,0fch,0fch,0feh,0feh,0ffh,0ffh,0ffh	; a40a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a412  ........
	defb 000h,001h,001h,001h,002h,001h,003h,007h	; a41a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a422  ........
	defb 000h,000h,080h,080h,040h,080h,040h,060h	; a42a  ....@.@`
	defb 000h,000h,000h,000h,000h,000h,001h,001h	; a432  ........
	defb 001h,002h,003h,006h,003h,003h,007h,00fh	; a43a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,080h	; a442  ........
	defb 080h,040h,0c0h,060h,0c0h,0c0h,060h,070h	; a44a  .@.`..`p
	defb 000h,000h,000h,000h,001h,001h,001h,002h	; a452  ........
	defb 003h,006h,003h,002h,003h,007h,00eh,01eh	; a45a  ........
	defb 000h,000h,000h,000h,000h,080h,080h,040h	; a462  .......@
	defb 0c0h,060h,0c0h,040h,0c0h,0e0h,070h,078h	; a46a  .`.@..px
	defb 000h,000h,001h,001h,001h,002h,003h,002h	; a472  ........
	defb 00dh,002h,003h,002h,007h,00fh,01eh,03eh	; a47a  .......>
	defb 000h,000h,000h,080h,080h,040h,0c0h,040h	; a482  .....@.@
	defb 0b0h,040h,0c0h,040h,0e0h,0f0h,078h,07ch	; a48a  .@.@..x|
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a492  ........
	defb 000h,000h,000h,003h,007h,005h,007h,007h	; a49a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a4a2  ........
	defb 000h,000h,000h,0c0h,0e0h,0e0h,020h,0e0h	; a4aa  ...... .
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a4b2  ........
	defb 000h,007h,00fh,00dh,00bh,00fh,00eh,007h	; a4ba  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a4c2  ........
	defb 000h,0e0h,0f0h,0f0h,0f0h,0d0h,030h,0e0h	; a4ca  ......0.
	defb 000h,000h,000h,000h,000h,000h,007h,01ch	; a4d2  ........
	defb 03fh,037h,02fh,03fh,03fh,03eh,039h,01fh	; a4da  ?7/??>9.
	defb 000h,000h,000h,000h,000h,000h,0e0h,038h	; a4e2  .......8
	defb 0fch,0fch,0f4h,0cch,0bch,07ch,0fch,0f8h	; a4ea  .....|..
	defb 000h,000h,000h,000h,000h,00fh,038h,040h	; a4f2  ......8@
	defb 07ch,077h,04fh,07fh,07fh,07eh,079h,027h	; a4fa  |wO..~y'
	defb 000h,000h,000h,000h,000h,0f0h,01ch,002h	; a502  ........
	defb 03eh,0feh,0fah,0c6h,0beh,07eh,0feh,0fch	; a50a  >....~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a512  ........
	defb 000h,006h,000h,000h,015h,015h,01fh,01fh	; a51a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a522  ........
	defb 000h,0a0h,000h,060h,060h,060h,0e0h,0f0h	; a52a  ...```..
	defb 000h,000h,000h,000h,000h,008h,014h,008h	; a532  ........
	defb 000h,024h,036h,036h,03fh,036h,03fh,036h	; a53a  .$66?6?6
	defb 000h,000h,000h,000h,000h,000h,0c8h,000h	; a542  ........
	defb 018h,098h,0d8h,0f8h,0f8h,0dch,0fch,0d4h	; a54a  ........
	defb 000h,000h,00ch,012h,00ch,000h,044h,066h	; a552  ......Df
	defb 077h,077h,07fh,04ch,04ch,07fh,07fh,04ch	; a55a  ww.LL..L
	defb 000h,000h,020h,054h,020h,00ch,04ch,06ch	; a562  .. T .Ll
	defb 07ch,07ch,0fch,0ceh,0ceh,0feh,0fah,0cah	; a56a  ||......
	defb 00eh,011h,00eh,000h,084h,0c6h,0e7h,0f7h	; a572  ........
	defb 0ffh,0ffh,0cch,0cch,0ffh,0ffh,0cch,0cch	; a57a  ........
	defb 030h,04ah,030h,006h,026h,036h,03eh,0beh	; a582  0J0.&6>.
	defb 0feh,0ffh,0cfh,0cfh,0ffh,0f9h,0cbh,0c9h	; a58a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a592  ........
	defb 004h,003h,004h,007h,01fh,00bh,00fh,01fh	; a59a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a5a2  ........
	defb 020h,0c0h,020h,0e0h,0f8h,010h,0f0h,0f8h	; a5aa   . .....
	defb 000h,000h,000h,000h,000h,000h,004h,003h	; a5b2  ........
	defb 004h,007h,01fh,00bh,00fh,01fh,035h,03fh	; a5ba  ......5?
	defb 000h,000h,000h,000h,000h,000h,020h,0c0h	; a5c2  ...... .
	defb 020h,0e0h,0f8h,010h,0f0h,0f8h,054h,0fch	; a5ca   .....T.
	defb 000h,000h,000h,008h,00ch,003h,00fh,004h	; a5d2  ........
	defb 00fh,01fh,00bh,00fh,01fh,035h,02ah,07fh	; a5da  .....5*.
	defb 000h,000h,000h,010h,030h,0c0h,0f0h,020h	; a5e2  ....0.. 
	defb 0f0h,0f8h,010h,0f0h,0f8h,054h,0ach,0feh	; a5ea  .....T..
	defb 008h,00ch,003h,007h,00fh,004h,00fh,01fh	; a5f2  ........
	defb 03fh,00bh,00bh,03fh,035h,02ah,075h,0ffh	; a5fa  ?..?5*u.
	defb 010h,030h,0c0h,0e0h,0f0h,020h,0f0h,0f8h	; a602  .0... ..
	defb 0fch,010h,010h,0fch,054h,0ach,056h,0ffh	; a60a  ....T.V.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a612  ........
	defb 000h,000h,003h,004h,005h,004h,003h,001h	; a61a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a622  ........
	defb 000h,000h,0c0h,020h,0a0h,020h,0c0h,080h	; a62a  ... . ..
	defb 000h,000h,000h,000h,000h,000h,000h,003h	; a632  ........
	defb 004h,01ah,009h,009h,00ah,004h,00bh,007h	; a63a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h	; a642  ........
	defb 0a0h,058h,090h,090h,050h,020h,0d0h,0e0h	; a64a  .X..P ..
	defb 000h,000h,000h,000h,000h,003h,004h,00ch	; a652  ........
	defb 032h,031h,011h,012h,00ch,034h,003h,007h	; a65a  21...4..
	defb 000h,000h,000h,000h,000h,0c0h,0a0h,0b0h	; a662  ........
	defb 04ch,08ch,088h,048h,030h,02ch,0c0h,0e0h	; a66a  L..H0,..
	defb 000h,000h,003h,00ch,019h,014h,062h,0e1h	; a672  ......b.
	defb 021h,022h,014h,018h,02ch,063h,003h,007h	; a67a  !"..,c..
	defb 000h,000h,0c0h,0b0h,098h,028h,046h,087h	; a682  .....(F.
	defb 084h,044h,028h,018h,034h,0c6h,0c0h,0e0h	; a68a  .D(.4...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a692  ........
	defb 000h,000h,000h,000h,007h,007h,007h,002h	; a69a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a6a2  ........
	defb 000h,000h,000h,000h,0e0h,0e0h,0e0h,040h	; a6aa  .......@
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a6b2  ........
	defb 000h,000h,00fh,00fh,00fh,00fh,002h,002h	; a6ba  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a6c2  ........
	defb 000h,000h,0f0h,0f0h,0f0h,0f0h,040h,040h	; a6ca  ......@@
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a6d2  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,004h,004h	; a6da  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a6e2  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,020h,020h	; a6ea  ......  
	defb 000h,000h,000h,000h,000h,000h,07fh,07fh	; a6f2  ........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,010h,010h	; a6fa  ........
	defb 000h,000h,000h,000h,000h,000h,0feh,0feh	; a702  ........
	defb 0feh,0feh,0feh,0feh,0feh,0feh,008h,008h	; a70a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a712  ........
	defb 00fh,009h,00dh,00bh,00dh,009h,00dh,00bh	; a71a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a722  ........
	defb 000h,040h,060h,0e0h,060h,060h,060h,0f0h	; a72a  .@`.```.
	defb 000h,000h,000h,000h,000h,000h,01fh,013h	; a732  ........
	defb 015h,019h,015h,013h,015h,019h,015h,013h	; a73a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,020h	; a742  ....... 
	defb 030h,0f0h,030h,030h,070h,070h,078h,0dch	; a74a  0.00ppx.
	defb 000h,000h,000h,000h,03fh,029h,035h,023h	; a752  ....?)5#
	defb 035h,029h,035h,023h,035h,029h,035h,023h	; a75a  5)5#5)5#
	defb 000h,000h,000h,000h,010h,038h,038h,0e8h	; a762  .....88.
	defb 028h,038h,038h,038h,058h,058h,0fch,0deh	; a76a  (888XX..
	defb 000h,000h,07fh,063h,055h,049h,055h,063h	; a772  ...cUIUc
	defb 055h,049h,055h,063h,055h,049h,055h,063h	; a77a  UIUcUIUc
	defb 000h,000h,018h,018h,03ch,0fch,034h,034h	; a782  ....<.44
	defb 034h,034h,03ch,03ch,05ch,05ch,0feh,0dbh	; a78a  44<<\\..
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; a792  ........
	defb 018h,018h,03ch,03ch,03ch,03ch,07eh,07eh	; a79a  ..<<<<~~
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; a7a2  ........
	defb 018h,018h,03ch,03ch,03ch,03ch,07eh,07eh	; a7aa  ..<<<<~~
	defb 000h,000h,000h,000h,018h,018h,018h,018h	; a7b2  ........
	defb 03ch,03ch,03ch,03ch,07eh,07eh,07eh,07eh	; a7ba  <<<<~~~~
	defb 000h,000h,000h,000h,018h,018h,018h,018h	; a7c2  ........
	defb 03ch,03ch,03ch,03ch,07eh,07eh,07eh,07eh	; a7ca  <<<<~~~~
	defb 000h,000h,018h,018h,018h,018h,03ch,03ch	; a7d2  ......<<
	defb 03ch,03ch,07eh,07eh,07eh,07eh,0ffh,0ffh	; a7da  <<~~~~..
	defb 000h,000h,018h,018h,018h,018h,03ch,03ch	; a7e2  ......<<
	defb 03ch,03ch,07eh,07eh,07eh,07eh,0ffh,0ffh	; a7ea  <<~~~~..
	defb 018h,018h,018h,018h,03ch,03ch,03ch,03ch	; a7f2  ....<<<<
	defb 07eh,07eh,07eh,07eh,0ffh,0ffh,0ffh,0ffh	; a7fa  ~~~~....
	defb 018h,018h,018h,018h,03ch,03ch,03ch,03ch	; a802  ....<<<<
	defb 07eh,07eh,07eh,07eh,0ffh,0ffh,0ffh,0ffh	; a80a  ~~~~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a812  ........
	defb 000h,000h,000h,000h,0cch,0cch,0cch,0cch	; a81a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a822  ........
	defb 000h,000h,000h,000h,0cch,0cch,0cch,0cch	; a82a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a832  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a83a  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a842  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a84a  ........
	defb 000h,000h,000h,000h,0cch,0cch,0cch,0cch	; a852  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a85a  ........
	defb 000h,000h,000h,000h,0cch,0cch,0cch,0cch	; a862  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a86a  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a872  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a87a  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a882  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; a88a  ........

; ----------------------------------------------------------------------
; DATOS fondo_fases: Los tres trozos de cada fase
;   0xa892..0xa8b6  (36 bytes)
DATA_fondo_fases:
	defw 0a292h,0a312h,0a392h	; a892
	defw 0a412h,0a492h,0a512h	; a898
	defw 0a592h,0a612h,0a692h	; a89e
	defw 0a712h,0a792h,0a812h	; a8a4
	defw 0a712h,0a512h,0a492h	; a8aa
	defw 0a792h,0a392h,0a812h	; a8b0

; ----------------------------------------------------------------------
; DATOS marcador_formas: Las piezas de los marcos, los avisos, los nombres y
;   las barras
;   0xa8b6..0xab1e  (616 bytes)
DATA_marcador_formas:
	defb 0ffh,0ffh,0c0h,0c0h,0c7h,0c7h,0c6h,0c6h	; a8b6  ........
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h	; a8be  ........
	defb 0c6h,0c6h,0c7h,0c7h,0c0h,0c0h,0ffh,0ffh	; a8c6  ........
	defb 000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh	; a8ce  ........
	defb 063h,063h,0e3h,0e3h,003h,003h,0ffh,0ffh	; a8d6  cc......
	defb 063h,063h,063h,063h,063h,063h,063h,063h	; a8de  cccccccc
	defb 0ffh,0ffh,003h,003h,0e3h,0e3h,063h,063h	; a8e6  ......cc
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; a8ee  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a8f6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a8fe  ........
	defb 03ch,07eh,0ffh,0fdh,0fdh,0fbh,066h,03ch	; a906  <~....f<
	defb 000h,000h,07fh,040h,04eh,049h,049h,049h	; a90e  ...@NIII
	defb 000h,000h,0ffh,000h,032h,04ah,04ah,04ah	; a916  ....2JJJ
	defb 04eh,048h,048h,048h,040h,07fh,000h,000h	; a91e  NHHH@...
	defb 04ah,04ah,049h,031h,000h,0ffh,000h,000h	; a926  JJI1....
	defb 000h,000h,0ffh,000h,02eh,028h,028h,0aeh	; a92e  .....((.
	defb 000h,000h,0feh,002h,0e2h,092h,092h,092h	; a936  ........
	defb 0a8h,0a8h,048h,04eh,000h,0ffh,000h,000h	; a93e  ..HN....
	defb 0e2h,0a2h,092h,092h,002h,0feh,000h,000h	; a946  ........
	defb 000h,000h,001h,003h,005h,00bh,03fh,072h	; a94e  ......?r
	defb 000h,000h,080h,0c0h,0a0h,0d0h,0fch,04eh	; a956  .......N
	defb 0e1h,01eh,000h,000h,000h,000h,000h,000h	; a95e  ........
	defb 087h,078h,000h,000h,000h,000h,000h,000h	; a966  .x......
	defb 000h,000h,07fh,040h,04ch,052h,050h,048h	; a96e  ...@LRPH
	defb 000h,000h,0ffh,000h,097h,092h,092h,0f2h	; a976  ........
	defb 044h,042h,052h,04ch,040h,07fh,000h,000h	; a97e  DBRL@...
	defb 092h,092h,092h,097h,000h,0ffh,000h,000h	; a986  ........
	defb 000h,000h,0ffh,000h,047h,044h,044h,047h	; a98e  ....GDDG
	defb 000h,000h,0feh,002h,072h,04ah,04ah,04ah	; a996  ....rJJJ
	defb 044h,044h,044h,077h,000h,0ffh,000h,000h	; a99e  DDDw....
	defb 04ah,04ah,04ah,072h,002h,0feh,000h,000h	; a9a6  JJJr....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9ae  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9b6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9be  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9c6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9ce  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9d6  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9de  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a9e6  ........
	defb 000h,000h,081h,081h,0ffh,0ffh,000h,000h	; a9ee  ........
	defb 000h,000h,081h,081h,0ffh,0ffh,000h,000h	; a9f6  ........
	defb 000h,000h,081h,081h,0ffh,0ffh,000h,000h	; a9fe  ........
	defb 000h,000h,081h,081h,0ffh,0ffh,000h,000h	; aa06  ........
	defb 0ffh,0ffh,0c0h,0dfh,0dfh,0d8h,0dbh,0dbh	; aa0e  ........
	defb 0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh	; aa16  ........
	defb 0dbh,0dbh,0d8h,0dfh,0dfh,0c0h,0ffh,0ffh	; aa1e  ........
	defb 0ffh,0ffh,000h,0ffh,0ffh,000h,0ffh,0ffh	; aa26  ........
	defb 0dbh,0dbh,01bh,0fbh,0fbh,003h,0ffh,0ffh	; aa2e  ........
	defb 0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh	; aa36  ........
	defb 0ffh,0ffh,003h,0fbh,0fbh,01bh,0dbh,0dbh	; aa3e  ........
	defb 0ffh,0ffh,000h,0ffh,0ffh,000h,0ffh,0ffh	; aa46  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa4e  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aa56  ........
	defb 0ffh,0ffh,0c0h,0dfh,0dfh,0c0h,0ffh,0ffh	; aa5e  ........
	defb 0ffh,0ffh,000h,0ffh,0ffh,000h,0ffh,0ffh	; aa66  ........
	defb 0ffh,0ffh,003h,0fbh,0fbh,003h,0ffh,0ffh	; aa6e  ........
	defb 000h,07eh,066h,05ah,05ah,066h,07eh,000h	; aa76  .~fZZf~.
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; aa7e  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; aa86  ........
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; aa8e  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aa96  ........
	defb 001h,001h,003h,003h,007h,007h,00fh,00fh	; aa9e  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; aaa6  ........
	defb 01fh,003h,003h,003h,003h,003h,003h,003h	; aaae  ........
	defb 0f8h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; aab6  ........
	defb 003h,003h,003h,003h,003h,003h,003h,01fh	; aabe  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0f8h	; aac6  ........
	defb 00fh,00fh,007h,007h,003h,003h,001h,001h	; aace  ........
	defb 0f0h,0f0h,0e0h,0e0h,0c0h,0c0h,080h,080h	; aad6  ........
	defb 000h,000h,000h,000h,003h,00fh,03fh,0ffh	; aade  ......?.
	defb 000h,000h,000h,080h,080h,080h,0ffh,0ffh	; aae6  ........
	defb 0ffh,03fh,00fh,003h,000h,000h,000h,000h	; aaee  .?......
	defb 0ffh,0ffh,080h,080h,080h,000h,000h,000h	; aaf6  ........
	defb 000h,000h,000h,001h,001h,001h,0ffh,0ffh	; aafe  ........
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,0ffh	; ab06  ........
	defb 0ffh,0ffh,001h,001h,001h,000h,000h,000h	; ab0e  ........
	defb 0ffh,0fch,0f0h,0c0h,000h,000h,000h,000h	; ab16  ........

; ----------------------------------------------------------------------
; DATOS colores_ab1e: Los colores del marcador, primer tercio
;   0xab1e..0xab37  (25 bytes)
DATA_colores_ab1e:
	defb 001h,080h,008h,001h,070h,040h,001h,0f0h,020h,001h,070h,040h,001h,020h,018h,001h	; ab1e  ....p@.. .p@. ..
	defb 050h,008h,001h,020h,020h,001h,000h,020h,000h	; ab2e  P..  .. .

; ----------------------------------------------------------------------
; DATOS colores_ab37: Segundo tercio
;   0xab37..0xab5c  (37 bytes)
DATA_colores_ab37:
	defb 001h,080h,008h,001h,070h,040h,001h,0f0h,020h,001h,070h,040h,001h,020h,018h,001h	; ab37  ....p@.. .p@. ..
	defb 050h,008h,001h,020h,020h,001h,0a0h,020h,001h,090h,020h,001h,000h,040h,001h,000h	; ab47  P..  .. .. ..@..
	defb 048h,001h,060h,020h,000h	; ab57

; ----------------------------------------------------------------------
; DATOS colores_ab5c: Tercer tercio
;   0xab5c..0xab63  (7 bytes)
DATA_colores_ab5c:
	defb 001h,00eh,018h,001h,020h,008h,000h	; ab5c

; ----------------------------------------------------------------------
; DATOS colores_ab63: Los colores del fondo de la fase 1
;   0xab63..0xab76  (19 bytes)
DATA_colores_ab63:
	defb 001h,04fh,008h,001h,06fh,008h,001h,030h,080h,001h,080h,080h,001h,020h,080h,001h	; ab63  .O..o..0..... ..
	defb 0f0h,080h,000h	; ab73

; ----------------------------------------------------------------------
; DATOS colores_ab76: Los de la fase 2, que siguen en los del jefe 1
;   0xab76..0xab88  (18 bytes)
DATA_colores_ab76:
	defb 001h,05eh,008h,001h,06fh,008h,001h,040h,080h,001h,070h,080h,001h,0e0h,080h,001h	; ab76  .^..o..@..p.....
	defb 0f0h,080h	; ab86

; ----------------------------------------------------------------------
; DATOS colores_ab88: Los colores del jefe 1
;   0xab88..0xac12  (138 bytes)
DATA_colores_ab88:
	defb 001h,020h,030h,001h,027h,008h,001h,020h,009h,001h,023h,007h,001h,020h,004h,001h	; ab88  . 0.'.. ..#.. ..
	defb 023h,004h,001h,020h,008h,001h,023h,008h,001h,020h,038h,001h,02ch,008h,001h,027h	; ab98  #.. ..#.. 8.,..'
	defb 008h,001h,020h,060h,001h,02ch,008h,001h,020h,018h,001h,02fh,005h,001h,00fh,003h	; aba8  .. `.,.. ../....
	defb 001h,020h,008h,001h,00fh,003h,001h,02fh,00ah,001h,00fh,003h,001h,020h,008h,001h	; abb8  . ...../..... ..
	defb 00fh,003h,001h,02fh,005h,001h,020h,028h,001h,02ch,007h,00fh,001h,02ch,007h,00fh	; abc8  .../.. (.,...,..
	defb 001h,00fh,003h,001h,02fh,005h,001h,00fh,003h,001h,02fh,005h,001h,02ch,010h,02ch	; abd8  ..../...../..,.,
	defb 00ch,00fh,001h,02fh,005h,02ch,00ch,00fh,001h,02fh,005h,001h,02ch,005h,001h,00ch	; abe8  .../.,.../..,...
	defb 003h,001h,02ch,005h,001h,00ch,006h,001h,02ch,003h,001h,02fh,002h,001h,00ch,003h	; abf8  ..,.....,../....
	defb 001h,02ch,003h,001h,02fh,002h,001h,0f0h,010h,000h	; ac08  .,../.....

; ----------------------------------------------------------------------
; DATOS colores_ac12: Los de la fase 3
;   0xac12..0xac25  (19 bytes)
DATA_colores_ac12:
	defb 001h,07fh,008h,001h,06fh,008h,001h,040h,080h,001h,0c0h,080h,001h,040h,080h,001h	; ac12  ....o..@.....@..
	defb 0f0h,080h,000h	; ac22

; ----------------------------------------------------------------------
; DATOS colores_ac25: Los de la fase 4, que siguen en los del jefe 2
;   0xac25..0xac37  (18 bytes)
DATA_colores_ac25:
	defb 001h,00fh,008h,001h,06fh,008h,001h,0e0h,080h,001h,0e0h,080h,001h,040h,080h,001h	; ac25  ....o........@..
	defb 0f0h,080h	; ac35

; ----------------------------------------------------------------------
; DATOS colores_ac37: Los del jefe 2
;   0xac37..0xacf0  (185 bytes)
DATA_colores_ac37:
	defb 001h,0f0h,020h,001h,0e0h,022h,001h,0efh,006h,001h,0e0h,008h,001h,0efh,008h,001h	; ac37  .. .."..........
	defb 0e0h,008h,001h,0f0h,038h,001h,0e1h,008h,001h,0e0h,003h,001h,010h,002h,001h,0e0h	; ac47  ....8...........
	defb 002h,001h,010h,001h,001h,0e1h,006h,001h,010h,002h,001h,0e1h,010h,001h,0e0h,007h	; ac57  ................
	defb 001h,010h,001h,001h,0e0h,008h,001h,0e1h,008h,0efh,0e1h,0efh,0e1h,0efh,0e1h,0efh	; ac67  ................
	defb 0e1h,001h,0f0h,010h,0efh,0e1h,0efh,0e1h,0efh,0e1h,0efh,0e1h,001h,0f0h,008h,001h	; ac77  ................
	defb 0e1h,028h,001h,0e4h,004h,001h,014h,004h,001h,0e1h,008h,001h,014h,004h,001h,0e4h	; ac87  .(..............
	defb 008h,001h,014h,004h,001h,0e1h,008h,001h,014h,004h,001h,0e4h,004h,001h,0e1h,008h	; ac97  ................
	defb 001h,0f1h,008h,001h,0e1h,008h,001h,0f1h,008h,001h,0e1h,008h,001h,0e4h,004h,001h	; aca7  ................
	defb 014h,004h,001h,0e4h,004h,001h,014h,008h,001h,0e4h,004h,001h,014h,004h,001h,0e4h	; acb7  ................
	defb 008h,001h,014h,004h,001h,0e4h,004h,001h,014h,008h,001h,0e4h,004h,001h,014h,004h	; acc7  ................
	defb 001h,0e4h,008h,001h,014h,004h,001h,0e4h,004h,001h,014h,008h,001h,0e4h,004h,001h	; acd7  ................
	defb 014h,004h,001h,0e4h,004h,001h,0f0h,010h,000h	; ace7  .........

; ----------------------------------------------------------------------
; DATOS colores_acf0: Los de la fase 5
;   0xacf0..0xad03  (19 bytes)
DATA_colores_acf0:
	defb 001h,0dfh,008h,001h,04fh,008h,001h,0c0h,080h,001h,040h,080h,001h,010h,080h,001h	; acf0  ....O.....@.....
	defb 0f0h,080h,000h	; ad00

; ----------------------------------------------------------------------
; DATOS colores_ad03: Los de la fase 6, que siguen en los del jefe 3
;   0xad03..0xad15  (18 bytes)
DATA_colores_ad03:
	defb 001h,0afh,008h,001h,06fh,008h,001h,0c0h,080h,001h,0c0h,080h,001h,040h,080h,001h	; ad03  ....o........@..
	defb 0f0h,080h	; ad13

; ----------------------------------------------------------------------
; DATOS colores_ad15: Los del jefe 3
;   0xad15..0xada0  (139 bytes)
DATA_colores_ad15:
	defb 001h,0e0h,026h,001h,0e1h,002h,001h,0e0h,003h,001h,0efh,005h,001h,0e1h,002h,001h	; ad15  ..&.............
	defb 0e0h,006h,001h,0efh,008h,001h,0e0h,003h,001h,0efh,005h,001h,0e0h,006h,001h,0e1h	; ad25  ................
	defb 002h,001h,0efh,008h,001h,0e1h,002h,001h,0e0h,01eh,001h,0f0h,010h,001h,0e0h,011h	; ad35  ................
	defb 001h,0e1h,007h,001h,0e1h,017h,0e0h,001h,0e1h,010h,0e0h,001h,0e1h,00ah,001h,0efh	; ad45  ................
	defb 004h,001h,0e1h,008h,0e0h,001h,0e0h,011h,001h,0e1h,007h,001h,0f0h,008h,001h,0e0h	; ad55  ................
	defb 008h,001h,0e1h,008h,001h,0e0h,008h,001h,0e1h,008h,0e0h,001h,0e1h,01eh,0e0h,001h	; ad65  ................
	defb 0e1h,017h,0e0h,001h,0e1h,010h,001h,0e0h,008h,001h,0e1h,007h,001h,0e0h,009h,001h	; ad75  ................
	defb 0e1h,017h,0e0h,001h,0e1h,007h,0e0h,001h,0e1h,017h,0e0h,001h,0e1h,007h,0e0h,001h	; ad85  ................
	defb 0e1h,017h,0e0h,001h,0e1h,007h,0e0h,001h,0f0h,010h,000h	; ad95  ...........

; ----------------------------------------------------------------------
; DATOS jefe_mascaras: Las mascaras con que se deshace el jefe
;   0xada0..0xadaa  (10 bytes)
DATA_jefe_mascaras:
	defb 0aah,055h	; ada0
	defb 044h,022h	; ada2
	defb 088h,011h	; ada4
	defb 000h,011h	; ada6
	defb 000h,000h	; ada8

; ----------------------------------------------------------------------
; DATOS jefe_1_rle: El dibujo del jefe 1, comprimido
;   0xadaa..0xaef7  (333 bytes)
DATA_jefe_1_rle:
	defb 001h,000h,00dh,001h,001h,001h,003h,007h,001h,000h,008h,00fh,00fh,01fh,01fh,001h	; adaa  ................
	defb 03fh,003h,07fh,000h,003h,01fh,07fh,001h,0ffh,004h,03fh,001h,0ffh,007h,0f3h,0e7h	; adba  ?.........?.....
	defb 0cfh,08fh,087h,087h,0cfh,001h,0ffh,009h,0fch,001h,0ffh,007h,000h,0c0h,0f8h,0feh	; adca  ................
	defb 0ffh,0ffh,09fh,0c7h,001h,0ffh,008h,0e7h,0f3h,0f9h,0f8h,0fch,0fch,0feh,0feh,001h	; adda  ................
	defb 000h,005h,080h,0c0h,0e0h,001h,000h,008h,0f0h,0f0h,0f8h,0f8h,001h,0fch,003h,0feh	; adea  ................
	defb 001h,000h,010h,001h,07fh,003h,001h,0ffh,005h,001h,001h,007h,003h,0fch,0f8h,0f9h	; adfa  ................
	defb 0f1h,0e3h,0e3h,0e7h,0c7h,001h,0ffh,010h,001h,0ffh,007h,0feh,001h,0ffh,003h,0f0h	; ae0a  ................
	defb 0cfh,0bfh,07fh,001h,0ffh,011h,001h,0ffh,003h,00fh,0f3h,0fdh,0feh,001h,0ffh,008h	; ae1a  ................
	defb 07fh,001h,0feh,003h,001h,0ffh,005h,001h,000h,008h,001h,0ffh,008h,001h,080h,007h	; ae2a  ................
	defb 0c0h,001h,003h,008h,0c7h,001h,0cfh,005h,0ffh,0ffh,003h,001h,007h,007h,001h,0ffh	; ae3a  ................
	defb 008h,0feh,0fdh,0fdh,001h,0fbh,003h,0ffh,0ffh,0f8h,0e0h,0c0h,080h,080h,003h,007h	; ae4a  ................
	defb 007h,001h,0ffh,008h,007h,007h,003h,080h,080h,0c0h,0e0h,0f8h,01fh,007h,003h,001h	; ae5a  ................
	defb 001h,002h,0c0h,0e0h,0e0h,07fh,0bfh,0bfh,001h,0dfh,003h,0ffh,0ffh,0e0h,0e0h,0c0h	; ae6a  ................
	defb 001h,001h,002h,003h,007h,01fh,001h,0ffh,010h,001h,0c0h,008h,001h,0ffh,008h,0c0h	; ae7a  ................
	defb 001h,0e0h,007h,0f8h,0e0h,0c0h,080h,080h,000h,000h,007h,01fh,007h,003h,001h,001h	; ae8a  ................
	defb 001h,001h,000h,003h,0e0h,007h,007h,003h,080h,080h,0c0h,0e0h,0f8h,0e0h,0e0h,0c0h	; ae9a  ................
	defb 001h,001h,002h,003h,007h,01fh,0f8h,0e0h,0c0h,080h,080h,001h,000h,003h,01fh,007h	; aeaa  ................
	defb 003h,001h,001h,001h,001h,000h,004h,000h,000h,003h,080h,080h,0c0h,0e0h,0f8h,000h	; aeba  ................
	defb 000h,0c0h,001h,001h,002h,003h,007h,01fh,0f8h,0e0h,0c0h,080h,080h,001h,000h,003h	; aeca  ................
	defb 01fh,007h,003h,001h,001h,002h,001h,000h,003h,001h,000h,003h,080h,080h,0c0h,0e0h	; aeda  ................
	defb 0f8h,000h,000h,000h,001h,001h,002h,003h,007h,01fh,001h,000h,000h	; aeea  .............

; ----------------------------------------------------------------------
; DATOS jefe_2_rle: El dibujo del jefe 2, comprimido
;   0xaef7..0xb06c  (373 bytes)
DATA_jefe_2_rle:
	defb 001h,000h,010h,001h,000h,013h,001h,001h,001h,003h,003h,007h,007h,007h,03fh,001h	; aef7  ..............?.
	defb 0ffh,006h,007h,001h,00fh,006h,007h,001h,0ffh,008h,0e0h,0fch,001h,0ffh,004h,0f3h	; af07  ................
	defb 0f9h,001h,000h,003h,080h,0c0h,0c0h,0e0h,0e0h,0f9h,001h,0fch,004h,0feh,0feh,0ffh	; af17  ................
	defb 0e0h,001h,0f0h,006h,0e0h,001h,000h,010h,001h,000h,020h,001h,000h,008h,0ffh,080h	; af27  .......... .....
	defb 0ffh,080h,0ffh,080h,0ffh,000h,007h,007h,003h,003h,001h,001h,001h,001h,000h,003h	; af37  ................
	defb 001h,0ffh,004h,07fh,00fh,03fh,007h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; af47  .....?..........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,001h,0ffh,006h,0fch,0e0h,0e0h,0e0h,0c0h,0c0h	; af57  ................
	defb 080h,000h,000h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0feh,000h,0feh,000h	; af67  ................
	defb 0feh,000h,0feh,001h,000h,011h,00fh,0f1h,00fh,0f1h,00fh,0f1h,00fh,001h,000h,009h	; af77  ................
	defb 0ffh,0ffh,0ach,09ch,0ach,09ch,0ach,09ch,0ffh,0ffh,0bch,05ch,0bch,05ch,0bch,05ch	; af87  ...........\.\.\
	defb 0ach,09ch,0ach,09ch,0ach,09ch,0ffh,0ffh,0bch,05ch,0bch,05ch,0bch,05ch,001h,0ffh	; af97  .........\.\.\..
	defb 004h,057h,02fh,057h,02fh,057h,02fh,0f0h,0c0h,080h,080h,001h,000h,004h,057h,02fh	; afa7  .W/W/W/.......W/
	defb 057h,02fh,057h,02fh,0ffh,0ffh,001h,000h,004h,080h,080h,0c0h,0f0h,00fh,003h,00dh	; afb7  W/W/............
	defb 00dh,001h,000h,004h,0ffh,0ffh,0e0h,0e1h,0e0h,0e1h,0e0h,0e1h,001h,000h,004h,001h	; afc7  ................
	defb 001h,002h,003h,00fh,0e0h,0e1h,0e0h,0e1h,0e0h,0e1h,001h,0ffh,004h,0b8h,078h,0b8h	; afd7  ..............x.
	defb 078h,0b8h,078h,0ffh,0ffh,0b1h,073h,0b1h,073h,0b1h,073h,0b8h,078h,0b8h,078h,0b8h	; afe7  x.x...s.s.s.x.x.
	defb 078h,0ffh,0ffh,0b1h,073h,0b1h,073h,0b1h,073h,0ffh,0ffh,0f0h,0c0h,080h,080h,000h	; aff7  x...s.s.s.......
	defb 000h,001h,001h,001h,003h,00fh,003h,00dh,00dh,000h,000h,080h,0c0h,003h,001h,001h	; b007  ................
	defb 001h,000h,000h,080h,080h,0c0h,0f0h,0c0h,080h,000h,000h,001h,001h,002h,003h,00fh	; b017  ................
	defb 0f0h,0c0h,080h,080h,000h,003h,007h,007h,00fh,003h,00dh,00dh,000h,0c0h,0e0h,0e0h	; b027  ................
	defb 007h,007h,003h,000h,080h,080h,0c0h,0f0h,0e0h,0e0h,0c0h,000h,001h,001h,002h,003h	; b037  ................
	defb 00fh,0f0h,0c0h,080h,080h,003h,007h,00fh,00fh,00fh,003h,00dh,00dh,0c0h,0e0h,0f0h	; b047  ................
	defb 0f0h,00fh,00fh,007h,003h,080h,080h,0c0h,001h,0f0h,003h,0e0h,0c0h,001h,001h,002h	; b057  ................
	defb 003h,00fh,001h,000h,000h	; b067

; ----------------------------------------------------------------------
; DATOS jefe_3_rle: El dibujo del jefe 3, comprimido
;   0xb06c..0xb1c4  (344 bytes)
DATA_jefe_3_rle:
	defb 001h,000h,00bh,03fh,01fh,00fh,007h,003h,001h,000h,008h,003h,003h,007h,00fh,01fh	; b06c  ...?............
	defb 01fh,03fh,03fh,001h,000h,003h,003h,08fh,0dfh,0efh,0efh,001h,001h,001h,007h,07fh	; b07c  .??.............
	defb 001h,0ffh,005h,0dfh,0bfh,001h,0ffh,00eh,080h,0e0h,0feh,0bfh,087h,0e0h,0fch,0feh	; b08c  ................
	defb 001h,000h,003h,0c0h,0f1h,0fbh,0f7h,0f7h,001h,0ffh,008h,0fbh,0fdh,001h,0ffh,006h	; b09c  ................
	defb 001h,000h,003h,0fch,0f8h,0f0h,0e0h,0c0h,001h,000h,008h,0c0h,0c0h,0e0h,0f0h,0f8h	; b0ac  ................
	defb 0f8h,0fch,0fch,001h,000h,010h,03fh,001h,07fh,004h,001h,0ffh,003h,001h,000h,008h	; b0bc  ......?.........
	defb 0ffh,001h,0feh,007h,0ffh,0e0h,09fh,07fh,07fh,060h,060h,070h,0ffh,01fh,0e0h,0ffh	; b0cc  .........``p....
	defb 0ffh,001h,003h,003h,07ch,001h,0ffh,007h,003h,007h,0e7h,001h,0ffh,004h,0f3h,0ffh	; b0dc  ....|...........
	defb 0f8h,007h,0ffh,0ffh,001h,0c0h,003h,0ffh,007h,0f9h,0feh,0feh,006h,006h,00eh,0c0h	; b0ec  ................
	defb 0e0h,0e7h,001h,07fh,004h,0cfh,03eh,001h,0ffh,007h,0fch,001h,0feh,004h,0ffh,0ffh	; b0fc  ......>.........
	defb 0ffh,001h,000h,008h,0ffh,001h,07fh,007h,001h,000h,008h,001h,001h,006h,003h,003h	; b10c  ................
	defb 001h,0feh,008h,001h,003h,006h,001h,001h,001h,000h,001h,0feh,007h,07eh,0ffh,001h	; b11c  .............~..
	defb 07fh,004h,03fh,01fh,01fh,0fdh,001h,0ffh,007h,01fh,00fh,007h,007h,003h,003h,001h	; b12c  ..?.............
	defb 001h,001h,000h,001h,0ffh,004h,0fch,0f0h,0c0h,0ffh,09fh,001h,0ffh,007h,001h,0feh	; b13c  ................
	defb 003h,001h,0fch,003h,0f8h,0f8h,001h,0ffh,004h,03fh,00fh,003h,0ffh,0f0h,0f0h,0e0h	; b14c  .........?......
	defb 0e0h,0c0h,080h,000h,000h,001h,07fh,007h,07fh,001h,080h,006h,0c0h,0c0h,001h,07fh	; b15c  ................
	defb 007h,07eh,001h,0c0h,006h,080h,000h,0fdh,001h,0ffh,007h,09fh,001h,0ffh,007h,001h	; b16c  .~..............
	defb 0ffh,003h,0f8h,0c0h,080h,0c0h,001h,0ffh,004h,01fh,003h,001h,001h,001h,003h,0ffh	; b17c  ................
	defb 0fdh,001h,0ffh,007h,09fh,001h,0ffh,007h,0ffh,0fch,0f0h,0c0h,080h,080h,0c0h,0ffh	; b18c  ................
	defb 0ffh,03fh,00fh,003h,001h,001h,002h,003h,0ffh,0fdh,001h,0ffh,004h,0fch,0f0h,0e0h	; b19c  .?..............
	defb 09fh,001h,0ffh,004h,03fh,00fh,007h,0c0h,0c0h,001h,080h,004h,0c0h,0ffh,003h,003h	; b1ac  ....?...........
	defb 001h,001h,004h,003h,0ffh,001h,000h,000h	; b1bc  ........

; ----------------------------------------------------------------------
; DATOS bocas_punteros: El orden de los dibujos del centro de cada jefe
;   0xb1c4..0xb1ca  (6 bytes)
DATA_bocas_punteros:
	defw 0b1cah,0b1d1h,0b1d8h	; b1c4  -> DATA_bocas_orden 0xb1d1 0xb1d8

; ----------------------------------------------------------------------
; DATOS bocas_orden: Los tres, cada uno hasta 0xFF: el 0 es la boca abierta
;   0xb1ca..0xb1df  (21 bytes)
DATA_bocas_orden:
	defb 000h,001h,002h,003h,002h,001h,0ffh	; b1ca
	defb 003h,002h,001h,000h,001h,002h,0ffh	; b1d1
	defb 003h,002h,001h,000h,001h,002h,0ffh	; b1d8

; ----------------------------------------------------------------------
; DATOS enemigos_colores: El color de los enemigos por fase y segun de donde
;   salen
;   0xb1df..0xb1f7  (24 bytes)
DATA_enemigos_colores:
	defb 00fh,001h,00fh,00ch	; b1df
	defb 001h,004h,001h,00dh	; b1e3
	defb 004h,004h,005h,008h	; b1e7
	defb 007h,00fh,003h,005h	; b1eb
	defb 00fh,00eh,00fh,004h	; b1ef
	defb 00fh,00eh,007h,008h	; b1f3

; ----------------------------------------------------------------------
; DATOS suelo_bandas: Los tres repartos de las bandas del suelo: lineas hasta
;   cambiar de color, y 0
;   0xb1f7..0xb21c  (37 bytes)
DATA_suelo_bandas:
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,009h,000h,001h,001h,003h,004h	; b1f7  ................
	defb 005h,006h,006h,007h,009h,009h,00bh,002h,000h,002h,002h,004h,004h,006h,006h,007h	; b207  ................
	defb 008h,009h,00ah,006h,000h	; b217

; ----------------------------------------------------------------------
; DATOS titulo_formas_rle: Las formas del titulo, comprimidas
;   0xb21c..0xb3b1  (405 bytes)

; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
DATA_titulo_formas_rle:
	defb 001h,000h,00ah,003h,00fh,01fh,03fh,07fh,07fh,001h,000h,008h,001h,07fh,004h,03fh	; b21c  ......?........?
	defb 03fh,01fh,00fh,000h,07fh,0ffh,0ffh,0feh,0f8h,0f0h,0f0h,000h,001h,0ffh,003h,001h	; b22c  ?...............
	defb 000h,004h,0f0h,0f0h,0f8h,0feh,001h,0ffh,004h,001h,000h,004h,0c0h,0f0h,0f8h,0fch	; b23c  ................
	defb 001h,000h,008h,003h,001h,000h,007h,001h,03fh,006h,000h,000h,001h,0ffh,006h,000h	; b24c  ........?.......
	defb 000h,0ffh,0ffh,07fh,03fh,03fh,03fh,07fh,0ffh,0feh,001h,0ffh,00dh,000h,000h,0feh	; b25c  ....???.........
	defb 0fch,0f8h,0e0h,0c0h,000h,000h,000h,001h,0f8h,008h,001h,000h,008h,001h,0f8h,004h	; b26c  ................
	defb 001h,0ffh,004h,001h,000h,004h,001h,0ffh,004h,001h,007h,008h,001h,0ffh,008h,001h	; b27c  ................
	defb 007h,004h,001h,0ffh,010h,001h,0f8h,004h,001h,0ffh,004h,001h,000h,004h,001h,0f8h	; b28c  ................
	defb 008h,001h,000h,008h,001h,0ffh,004h,001h,007h,004h,001h,0ffh,008h,001h,007h,008h	; b29c  ................
	defb 001h,0ffh,008h,0f8h,0fch,0fch,0feh,0feh,0feh,0ffh,0ffh,001h,000h,008h,001h,0ffh	; b2ac  ................
	defb 006h,0fdh,0fdh,000h,080h,080h,080h,0c0h,0c0h,0c0h,0e0h,001h,000h,004h,001h,001h	; b2bc  ................
	defb 002h,003h,003h,07fh,07fh,001h,0ffh,006h,007h,007h,00fh,00fh,01fh,01fh,03eh,03eh	; b2cc  ..............>>
	defb 001h,0ffh,008h,0fdh,0fdh,001h,0fch,006h,0e0h,0e0h,0f0h,0f0h,0f9h,07fh,07fh,07fh	; b2dc  ................
	defb 001h,0fch,008h,03fh,03fh,03fh,01fh,01fh,01fh,00eh,00eh,07ch,07ch,0f8h,0f8h,0f0h	; b2ec  ...???.....||...
	defb 0f0h,0e0h,0e0h,001h,0ffh,008h,0c0h,0c0h,080h,080h,001h,000h,004h,001h,0ffh,008h	; b2fc  ................
	defb 001h,000h,004h,007h,0ffh,0ffh,0ffh,000h,000h,00fh,001h,0ffh,008h,007h,001h,000h	; b30c  ................
	defb 004h,001h,0ffh,005h,00fh,001h,000h,004h,0f0h,001h,0ffh,005h,001h,000h,004h,0e0h	; b31c  ................
	defb 001h,0ffh,008h,0f0h,000h,000h,0ffh,0ffh,0ffh,0e0h,001h,000h,00ah,001h,001h,001h	; b32c  ................
	defb 007h,001h,001h,002h,003h,007h,01fh,07fh,0ffh,0ffh,01fh,001h,0ffh,00fh,001h,0ffh	; b33c  ................
	defb 007h,01fh,001h,0ffh,008h,007h,001h,001h,001h,001h,000h,006h,0ffh,0ffh,07fh,01fh	; b34c  ................
	defb 007h,003h,001h,001h,002h,080h,080h,0c0h,0e0h,0f8h,0feh,0ffh,0ffh,001h,000h,006h	; b35c  ................
	defb 080h,0e0h,001h,0ffh,008h,0f8h,001h,0ffh,016h,0f8h,0ffh,0ffh,0feh,0f8h,0e0h,0c0h	; b36c  ................
	defb 080h,080h,0e0h,080h,001h,000h,00bh,0e0h,0ffh,0ffh,001h,000h,007h,0ffh,0ffh,0ffh	; b37c  ................
	defb 0e0h,001h,000h,005h,0ffh,001h,000h,00eh,0ffh,001h,000h,005h,007h,0ffh,0ffh,0ffh	; b38c  ................
	defb 001h,000h,007h,0ffh,0ffh,007h,001h,000h,005h,001h,0e0h,010h,001h,000h,006h,001h	; b39c  ................
	defb 0ffh,012h,001h,000h,000h	; b3ac

; ----------------------------------------------------------------------
; DATOS titulo_mapa_rle: Sus casillas, ocho filas de 27, comprimidas
;   0xb3b1..0xb424  (115 bytes)
DATA_titulo_mapa_rle:
	defb 001h,053h,01bh,001h,0ffh,01fh,038h,039h,000h,001h,001h,001h,004h,005h,0ffh,010h	; b3b1  .S....89........
	defb 011h,014h,015h,0ffh,020h,021h,024h,025h,050h,040h,041h,001h,0ffh,004h,04ch,04dh	; b3c1  .... !$%P@A...LM
	defb 030h,031h,03ah,03bh,002h,003h,006h,007h,0ffh,012h,013h,016h,017h,0ffh,022h,023h	; b3d1  01:;.........."#
	defb 026h,027h,050h,042h,043h,034h,035h,048h,049h,04eh,04fh,032h,033h,03ch,03dh,008h	; b3e1  &'PBC45HINO23<=.
	defb 009h,00ch,00dh,0ffh,018h,019h,01ch,01dh,0ffh,028h,029h,02ch,02dh,050h,044h,045h	; b3f1  .........(),-PDE
	defb 036h,037h,04ah,04bh,001h,0ffh,004h,03eh,03fh,00ah,00bh,00eh,00fh,052h,01ah,01bh	; b401  67JK...>?....R..
	defb 01eh,01fh,052h,02ah,02bh,02eh,02fh,051h,046h,047h,001h,0ffh,01fh,001h,054h,01bh	; b411  ..R*+./QFG....T.
	defb 001h,000h,000h	; b421

; ----------------------------------------------------------------------
; DATOS titulo_colores_rle: Sus colores, comprimidos
;   0xb424..0xb505  (225 bytes)
DATA_titulo_colores_rle:
	defb 001h,0f0h,056h,0f8h,0f8h,001h,0f0h,006h,0f8h,0f8h,001h,0f0h,016h,0f8h,0f8h,001h	; b424  ..V.............
	defb 0f0h,006h,0f8h,0f8h,001h,0f0h,056h,0f8h,0f8h,001h,0f0h,006h,0f8h,0f8h,001h,0f0h	; b434  ......V.........
	defb 016h,0f8h,0f8h,001h,0f0h,006h,0f8h,0f8h,001h,0f0h,056h,0f8h,0f8h,001h,0f0h,006h	; b444  ..........V.....
	defb 0f8h,0f8h,001h,0f0h,016h,0f8h,0f8h,001h,0f0h,006h,0f8h,0f8h,001h,030h,006h,080h	; b454  .............0..
	defb 080h,001h,030h,006h,080h,080h,080h,080h,001h,030h,006h,080h,080h,001h,030h,006h	; b464  ..0......0....0.
	defb 001h,030h,006h,080h,080h,001h,030h,006h,080h,080h,080h,080h,001h,030h,006h,080h	; b474  .0....0......0..
	defb 080h,001h,030h,006h,001h,030h,010h,001h,030h,005h,080h,080h,080h,001h,030h,004h	; b484  ..0..0..0.....0.
	defb 001h,080h,004h,001h,080h,003h,001h,030h,005h,001h,080h,004h,001h,030h,004h,001h	; b494  .......0.....0..
	defb 030h,020h,001h,030h,004h,001h,080h,004h,001h,030h,005h,001h,080h,003h,001h,080h	; b4a4  0 .0.....0......
	defb 004h,001h,030h,004h,001h,080h,003h,001h,030h,005h,001h,030h,016h,001h,080h,002h	; b4b4  ..0.....0..0....
	defb 001h,030h,006h,001h,080h,002h,080h,080h,001h,030h,006h,080h,080h,001h,030h,006h	; b4c4  .0.......0....0.
	defb 001h,030h,006h,080h,080h,001h,030h,006h,080h,080h,080h,080h,001h,030h,006h,080h	; b4d4  .0....0......0..
	defb 080h,001h,030h,006h,001h,0f0h,00eh,0f8h,0f8h,001h,0f0h,006h,080h,080h,050h,070h	; b4e4  ..0...........Pp
	defb 080h,080h,090h,090h,0a0h,0a0h,0a0h,0a0h,090h,090h,080h,080h,070h,050h,001h,000h	; b4f4  ............pP..
	defb 000h	; b504

; ----------------------------------------------------------------------
; DATOS fase_1: La fase 1: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xb505..0xb711  (524 bytes)

; ----------------------------------------------------------------------
; ===== LOS GUIONES DE LAS SEIS FASES =====
; ----------------------------------------------------------------------
DATA_fase_1:
	defb 0feh,005h,009h,0feh,005h,006h,003h,001h,032h,0f6h,0feh,005h,006h,003h,002h,050h	; b505  ........2......P
	defb 000h,0feh,005h,006h,003h,002h,064h,00ah,0feh,005h,006h,003h,002h,078h,000h,0feh	; b515  ......d......x..
	defb 005h,006h,002h,007h,000h,000h,0feh,005h,006h,003h,002h,032h,00ah,0feh,005h,006h	; b525  ...........2....
	defb 003h,003h,078h,0f6h,0feh,005h,006h,003h,003h,064h,000h,0feh,005h,006h,002h,007h	; b535  ..x......d......
	defb 000h,000h,0feh,005h,006h,003h,003h,078h,00ah,0feh,005h,007h,003h,003h,08ch,0f6h	; b545  .......x........
	defb 0feh,005h,007h,003h,003h,082h,000h,0feh,005h,006h,002h,007h,000h,000h,0feh,005h	; b555  ................
	defb 007h,003h,003h,096h,0f6h,0feh,005h,007h,003h,003h,064h,00ah,0feh,005h,006h,002h	; b565  ..........d.....
	defb 007h,000h,000h,0feh,005h,006h,003h,002h,050h,000h,0feh,005h,006h,003h,002h,064h	; b575  ........P......d
	defb 00ah,0feh,005h,006h,003h,002h,032h,000h,0feh,005h,006h,002h,007h,000h,000h,0feh	; b585  ......2.........
	defb 005h,006h,003h,002h,078h,0f6h,0feh,005h,006h,003h,003h,046h,000h,0feh,005h,006h	; b595  ....x......F....
	defb 002h,007h,000h,000h,0feh,005h,006h,003h,003h,064h,0f6h,0feh,005h,006h,002h,007h	; b5a5  .........d......
	defb 000h,000h,0feh,010h,007h,003h,003h,078h,000h,0feh,010h,007h,003h,003h,08ch,00ah	; b5b5  .......x........
	defb 0feh,010h,007h,003h,003h,082h,00ah,0feh,010h,007h,003h,003h,096h,000h,0feh,010h	; b5c5  ................
	defb 007h,002h,007h,000h,000h,0feh,010h,007h,003h,003h,064h,0f6h,0feh,010h,007h,002h	; b5d5  ..........d.....
	defb 007h,000h,000h,0feh,010h,007h,002h,007h,000h,000h,0feh,010h,007h,002h,007h,000h	; b5e5  ................
	defb 000h,0feh,010h,007h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h,002h,007h	; b5f5  ................
	defb 000h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,008h,028h,00ah	; b605  ..............(.
	defb 0feh,010h,008h,003h,008h,064h,0f6h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h	; b615  .....d..........
	defb 008h,003h,008h,03ch,000h,0feh,010h,008h,003h,008h,046h,00ah,0feh,010h,008h,002h	; b625  ...<......F.....
	defb 007h,000h,000h,0feh,010h,008h,003h,009h,082h,000h,0feh,010h,008h,003h,009h,078h	; b635  ...............x
	defb 0f6h,0feh,010h,008h,003h,009h,064h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh	; b645  ......d.........
	defb 010h,008h,003h,009h,032h,000h,0feh,010h,008h,003h,004h,046h,000h,0feh,010h,008h	; b655  ....2......F....
	defb 003h,004h,050h,00ah,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,004h	; b665  ..P.............
	defb 078h,0f6h,0feh,010h,008h,003h,004h,05ah,000h,0feh,010h,008h,002h,007h,000h,000h	; b675  x......Z........
	defb 0feh,010h,008h,003h,005h,08ch,00ah,0feh,010h,008h,003h,005h,032h,000h,0feh,010h	; b685  ............2...
	defb 008h,002h,007h,000h,000h,0feh,010h,008h,003h,005h,064h,0f6h,0feh,010h,008h,002h	; b695  ..........d.....
	defb 007h,000h,000h,0feh,010h,008h,003h,005h,078h,000h,0feh,010h,008h,002h,007h,000h	; b6a5  ........x.......
	defb 000h,0feh,010h,008h,003h,005h,050h,000h,0feh,010h,008h,003h,002h,03ch,000h,0feh	; b6b5  ......P......<..
	defb 010h,008h,003h,002h,064h,000h,0feh,010h,008h,003h,002h,078h,0f6h,0feh,010h,008h	; b6c5  ....d......x....
	defb 002h,007h,000h,000h,0feh,010h,008h,003h,003h,08ch,00ah,0feh,010h,008h,003h,003h	; b6d5  ................
	defb 05ah,000h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,003h,046h,000h	; b6e5  Z.............F.
	defb 0feh,010h,008h,003h,008h,03ch,000h,0feh,010h,008h,003h,008h,08ch,0f6h,0feh,010h	; b6f5  .....<..........
	defb 008h,003h,001h,064h,00ah,0feh,01bh,009h,0feh,01bh,009h,000h	; b705  ...d........

; ----------------------------------------------------------------------
; DATOS fase_2: La fase 2: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xb711..0xb946  (565 bytes)
DATA_fase_2:
	defb 0feh,005h,009h,001h,001h,000h,000h,0feh,005h,009h,003h,001h,050h,01eh,0feh,005h	; b711  ............P...
	defb 009h,003h,001h,032h,0e2h,0feh,005h,009h,003h,001h,078h,0f6h,0feh,005h,006h,003h	; b721  ...2......x.....
	defb 001h,032h,000h,0feh,005h,006h,003h,001h,064h,0ceh,0feh,005h,006h,002h,007h,000h	; b731  .2......d.......
	defb 000h,0feh,005h,006h,001h,001h,000h,000h,0feh,005h,006h,001h,001h,00ah,000h,0feh	; b741  ................
	defb 010h,006h,003h,00dh,050h,000h,0feh,005h,006h,002h,007h,000h,000h,0feh,010h,006h	; b751  ....P...........
	defb 003h,00dh,064h,000h,0feh,010h,006h,003h,00dh,032h,000h,0feh,010h,006h,003h,00dh	; b761  ..d......2......
	defb 032h,0ceh,0feh,005h,006h,002h,007h,000h,000h,0feh,010h,006h,003h,00dh,046h,000h	; b771  2.............F.
	defb 0feh,010h,006h,003h,00dh,064h,0d8h,0feh,005h,006h,002h,007h,000h,000h,0feh,010h	; b781  .....d..........
	defb 007h,003h,00dh,078h,000h,0feh,005h,007h,002h,007h,000h,000h,0feh,010h,007h,003h	; b791  ...x............
	defb 00dh,08ch,0e2h,0feh,010h,007h,003h,00dh,082h,000h,0feh,005h,007h,002h,007h,000h	; b7a1  ................
	defb 000h,0feh,010h,007h,003h,00dh,096h,0ceh,0feh,010h,007h,003h,00dh,064h,000h,0feh	; b7b1  .............d..
	defb 005h,007h,002h,007h,000h,000h,0feh,010h,007h,002h,007h,000h,000h,0feh,010h,007h	; b7c1  ................
	defb 002h,007h,000h,000h,0feh,005h,007h,002h,007h,000h,000h,0feh,010h,007h,0feh,010h	; b7d1  ................
	defb 008h,002h,007h,000h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh,005h,008h,002h	; b7e1  ................
	defb 007h,000h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh,005h,008h,002h,007h,000h	; b7f1  ................
	defb 000h,0feh,010h,008h,003h,00fh,064h,014h,0feh,005h,008h,002h,007h,000h,000h,0feh	; b801  ......d.........
	defb 010h,008h,003h,00fh,078h,0ech,0feh,010h,008h,003h,00fh,082h,000h,0feh,005h,008h	; b811  ....x...........
	defb 002h,007h,000h,000h,0feh,010h,008h,003h,00fh,08ch,01eh,0feh,010h,008h,003h,00bh	; b821  ................
	defb 082h,000h,0feh,010h,008h,003h,00bh,078h,000h,0feh,005h,008h,002h,007h,000h,000h	; b831  .......x........
	defb 0feh,010h,008h,003h,00bh,064h,000h,0feh,010h,008h,003h,00bh,032h,000h,0feh,010h	; b841  .....d......2...
	defb 008h,003h,00fh,096h,000h,0feh,005h,008h,002h,007h,000h,000h,0feh,010h,008h,003h	; b851  ................
	defb 00fh,08ch,014h,0feh,010h,008h,003h,00fh,082h,0ech,0feh,005h,008h,002h,007h,000h	; b861  ................
	defb 000h,0feh,010h,008h,003h,00fh,078h,01eh,0feh,010h,008h,003h,00fh,06eh,0e2h,0feh	; b871  ......x......n..
	defb 005h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,00fh,032h,000h,0feh,010h,008h	; b881  ...........2....
	defb 003h,002h,064h,000h,0feh,010h,008h,003h,003h,078h,000h,0feh,005h,008h,002h,007h	; b891  ..d......x......
	defb 000h,000h,0feh,010h,008h,003h,002h,050h,000h,0feh,010h,008h,003h,003h,05ah,000h	; b8a1  .......P......Z.
	defb 0feh,010h,008h,003h,002h,064h,000h,0feh,005h,008h,002h,007h,000h,000h,0feh,010h	; b8b1  .....d..........
	defb 008h,003h,003h,050h,000h,0feh,010h,008h,003h,003h,08ch,000h,0feh,005h,008h,002h	; b8c1  ...P............
	defb 007h,000h,000h,0feh,010h,008h,003h,002h,05ah,000h,0feh,010h,008h,003h,003h,046h	; b8d1  ........Z......F
	defb 0f6h,0feh,005h,008h,002h,007h,000h,000h,0feh,005h,008h,003h,00dh,032h,0ech,0feh	; b8e1  .............2..
	defb 005h,006h,003h,00dh,046h,0e2h,0feh,005h,006h,002h,007h,000h,000h,0feh,005h,006h	; b8f1  ....F...........
	defb 003h,00dh,064h,0d8h,0feh,005h,006h,0feh,005h,007h,003h,00dh,078h,0ceh,0feh,005h	; b901  ..d.........x...
	defb 007h,003h,00dh,08ch,0c4h,0feh,005h,007h,003h,00dh,082h,0ceh,0feh,005h,007h,002h	; b911  ................
	defb 007h,000h,000h,0feh,005h,007h,003h,00dh,096h,0d8h,0feh,005h,007h,003h,00dh,064h	; b921  ...............d
	defb 0e2h,0feh,005h,008h,003h,003h,08ch,000h,0feh,010h,008h,001h,001h,000h,000h,0feh	; b931  ................
	defb 018h,009h,0ffh,000h,000h	; b941

; ----------------------------------------------------------------------
; DATOS fase_3: La fase 3: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xb946..0xbb25  (479 bytes)
DATA_fase_3:
	defb 0feh,005h,009h,0feh,010h,006h,001h,001h,064h,0e2h,0feh,010h,006h,001h,001h,032h	; b946  ........d......2
	defb 0ech,0feh,010h,006h,001h,001h,050h,014h,0feh,010h,006h,001h,001h,082h,00ah,0feh	; b956  ......P.........
	defb 010h,006h,001h,001h,050h,0ech,0feh,010h,006h,001h,001h,078h,00ah,0feh,010h,006h	; b966  ....P......x....
	defb 001h,001h,05ah,01eh,0feh,005h,006h,002h,011h,000h,000h,0feh,010h,006h,003h,010h	; b976  ..Z.............
	defb 050h,000h,0feh,010h,006h,003h,010h,064h,0f6h,0feh,010h,006h,003h,010h,032h,000h	; b986  P......d......2.
	defb 0feh,005h,006h,002h,011h,000h,000h,0feh,010h,006h,003h,010h,078h,0ech,0feh,010h	; b996  ............x...
	defb 006h,003h,010h,046h,000h,0feh,005h,006h,002h,011h,000h,000h,0feh,010h,006h,003h	; b9a6  ...F............
	defb 010h,064h,000h,0feh,010h,007h,003h,012h,078h,01eh,0feh,010h,007h,003h,012h,08ch	; b9b6  .d......x.......
	defb 000h,0feh,010h,007h,003h,012h,082h,0e2h,0feh,005h,007h,002h,011h,000h,000h,0feh	; b9c6  ................
	defb 010h,007h,003h,012h,096h,00ah,0feh,010h,007h,003h,012h,064h,0f6h,0feh,005h,007h	; b9d6  ...........d....
	defb 002h,011h,000h,000h,0feh,005h,007h,002h,011h,000h,000h,0feh,005h,007h,002h,011h	; b9e6  ................
	defb 000h,000h,0feh,005h,007h,002h,011h,000h,000h,0feh,005h,008h,002h,011h,000h,000h	; b9f6  ................
	defb 0feh,005h,008h,002h,011h,000h,000h,0feh,005h,008h,002h,011h,000h,000h,0feh,005h	; ba06  ................
	defb 008h,002h,011h,000h,000h,0feh,010h,008h,001h,009h,032h,014h,0feh,010h,008h,001h	; ba16  ..........2.....
	defb 009h,064h,00ah,0feh,010h,008h,001h,009h,078h,0f6h,0feh,005h,008h,002h,011h,000h	; ba26  .d......x.......
	defb 000h,0feh,010h,008h,003h,00fh,03ch,0ech,0feh,005h,008h,002h,011h,000h,000h,0feh	; ba36  ......<.........
	defb 010h,008h,003h,00fh,082h,000h,0feh,010h,008h,003h,00fh,078h,0ech,0feh,005h,008h	; ba46  ...........x....
	defb 002h,011h,000h,000h,0feh,010h,008h,003h,00fh,064h,00ah,0feh,010h,008h,003h,00fh	; ba56  .........d......
	defb 032h,000h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,00dh,046h,000h	; ba66  2.............F.
	defb 0feh,010h,008h,003h,00dh,078h,00ah,0feh,005h,008h,002h,011h,000h,000h,0feh,010h	; ba76  .....x..........
	defb 008h,003h,00dh,05ah,000h,0feh,010h,008h,003h,00dh,05ah,01eh,0feh,005h,008h,002h	; ba86  ...Z......Z.....
	defb 011h,000h,000h,0feh,010h,008h,003h,00dh,08ch,000h,0feh,010h,008h,003h,00bh,050h	; ba96  ...............P
	defb 0ech,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,00bh,064h,014h,0feh	; baa6  .............d..
	defb 010h,008h,003h,00bh,078h,0f6h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h	; bab6  ....x...........
	defb 003h,00bh,050h,0e2h,0feh,010h,008h,003h,002h,03ch,014h,0feh,005h,008h,002h,011h	; bac6  ..P......<......
	defb 000h,000h,0feh,010h,008h,003h,003h,064h,01eh,0feh,010h,008h,003h,002h,050h,000h	; bad6  .......d......P.
	defb 0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,003h,08ch,0ech,0feh,010h	; bae6  ................
	defb 008h,003h,002h,05ah,0f6h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h	; baf6  ...Z............
	defb 003h,046h,000h,0feh,010h,008h,003h,002h,03ch,014h,0feh,010h,008h,003h,003h,08ch	; bb06  .F......<.......
	defb 0ech,0feh,010h,008h,001h,001h,050h,0ech,0feh,018h,009h,0feh,018h,009h,000h	; bb16  ......P........

; ----------------------------------------------------------------------
; DATOS fase_4: La fase 4: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xbb25..0xbd00  (475 bytes)
DATA_fase_4:
	defb 0feh,003h,006h,003h,002h,064h,014h,0feh,003h,006h,003h,003h,078h,014h,0feh,003h	; bb25  .....d......x...
	defb 006h,003h,002h,050h,0ech,0feh,003h,006h,003h,003h,08ch,00ah,0feh,003h,006h,003h	; bb35  ...P............
	defb 002h,032h,0ech,0feh,003h,006h,003h,003h,032h,0e2h,0feh,003h,006h,003h,002h,05ah	; bb45  .2......2......Z
	defb 01eh,0feh,003h,006h,003h,003h,096h,000h,0feh,003h,006h,003h,002h,05ah,00ah,0feh	; bb55  .............Z..
	defb 003h,006h,003h,003h,082h,014h,0feh,005h,006h,002h,011h,000h,000h,0feh,010h,006h	; bb65  ................
	defb 003h,002h,064h,0ech,0feh,010h,006h,003h,002h,032h,000h,0feh,010h,006h,003h,002h	; bb75  ..d......2......
	defb 064h,01eh,0feh,005h,006h,002h,011h,000h,000h,0feh,010h,006h,003h,003h,046h,0ech	; bb85  d.............F.
	defb 0feh,010h,006h,003h,003h,064h,014h,0feh,005h,006h,002h,011h,000h,000h,0feh,010h	; bb95  .....d..........
	defb 006h,003h,003h,078h,014h,0feh,010h,007h,003h,003h,08ch,0f6h,0feh,010h,007h,003h	; bba5  ...x............
	defb 003h,082h,00ah,0feh,005h,007h,002h,011h,000h,000h,0feh,010h,007h,003h,003h,096h	; bbb5  ................
	defb 014h,0feh,010h,007h,003h,003h,064h,0f6h,0feh,010h,007h,002h,007h,000h,000h,0feh	; bbc5  ......d.........
	defb 010h,007h,002h,007h,000h,000h,0feh,005h,007h,002h,011h,000h,000h,0feh,005h,007h	; bbd5  ................
	defb 002h,007h,000h,000h,0feh,005h,008h,002h,007h,000h,000h,0feh,005h,008h,002h,011h	; bbe5  ................
	defb 000h,000h,0feh,005h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,008h,028h,000h	; bbf5  ..............(.
	defb 0feh,010h,008h,003h,008h,032h,0ech,0feh,005h,008h,002h,011h,000h,000h,0feh,010h	; bc05  .....2..........
	defb 008h,003h,008h,03ch,00ah,0feh,010h,008h,003h,008h,078h,000h,0feh,005h,008h,002h	; bc15  ...<......x.....
	defb 011h,000h,000h,0feh,010h,008h,003h,009h,082h,0f6h,0feh,010h,008h,003h,009h,078h	; bc25  ...............x
	defb 000h,0feh,010h,008h,003h,009h,064h,014h,0feh,010h,008h,003h,009h,032h,0ech,0feh	; bc35  ......d......2..
	defb 010h,008h,003h,004h,046h,0f6h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h	; bc45  ....F...........
	defb 003h,004h,050h,000h,0feh,010h,008h,003h,004h,05ah,00ah,0feh,005h,008h,002h,011h	; bc55  ..P......Z......
	defb 000h,000h,0feh,010h,008h,003h,004h,05ah,00ah,0feh,005h,008h,002h,011h,000h,000h	; bc65  .......Z........
	defb 0feh,010h,008h,003h,005h,08ch,014h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h	; bc75  ................
	defb 008h,003h,005h,032h,0ech,0feh,010h,008h,003h,005h,064h,0e2h,0feh,005h,008h,002h	; bc85  ...2......d.....
	defb 011h,000h,000h,0feh,010h,008h,003h,005h,078h,00ah,0feh,010h,008h,003h,005h,050h	; bc95  ........x......P
	defb 000h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,002h,03ch,000h,0feh	; bca5  .............<..
	defb 010h,008h,003h,002h,064h,000h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h,008h	; bcb5  ....d...........
	defb 003h,002h,050h,0f6h,0feh,010h,008h,003h,003h,08ch,000h,0feh,005h,008h,002h,011h	; bcc5  ..P.............
	defb 000h,000h,0feh,010h,008h,003h,003h,05ah,014h,0feh,010h,008h,003h,003h,046h,01eh	; bcd5  .......Z......F.
	defb 0feh,010h,008h,003h,008h,03ch,0ech,0feh,010h,008h,003h,008h,08ch,000h,0feh,010h	; bce5  .....<..........
	defb 008h,003h,001h,064h,0f6h,0feh,01bh,009h,0ffh,001h,000h	; bcf5  ...d.......

; ----------------------------------------------------------------------
; DATOS fase_5: La fase 5: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xbd00..0xbf28  (552 bytes)
DATA_fase_5:
	defb 0feh,005h,009h,0feh,010h,006h,003h,001h,032h,014h,0feh,005h,006h,003h,002h,050h	; bd00  ........2......P
	defb 0ech,0feh,005h,006h,003h,002h,064h,000h,0feh,005h,006h,003h,019h,064h,0e2h,0feh	; bd10  ......d......d..
	defb 005h,006h,003h,002h,032h,00ah,0feh,005h,006h,002h,011h,000h,000h,0feh,005h,006h	; bd20  ....2...........
	defb 003h,002h,032h,014h,0feh,005h,006h,003h,019h,064h,01eh,0feh,005h,006h,002h,011h	; bd30  ..2......d......
	defb 000h,000h,0feh,005h,006h,003h,003h,046h,00ah,0feh,005h,006h,003h,003h,064h,0ech	; bd40  .......F......d.
	defb 0feh,005h,006h,002h,011h,000h,000h,0feh,005h,006h,003h,019h,064h,0f6h,0feh,005h	; bd50  ............d...
	defb 006h,0feh,005h,007h,003h,003h,078h,014h,0feh,005h,007h,003h,003h,08ch,000h,0feh	; bd60  ......x.........
	defb 005h,006h,003h,019h,064h,0e2h,0feh,005h,006h,002h,011h,000h,000h,0feh,005h,007h	; bd70  ....d...........
	defb 003h,003h,082h,000h,0feh,005h,007h,003h,019h,050h,01eh,0feh,005h,006h,002h,007h	; bd80  .........P......
	defb 000h,000h,0feh,005h,007h,003h,003h,096h,0ech,0feh,005h,007h,003h,003h,064h,000h	; bd90  ..............d.
	defb 0feh,005h,007h,003h,019h,08ch,028h,0feh,005h,007h,002h,007h,000h,000h,0feh,005h	; bda0  ......(.........
	defb 007h,002h,007h,000h,000h,0feh,005h,007h,003h,019h,0b4h,0ech,0feh,005h,007h,002h	; bdb0  ................
	defb 011h,000h,000h,0feh,005h,007h,002h,007h,000h,000h,0feh,005h,008h,002h,007h,000h	; bdc0  ................
	defb 000h,0feh,005h,008h,002h,007h,000h,000h,0feh,005h,007h,002h,011h,000h,000h,0feh	; bdd0  ................
	defb 005h,008h,003h,008h,028h,014h,0feh,005h,007h,002h,011h,000h,000h,0feh,005h,008h	; bde0  ....(...........
	defb 003h,019h,078h,0e2h,0feh,005h,007h,002h,007h,000h,000h,0feh,010h,008h,003h,008h	; bdf0  ..x.............
	defb 032h,01eh,0feh,010h,008h,003h,008h,03ch,0ech,0feh,010h,008h,003h,008h,046h,0f6h	; be00  2......<......F.
	defb 0feh,005h,007h,002h,011h,000h,000h,0feh,005h,008h,003h,019h,082h,028h,0feh,005h	; be10  .............(..
	defb 008h,002h,011h,000h,000h,0feh,010h,008h,003h,009h,082h,0ech,0feh,005h,008h,002h	; be20  ................
	defb 007h,000h,000h,0feh,010h,008h,003h,009h,078h,014h,0feh,010h,008h,003h,009h,064h	; be30  ........x......d
	defb 01eh,0feh,005h,008h,003h,01ah,08ch,00ah,0feh,010h,008h,003h,009h,032h,000h,0feh	; be40  .............2..
	defb 005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,004h,046h,0ech,0feh,005h,008h	; be50  ...........F....
	defb 003h,01ah,064h,0f6h,0feh,010h,008h,003h,004h,050h,0e2h,0feh,010h,008h,003h,004h	; be60  ..d......P......
	defb 05ah,00ah,0feh,005h,008h,002h,007h,000h,000h,0feh,010h,008h,003h,004h,05ah,014h	; be70  Z.............Z.
	defb 0feh,010h,008h,003h,005h,08ch,000h,0feh,005h,008h,003h,01ah,046h,01eh,0feh,005h	; be80  ............F...
	defb 008h,002h,007h,000h,000h,0feh,010h,008h,003h,005h,032h,0e2h,0feh,010h,008h,003h	; be90  ..........2.....
	defb 005h,064h,0ech,0feh,010h,008h,003h,005h,078h,000h,0feh,005h,008h,002h,011h,000h	; bea0  .d......x.......
	defb 000h,0feh,005h,008h,003h,01ah,032h,0ech,0feh,010h,008h,003h,005h,050h,00ah,0feh	; beb0  ......2......P..
	defb 005h,008h,002h,011h,000h,000h,0feh,010h,008h,003h,002h,03ch,000h,0feh,010h,008h	; bec0  ...........<....
	defb 003h,002h,064h,00ah,0feh,005h,008h,002h,007h,000h,000h,0feh,005h,008h,003h,01ah	; bed0  ..d.............
	defb 046h,028h,0feh,010h,008h,003h,002h,050h,0ech,0feh,010h,008h,003h,003h,08ch,000h	; bee0  F(.....P........
	defb 0feh,010h,008h,003h,003h,05ah,0f6h,0feh,005h,008h,002h,011h,000h,000h,0feh,010h	; bef0  .....Z..........
	defb 008h,003h,003h,046h,01eh,0feh,005h,008h,003h,01ah,078h,0e2h,0feh,010h,008h,003h	; bf00  ...F......x.....
	defb 008h,03ch,000h,0feh,010h,008h,003h,008h,08ch,000h,0feh,010h,008h,003h,001h,064h	; bf10  .<.............d
	defb 0ech,0feh,018h,009h,0feh,018h,009h,000h	; bf20  ........

; ----------------------------------------------------------------------
; DATOS fase_6: La fase 6: 1-4 y tres bytes, un enemigo (tipo, altura y lado);
;   0xFE n v, el horizonte; 0xFF y el jefe; 0 el final
;   0xbf28..0xc12c  (516 bytes)
DATA_fase_6:
	defb 0feh,005h,009h,0feh,010h,006h,003h,001h,032h,0ech,0feh,010h,006h,003h,001h,050h	; bf28  ........2......P
	defb 00ah,0feh,010h,006h,003h,002h,064h,0e2h,0feh,010h,006h,002h,011h,000h,000h,0feh	; bf38  ......d.........
	defb 010h,006h,003h,002h,032h,0ech,0feh,010h,006h,003h,002h,032h,014h,0feh,010h,006h	; bf48  ....2......2....
	defb 003h,003h,046h,0f6h,0feh,010h,006h,002h,011h,000h,000h,0feh,010h,006h,003h,01ah	; bf58  ..F.............
	defb 064h,00ah,0feh,010h,006h,002h,011h,000h,000h,0feh,010h,006h,003h,003h,078h,000h	; bf68  d.............x.
	defb 0feh,010h,007h,002h,011h,000h,000h,0feh,010h,006h,003h,01ah,08ch,014h,0feh,010h	; bf78  ................
	defb 007h,003h,003h,082h,0ech,0feh,010h,007h,002h,011h,000h,000h,0feh,010h,006h,003h	; bf88  ................
	defb 003h,096h,00ah,0feh,010h,007h,003h,003h,064h,01eh,0feh,005h,007h,002h,007h,000h	; bf98  ........d.......
	defb 000h,0feh,005h,007h,002h,011h,000h,000h,0feh,005h,006h,002h,007h,000h,000h,0feh	; bfa8  ................
	defb 010h,007h,002h,007h,000h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h	; bfb8  ................
	defb 002h,007h,000h,000h,0feh,010h,008h,003h,01ah,028h,0ech,0feh,010h,006h,003h,01ah	; bfc8  .........(......
	defb 08ch,014h,0feh,010h,007h,003h,003h,082h,000h,0feh,005h,007h,002h,011h,000h,000h	; bfd8  ................
	defb 0feh,010h,007h,002h,011h,000h,000h,0feh,010h,006h,003h,003h,096h,0ech,0feh,010h	; bfe8  ................
	defb 007h,003h,003h,064h,014h,0feh,010h,007h,002h,007h,000h,000h,0feh,005h,007h,002h	; bff8  ...d............
	defb 011h,000h,000h,0feh,005h,006h,002h,007h,000h,000h,0feh,005h,007h,002h,007h,000h	; c008  ................
	defb 000h,0feh,010h,008h,002h,007h,000h,000h,0feh,010h,008h,002h,007h,000h,000h,0feh	; c018  ................
	defb 005h,008h,003h,01ah,028h,000h,0feh,005h,008h,003h,008h,032h,014h,0feh,005h,007h	; c028  ....(......2....
	defb 002h,007h,000h,000h,0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h,019h	; c038  ................
	defb 03ch,01eh,0feh,010h,008h,003h,008h,046h,0ech,0feh,010h,008h,003h,009h,082h,0e2h	; c048  <......F........
	defb 0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h,009h,078h,014h,0feh,010h	; c058  ............x...
	defb 008h,003h,009h,064h,000h,0feh,010h,008h,003h,009h,032h,00ah,0feh,010h,008h,003h	; c068  ...d......2.....
	defb 00bh,046h,0ech,0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h,00bh,050h	; c078  .F.............P
	defb 0f6h,0feh,010h,008h,003h,00bh,05ah,014h,0feh,010h,008h,003h,019h,05ah,000h,0feh	; c088  ......Z......Z..
	defb 010h,008h,003h,00dh,08ch,0ech,0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h	; c098  ................
	defb 003h,00dh,032h,0f6h,0feh,010h,008h,003h,00dh,064h,00ah,0feh,010h,008h,003h,00dh	; c0a8  ..2......d......
	defb 078h,0f6h,0feh,005h,007h,002h,011h,000h,000h,0feh,010h,008h,003h,00fh,050h,0ech	; c0b8  x.............P.
	defb 0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h,00fh,03ch,0ech,0feh,010h	; c0c8  ............<...
	defb 008h,003h,00fh,064h,000h,0feh,010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h	; c0d8  ...d............
	defb 019h,050h,00ah,0feh,010h,008h,003h,00fh,08ch,014h,0feh,010h,008h,002h,011h,000h	; c0e8  .P..............
	defb 000h,0feh,010h,006h,003h,01bh,05ah,0e2h,0feh,010h,008h,003h,010h,046h,014h,0feh	; c0f8  ......Z......F..
	defb 010h,008h,002h,011h,000h,000h,0feh,010h,006h,003h,010h,03ch,0ech,0feh,010h,008h	; c108  ...........<....
	defb 003h,012h,08ch,014h,0feh,010h,008h,003h,01bh,064h,000h,0feh,018h,009h,0ffh,002h	; c118  .........d......
	defb 0feh,018h,009h,000h	; c128

; ----------------------------------------------------------------------
; DATOS resto_pc: Restos: codigo de un programa de PC para MS-DOS (8086), que
;   quedo en los sectores del disco. Se carga con el juego y nadie lo usa
;   0xc12c..0xc800  (1748 bytes)
DATA_resto_pc:
	defb 02bh,004h,0b0h,03fh,0bfh,05dh,000h,0b9h,00bh,000h,0f3h,0aah,0a1h,0d8h,03fh,0a3h	; c12c  +..?.]........?.
	defb 00ch,041h,0c7h,006h,0d8h,03fh,000h,000h,0c6h,006h,014h,041h,017h,0a8h,001h,0b0h	; c13c  .A...?.....A....
	defb 001h,074h,002h,0b0h,005h,0a2h,0e8h,03fh,0a2h,0e7h,03fh,0c7h,006h,0e9h,03fh,000h	; c14c  .t.....?..?...?.
	defb 000h,0bah,0bah,040h,0b4h,01ah,0cdh,021h,08ah,016h,05ch,000h,0e8h,059h,009h,05bh	; c15c  ...@...!..\..Y.[
	defb 083h,0fbh,0ffh,074h,015h,08bh,017h,0b4h,04eh,0cdh,021h,072h,010h,0f6h,006h,0cfh	; c16c  ...t....N.!r....
	defb 040h,040h,074h,009h,0c7h,006h,0d8h,03fh,0feh,0ffh,0e9h,09bh,000h,08bh,017h,0b4h	; c17c  @@t....?........
	defb 03bh,0cdh,021h,073h,0f5h,08bh,077h,003h,03bh,0d6h,074h,069h,032h,0c9h,086h,00ch	; c18c  ;.!s..w.;.ti2...
	defb 0b4h,03bh,0cdh,021h,086h,00ch,073h,05dh,08ah,044h,0ffh,0e8h,0e0h,009h,075h,034h	; c19c  .;.!..s].D....u4
	defb 056h,051h,08bh,0ceh,049h,08bh,0f2h,03bh,0d1h,073h,013h,0ach,0e8h,0cdh,007h,074h	; c1ac  VQ..I..;.s.....t
	defb 009h,0ach,03bh,0f1h,072h,0f5h,059h,05eh,0ebh,00eh,03bh,0f1h,072h,0edh,059h,05eh	; c1bc  ..;.r.Y^..;.r.Y^
	defb 08ah,044h,0feh,0e8h,0b8h,009h,074h,01eh,086h,04ch,0ffh,0b4h,03bh,0cdh,021h,086h	; c1cc  .D....t..L..;.!.
	defb 04ch,0ffh,073h,021h,0b5h,03ah,03ah,06ch,0ffh,075h,00bh,08bh,00fh,087h,0ceh,02bh	; c1dc  L.s!.::l.u.....+
	defb 0ceh,083h,0f9h,002h,074h,00fh,0bah,0e6h,038h,0f6h,047h,002h,004h,075h,003h,0bah	; c1ec  ....t...8.G..u..
	defb 038h,035h,0e9h,08dh,00bh,081h,03ch,02eh,02eh,075h,00ch,080h,07ch,002h,000h,075h	; c1fc  85....<..u..|..u
	defb 006h,0ffh,006h,0d8h,03fh,0ebh,011h,0bfh,05ch,000h,0b8h,00eh,029h,0cdh,021h,080h	; c20c  ....?...\...).!.
	defb 03ch,000h,074h,004h,0ffh,00eh,0d8h,03fh,053h,0e8h,048h,004h,0bah,0bah,040h,089h	; c21c  <.t....?S.H...@.
	defb 016h,0c3h,041h,0bah,09ch,039h,0e8h,067h,024h,05bh,083h,0fbh,0ffh,074h,017h,083h	; c22c  ..A..9.g$[...t..
	defb 03eh,0d8h,03fh,000h,074h,010h,07ch,009h,0e8h,0d2h,007h,0bah,0e6h,038h,0e9h,041h	; c23c  >.?.t.|......8.A
	defb 00bh,0e8h,0c9h,007h,0ebh,0a9h,0c6h,006h,055h,000h,0ffh,0c6h,006h,05bh,000h,010h	; c24c  ........U....[..
	defb 0b4h,011h,0bah,055h,000h,0cdh,021h,050h,0e8h,0b2h,007h,058h,0feh,0c0h,075h,003h	; c25c  ...U..!P...X..u.
	defb 0e9h,0c0h,000h,0ffh,006h,0e9h,03fh,0beh,0c2h,040h,0e8h,000h,001h,0f6h,006h,00ch	; c26c  ......?..@......
	defb 041h,001h,074h,003h,0e9h,088h,000h,0f6h,006h,0cdh,040h,010h,074h,008h,0bah,05ah	; c27c  A.t.......@.t..Z
	defb 038h,0e8h,01ch,024h,0ebh,016h,08bh,016h,0deh,040h,089h,016h,0a8h,041h,08bh,016h	; c28c  8..$.....@...A..
	defb 0e0h,040h,089h,016h,0aah,041h,0bah,026h,034h,0e8h,004h,024h,0a1h,0dah,040h,00bh	; c29c  .@...A.&4..$..@.
	defb 0c0h,074h,05ch,0bfh,0ebh,03fh,050h,0b8h,020h,020h,0abh,058h,08bh,0d8h,025h,01fh	; c2ac  .t\..?P.  .X..%.
	defb 000h,08ah,0d0h,08bh,0c3h,0b1h,005h,0d3h,0e8h,024h,00fh,08ah,0f0h,08ah,0cfh,0d0h	; c2bc  .........$......
	defb 0e9h,032h,0edh,083h,0c1h,050h,080h,0f9h,064h,072h,003h,080h,0e9h,064h,0e8h,05eh	; c2cc  .2...P..dr...d.^
	defb 00fh,08bh,00eh,0d8h,040h,0e3h,018h,0b8h,020h,020h,0abh,0d1h,0e9h,0d1h,0e9h,0d1h	; c2dc  ....@...  ......
	defb 0e9h,0d0h,0e9h,0d0h,0e9h,08ah,01eh,0deh,04ah,080h,0cbh,080h,0e8h,0e2h,010h,033h	; c2ec  ........J......3
	defb 0c0h,0aah,0bah,0ebh,03fh,089h,016h,0ach,041h,0bah,02fh,034h,0e8h,0a1h,023h,0feh	; c2fc  ....?...A./4..#.
	defb 00eh,0e7h,03fh,075h,00eh,0a0h,0e8h,03fh,0a2h,0e7h,03fh,0e8h,0d0h,007h,0e8h,07fh	; c30c  ..?u...?..?.....
	defb 000h,0ebh,006h,0bah,035h,034h,0e8h,087h,023h,0b4h,012h,0bah,055h,000h,0cdh,021h	; c31c  ....54..#...U..!
	defb 0e9h,039h,0ffh,0f7h,006h,0e9h,03fh,0ffh,0ffh,075h,003h,0e9h,0c1h,0feh,0a0h,0e8h	; c32c  .9....?..u......
	defb 03fh,03ah,006h,0e7h,03fh,074h,003h,0e8h,0a4h,007h,0bah,094h,036h,08bh,036h,0e9h	; c33c  ?:..?t......6.6.
	defb 03fh,089h,036h,0b5h,041h,0e8h,058h,023h,0e8h,045h,000h,0b4h,036h,08ah,016h,05ch	; c34c  ?.6.A.X#.E..6..\
	defb 000h,0cdh,021h,03dh,0ffh,0ffh,075h,001h,0c3h,0f7h,0e1h,0f7h,0e3h,0a3h,0b7h,041h	; c35c  ..!=..u........A
	defb 089h,016h,0b9h,041h,0bah,0b5h,036h,0e8h,036h,023h,0ebh,024h,090h,0bfh,0ebh,03fh	; c36c  ...A..6.6#.$...?
	defb 0b9h,008h,000h,0f3h,0a4h,0b0h,020h,0aah,0b9h,003h,000h,0f3h,0a4h,033h,0c0h,0aah	; c37c  ...... ......3..
	defb 052h,0bah,0ebh,03fh,089h,016h,0ach,041h,0bah,02fh,034h,0e8h,012h,023h,05ah,0c3h	; c38c  R..?...A./4..#Z.
	defb 0feh,00eh,014h,041h,075h,00fh,0f6h,006h,00ch,041h,002h,074h,008h,0c6h,006h,014h	; c39c  ...Au....A.t....
	defb 041h,017h,0e8h,001h,000h,0c3h,0bah,023h,037h,0e8h,0f4h,022h,0e8h,0d4h,0f4h,0e8h	; c3ac  A......#7.."....
	defb 02ch,007h,0c3h,0bah,06dh,03bh,0beh,080h,000h,0ach,00ah,0c0h,074h,02dh,0e8h,02ah	; c3bc  ,...m;......t-.*
	defb 007h,03ch,00dh,074h,026h,052h,056h,0bah,038h,035h,0ach,0e8h,025h,007h,074h,004h	; c3cc  .<.t&RV.85..%.t.
	defb 03ch,00dh,075h,0f6h,03ch,020h,07fh,013h,05eh,05ah,056h,0e8h,0b1h,007h,073h,00eh	; c3dc  <.u.< ..^ZV...s.
	defb 080h,03eh,0c5h,041h,000h,074h,007h,05eh,0bah,0e6h,038h,0e9h,094h,009h,0bah,038h	; c3ec  .>.A.t.^..8....8
	defb 035h,059h,0b0h,020h,038h,006h,05dh,000h,074h,0f1h,083h,0c1h,003h,03bh,0f1h,075h	; c3fc  5Y. 8.].t....;.u
	defb 007h,0b0h,03ah,038h,044h,0feh,074h,0e3h,0e9h,0a7h,015h,0bah,06dh,03bh,0e8h,0dah	; c40c  ..:8D.t.....m;..
	defb 006h,03ch,00dh,074h,0d6h,0e8h,077h,007h,0bah,04fh,03bh,074h,0ceh,073h,009h,080h	; c41c  .<.t..w..O;t.s..
	defb 03eh,0c5h,041h,000h,074h,002h,0ebh,0bfh,08bh,036h,010h,041h,0e8h,0bch,006h,03ch	; c42c  >.A.t....6.A...<
	defb 00dh,0bah,06dh,03bh,074h,049h,0b0h,03ah,0bah,043h,037h,038h,044h,001h,074h,03fh	; c43c  ..m;tI.:.C78D.t?
	defb 0bfh,06ch,000h,0b8h,001h,029h,0cdh,021h,0b0h,020h,038h,006h,06dh,000h,074h,02fh	; c44c  .l...).!. 8.m.t/
	defb 0ach,0bah,04ch,036h,0e8h,027h,007h,074h,026h,0b4h,017h,0bah,05ch,000h,0cdh,021h	; c45c  ..L6.'.t&...\..!
	defb 03ch,0ffh,075h,00ah,0f9h,0bah,01ah,035h,0e8h,0ech,00bh,052h,0b0h,0ffh,050h,0e8h	; c46c  <.u....5...R..P.
	defb 09bh,005h,058h,0feh,0c0h,074h,001h,0c3h,05ah,0e8h,01bh,022h,0e9h,059h,0f1h,0e9h	; c47c  ..X..t..Z..".Y..
	defb 000h,009h,0c3h,0beh,081h,000h,0e8h,062h,006h,03ch,00dh,075h,006h,0bah,06dh,03bh	; c48c  .......b.<.u..m;
	defb 0e9h,0efh,008h,0e8h,05fh,00ah,0f6h,006h,0c9h,041h,002h,074h,006h,0bah,04ch,036h	; c49c  ...._....A.t..L6
	defb 0e9h,0dfh,008h,0b8h,000h,03dh,0cdh,021h,073h,012h,0bah,038h,035h,03dh,002h,000h	; c4ac  .....=.!s..85=..
	defb 074h,0cdh,0bah,04fh,03bh,0f9h,0e8h,09eh,00bh,0e9h,0c6h,008h,0c6h,006h,0cch,049h	; c4bc  t..O;..........I
	defb 000h,08bh,0d8h,08eh,01eh,0c5h,03fh,033h,0d2h,02eh,080h,03eh,0cch,049h,000h,075h	; c4cc  ......?3...>.I.u
	defb 0a6h,02eh,08bh,00eh,0e2h,03fh,0b4h,03fh,0cdh,021h,08bh,0c8h,0e3h,0a4h,01eh,007h	; c4dc  .....?.?.!......
	defb 033h,0ffh,050h,0b0h,01ah,0f2h,0aeh,058h,00eh,007h,091h,03dh,000h,000h,075h,006h	; c4ec  3.P....X...=..u.
	defb 080h,07dh,0ffh,01ah,075h,008h,02bh,0c8h,049h,02eh,0f6h,016h,0cch,049h,053h,0bbh	; c4fc  .}..u.+.I....IS.
	defb 001h,000h,0b4h,040h,0cdh,021h,05bh,072h,00ah,03bh,0c1h,074h,0bch,049h,03bh,0c1h	; c50c  ...@.![r.;.t.I;.
	defb 075h,001h,0c3h,0bbh,001h,000h,0b8h,000h,044h,0cdh,021h,0f6h,0c2h,080h,075h,0f2h	; c51c  u.......D.!...u.
	defb 0e9h,041h,006h,0beh,081h,000h,0e8h,0c2h,005h,08ah,026h,05ch,000h,0c6h,006h,05ch	; c52c  .A........&\...\
	defb 000h,000h,03ch,00dh,074h,017h,088h,026h,05ch,000h,0ach,0ach,03ch,03ah,075h,007h	; c53c  ..<.t..&\...<:u.
	defb 0e8h,0a8h,005h,03ch,00dh,074h,006h,0bah,0d7h,036h,0e9h,035h,008h,0e8h,08eh,005h	; c54c  ...<.t...6.5....
	defb 01eh,007h,0bfh,055h,000h,0b0h,0ffh,0aah,033h,0c0h,0abh,0abh,0aah,0b0h,008h,0aah	; c55c  ...U....3.......
	defb 047h,0b9h,00bh,000h,0b0h,03fh,0f3h,0aah,0bah,0bah,040h,0b4h,01ah,0cdh,021h,0bah	; c56c  G....?....@...!.
	defb 055h,000h,0b4h,011h,0cdh,021h,0e9h,077h,015h,0e8h,062h,005h,0e8h,003h,000h,0e9h	; c57c  U....!.w..b.....
	defb 05ch,005h,0b4h,030h,0cdh,021h,050h,032h,0e4h,0a3h,0bbh,041h,058h,086h,0e0h,032h	; c58c  \..0.!P2...AX..2
	defb 0e4h,0a3h,0bdh,041h,0bah,074h,038h,0e9h,006h,021h,01eh,00eh,01fh,006h,0e8h,028h	; c59c  ...A.t8..!.....(
	defb 003h,072h,006h,026h,080h,03dh,000h,075h,00ah,0e8h,072h,000h,0b0h,03eh,0e8h,05ah	; c5ac  .r.&.=.u..r..>.Z
	defb 000h,0ebh,03ah,026h,08ah,005h,047h,00ah,0c0h,074h,032h,03ah,006h,0f2h,03ch,074h	; c5bc  ..:&..G..t2:..<t
	defb 005h,0e8h,047h,000h,0ebh,0edh,026h,08ah,005h,047h,0bbh,0aah,03bh,00ah,0c0h,074h	; c5cc  ..G...&..G..;..t
	defb 01ch,083h,0c3h,003h,0e8h,0c0h,003h,03ah,007h,074h,007h,080h,03fh,000h,075h,0f1h	; c5dc  .......:.t..?.u.
	defb 0ebh,0d1h,006h,057h,00eh,007h,0ffh,057h,001h,05fh,007h,0ebh,0c6h,007h,01fh,0c3h	; c5ec  ...W...W._......
	defb 0bah,0a6h,03bh,0e9h,0aah,020h,0b0h,03dh,0ebh,011h,0b0h,01bh,0ebh,00dh,0a0h,0f1h	; c5fc  ..;.. .=........
	defb 03ch,0ebh,008h,0a0h,0f0h,03ch,0ebh,003h,0a0h,0efh,03ch,006h,01eh,007h,057h,052h	; c60c  <....<....<...WR
	defb 0bfh,0bfh,041h,0aah,0bah,07dh,038h,0e8h,086h,020h,05ah,05fh,007h,0c3h,0b4h,019h	; c61c  ..A..}8.. Z_....
	defb 0cdh,021h,002h,006h,0eeh,03ch,0e8h,0e2h,0ffh,0c3h,032h,0d2h,0beh,0bah,040h,08bh	; c62c  .!...<....2...@.
	defb 0feh,0a0h,0d5h,03fh,004h,041h,0b4h,03ah,0abh,0a0h,0c8h,03fh,0aah,087h,0f7h,089h	; c63c  ...?.A.:...?....
	defb 03eh,0ach,041h,0b4h,047h,0cdh,021h,0bah,02fh,034h,073h,003h,0bah,0f7h,036h,0e8h	; c64c  >.A.G.!./4s...6.
	defb 04eh,020h,0c3h,0e8h,00eh,000h,0bah,0bah,040h,089h,016h,0ach,041h,0bah,02fh,034h	; c65c  N ......@...A./4
	defb 0e8h,03dh,020h,0c3h,08ah,016h,05ch,000h,08ah,0c2h,004h,040h,03ch,040h,075h,006h	; c66c  .= ...\....@<@u.
	defb 002h,006h,0d5h,03fh,0feh,0c0h,050h,0beh,0bdh,040h,0b4h,047h,0cdh,021h,073h,005h	; c67c  ...?..P..@.G.!s.
	defb 00eh,01fh,0e9h,005h,006h,0bfh,0bah,040h,08bh,0d7h,058h,0b4h,03ah,0abh,0a0h,0c8h	; c68c  .......@..X.:...
	defb 03fh,0aah,0c3h,0e8h,02eh,002h,0e8h,0e2h,008h,074h,038h,0e8h,004h,002h,0e8h,0b9h	; c69c  ?........t8.....
	defb 002h,0e8h,089h,002h,0e8h,0d4h,008h,03ch,03bh,074h,024h,0ach,03ch,00dh,074h,01fh	; c6ac  .......<;t$.<.t.
	defb 0e8h,0c9h,002h,074h,009h,0e8h,0f5h,002h,0ach,0e8h,0f1h,002h,0ebh,0edh,0e8h,0d6h	; c6bc  ...t............
	defb 002h,03ch,03bh,074h,005h,0e8h,02bh,004h,074h,005h,0e8h,0e0h,002h,0ebh,0dch,033h	; c6cc  .<;t..+.t......3
	defb 0c0h,0abh,0c3h,0e8h,004h,000h,0e8h,005h,004h,0c3h,026h,080h,03dh,000h,075h,00ah	; c6dc  ..........&.=.u.
	defb 0bah,0bah,039h,00eh,007h,00eh,01fh,0e9h,0b6h,01fh,006h,01fh,083h,0efh,005h,08bh	; c6ec  ..9.............
	defb 0f7h,0e8h,080h,002h,081h,0f9h,0ffh,000h,074h,0e6h,00eh,007h,0bfh,026h,041h,0bah	; c6fc  ........t....&A.
	defb 000h,001h,02bh,0d1h,087h,0d1h,0f3h,0a4h,0bah,013h,034h,00eh,01fh,0e9h,090h,01fh	; c70c  ..+.......4.....
	defb 0beh,0a8h,03bh,0ach,08ah,0c8h,032h,0edh,0b4h,006h,0ach,08ah,0d0h,0cdh,021h,0e2h	; c71c  ..;...2.......!.
	defb 0f9h,0c3h,0e8h,0d0h,007h,04eh,04eh,080h,03ch,03ah,075h,003h,0c6h,004h,000h,0b8h	; c72c  .....NN.<:u.....
	defb 002h,03dh,0cdh,021h,072h,010h,08bh,0d8h,0b8h,000h,044h,0cdh,021h,0f6h,0c2h,080h	; c73c  .=.!r.....D.!...
	defb 075h,00dh,0b4h,03eh,0cdh,021h,0bah,012h,03ah,0e8h,054h,01fh,0ebh,029h,090h,032h	; c74c  u..>.!..:.T..).2
	defb 0f6h,080h,0cah,003h,0b8h,001h,044h,0cdh,021h,053h,0b9h,003h,000h,033h,0dbh,0b4h	; c75c  ......D.!S...3..
	defb 03eh,0cdh,021h,043h,0e2h,0f9h,05bh,0b4h,045h,0cdh,021h,0b4h,045h,0cdh,021h,0b4h	; c76c  >.!C..[.E.!.E.!.
	defb 045h,0cdh,021h,0b4h,03eh,0cdh,021h,08eh,01eh,0c3h,03fh,01eh,0a1h,018h,000h,0a3h	; c77c  E.!.>.!...?.....
	defb 042h,00ch,0b8h,0cdh,002h,050h,0cbh,08eh,006h,0c3h,03fh,026h,0a1h,0e3h,00bh,026h	; c78c  B....P....?&...&
	defb 0a3h,016h,000h,026h,0a1h,0e5h,00bh,026h,0a3h,00ah,000h,026h,0a1h,0e7h,00bh,026h	; c79c  ...&...&...&...&
	defb 0a3h,00ch,000h,006h,08eh,006h,0c5h,03fh,0b4h,049h,0cdh,021h,007h,0b4h,04ch,026h	; c7ac  .......?.I.!..L&
	defb 0a0h,03fh,00ch,0cdh,021h,0e8h,0efh,000h,0e8h,09fh,001h,056h,0e8h,08dh,001h,05eh	; c7bc  .?..!......V...^
	defb 075h,001h,0c3h,0e8h,067h,001h,0e8h,083h,001h,056h,0ebh,04fh,0e9h,0afh,000h,0e8h	; c7cc  u...g....V.O....
	defb 07ah,001h,074h,0f8h,033h,0dbh,056h,0ach,03ch,00dh,074h,00fh,03ch,03dh,075h,0f7h	; c7dc  z.t.3.V.<.t.<=u.
	defb 0feh,0c3h,080h,03ch,00dh,075h,0f0h,0feh,0c7h,0ebh,0ech,05eh,0feh,0cbh,074h,006h	; c7ec  ...<.u.....^..t.
	defb 0bah,042h,03ah,0e9h	; c7fc
