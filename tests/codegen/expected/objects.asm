.386
.model flat, stdcall
option casemap :none
include windows.inc
include kernel32.inc
include msvcrt.inc
includelib kernel32.lib
includelib msvcrt.lib

.data
@formato_cadena db "%s", 10, 0
@formato_entero db "%d", 10, 0
@formato_flotante db "%f", 10, 0
@doble REAL8 0.0
@conversion dw 0
@cero REAL4 0.0
@mensaje_division_cero db "Error en ejecucion: division por cero", 0
@mensaje_overflow_suma db "Error en ejecucion: overflow en una suma de enteros", 0
@max_singlef REAL4 3.40282347E+38
@mensaje_overflow_producto db "Error en ejecucion: overflow en un producto de flotantes", 0
@mensaje_recursion db "Error en ejecucion: una funcion no puede invocarse a si misma", 0
@cad1 db "px quedo mayor que py", 0
@cte4 REAL4 0.0
@cte3 REAL4 2.0
@cte1 REAL4 2.5
@cte2 REAL4 4.0
@aux1 dd 0
@aux10 dd 0
@aux11 db 0
@aux12 db 0
@aux13 dd 0
@aux14 db 0
@aux15 db 0
@aux16 dd 0
@aux17 dd 0
@aux18 dd 0
@aux19 dd 0
@aux2 dd 0
@aux20 dd 0
@aux21 dd 0
@aux22 REAL4 0.0
@aux23 db 0
@aux24 db 0
@aux25 REAL4 0.0
@aux26 REAL4 0.0
@aux3 dd 0
@aux4 dd 0
@aux5 db 0
@aux6 dd 0
@aux7 dd 0
@aux8 dd 0
@aux9 dd 0
_ancho@prueba@medida REAL4 0.0
@ret_area@prueba@medida REAL4 0.0
_cx@prueba@coord db 0
_cy@prueba@coord db 0
_d@prueba@punto@mover db 0
_factor@prueba@medida@area REAL4 0.0
_k1@prueba@0 db 0
_k1@prueba@1 db 0
_k@prueba db 0
_largo@prueba@medida REAL4 0.0
_m1@prueba@0 REAL4 0.0
_m1@prueba@1 REAL4 0.0
@ret_mover@prueba@punto db 0
_n@prueba db 0
_p1@prueba@0 db 0
_p1@prueba@1 db 0
_px@prueba@punto db 0
_py@prueba@punto db 0
_pz@prueba@punto3 db 0
_q1@prueba@0 db 0
_q1@prueba@1 db 0
_q1@prueba@2 db 0
_r@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( [] , p1:prueba , 0$s )
    MOV @aux1, OFFSET _p1@prueba@0
; 1   ( := , [0] , 10$s )
    MOV AL, 10
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 2   ( [] , p1:prueba , 1$s )
    MOV @aux2, OFFSET _p1@prueba@1
; 3   ( := , [2] , 20$s )
    MOV AL, 20
    MOV ECX, @aux2
    MOV BYTE PTR [ECX], AL
; 4   ( [] , p1:prueba , 0$s )
    MOV @aux3, OFFSET _p1@prueba@0
; 5   ( POUT , [4] , - )
    MOV ECX, @aux3
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 6   ( [] , p1:prueba , 1$s )
    MOV @aux4, OFFSET _p1@prueba@1
; 7   ( POUT , [6] , - )
    MOV ECX, @aux4
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 8   ( := , d:prueba:punto:mover , 5$s )
    MOV AL, 5
    MOV _d@prueba@punto@mover, AL
; 9   ( CALL , mover:prueba:punto , p1:prueba )
    MOV AL, _p1@prueba@0
    MOV _px@prueba@punto, AL
    MOV AL, _p1@prueba@1
    MOV _py@prueba@punto, AL
    CALL _mover@prueba@punto
    MOV AL, _px@prueba@punto
    MOV _p1@prueba@0, AL
    MOV AL, _py@prueba@punto
    MOV _p1@prueba@1, AL
    MOV AL, @ret_mover@prueba@punto
    MOV @aux5, AL
; 10  ( := , n:prueba , [9] )
    MOV AL, @aux5
    MOV _n@prueba, AL
; 11  ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 12  ( [] , p1:prueba , 0$s )
    MOV @aux6, OFFSET _p1@prueba@0
; 13  ( POUT , [12] , - )
    MOV ECX, @aux6
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 14  ( [] , p1:prueba , 1$s )
    MOV @aux7, OFFSET _p1@prueba@1
; 15  ( POUT , [14] , - )
    MOV ECX, @aux7
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 16  ( := , k1:prueba , p1:prueba )
    MOV AL, _p1@prueba@0
    MOV _k1@prueba@0, AL
    MOV AL, _p1@prueba@1
    MOV _k1@prueba@1, AL
; 17  ( [] , k1:prueba , 0$s )
    MOV @aux8, OFFSET _k1@prueba@0
; 18  ( POUT , [17] , - )
    MOV ECX, @aux8
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 19  ( [] , k1:prueba , 1$s )
    MOV @aux9, OFFSET _k1@prueba@1
; 20  ( POUT , [19] , - )
    MOV ECX, @aux9
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 21  ( := , k:prueba , 0$s )
    MOV AL, 0
    MOV _k@prueba, AL
L0_22:
; 22  ( < , k:prueba , 3$s )
    MOV AL, _k@prueba
    CMP AL, 3
; 23  ( BF , [22] , [30] )
    JGE L0_30
; 24  ( [] , q1:prueba , k:prueba )
    MOVSX EAX, _k@prueba
    IMUL EAX, EAX, 1
    ADD EAX, OFFSET _q1@prueba@0
    MOV @aux10, EAX
; 25  ( + , k:prueba , 1$s )
    MOV AL, _k@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux11, AL
; 26  ( := , [24] , [25] )
    MOV AL, @aux11
    MOV ECX, @aux10
    MOV BYTE PTR [ECX], AL
; 27  ( + , k:prueba , 1$s )
    MOV AL, _k@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux12, AL
; 28  ( := , k:prueba , [27] )
    MOV AL, @aux12
    MOV _k@prueba, AL
; 29  ( BI , [22] , - )
    JMP L0_22
L0_30:
; 30  ( := , k:prueba , 0$s )
    MOV AL, 0
    MOV _k@prueba, AL
L0_31:
; 31  ( < , k:prueba , 3$s )
    MOV AL, _k@prueba
    CMP AL, 3
; 32  ( BF , [31] , [38] )
    JGE L0_38
; 33  ( [] , q1:prueba , k:prueba )
    MOVSX EAX, _k@prueba
    IMUL EAX, EAX, 1
    ADD EAX, OFFSET _q1@prueba@0
    MOV @aux13, EAX
; 34  ( POUT , [33] , - )
    MOV ECX, @aux13
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 35  ( + , k:prueba , 1$s )
    MOV AL, _k@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux14, AL
; 36  ( := , k:prueba , [35] )
    MOV AL, @aux14
    MOV _k@prueba, AL
; 37  ( BI , [31] , - )
    JMP L0_31
L0_38:
; 38  ( := , d:prueba:punto:mover , 4$s )
    MOV AL, 4
    MOV _d@prueba@punto@mover, AL
; 39  ( CALL , mover:prueba:punto , q1:prueba )
    MOV AL, _q1@prueba@0
    MOV _pz@prueba@punto3, AL
    MOV AL, _q1@prueba@1
    MOV _px@prueba@punto, AL
    MOV AL, _q1@prueba@2
    MOV _py@prueba@punto, AL
    CALL _mover@prueba@punto
    MOV AL, _pz@prueba@punto3
    MOV _q1@prueba@0, AL
    MOV AL, _px@prueba@punto
    MOV _q1@prueba@1, AL
    MOV AL, _py@prueba@punto
    MOV _q1@prueba@2, AL
    MOV AL, @ret_mover@prueba@punto
    MOV @aux15, AL
; 40  ( := , n:prueba , [39] )
    MOV AL, @aux15
    MOV _n@prueba, AL
; 41  ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 42  ( [] , q1:prueba , 1$s )
    MOV @aux16, OFFSET _q1@prueba@1
; 43  ( POUT , [42] , - )
    MOV ECX, @aux16
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 44  ( [] , q1:prueba , 2$s )
    MOV @aux17, OFFSET _q1@prueba@2
; 45  ( POUT , [44] , - )
    MOV ECX, @aux17
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 46  ( [] , q1:prueba , 1$s )
    MOV @aux18, OFFSET _q1@prueba@1
; 47  ( [] , q1:prueba , 2$s )
    MOV @aux19, OFFSET _q1@prueba@2
; 48  ( > , [46] , [47] )
    MOV ECX, @aux18
    MOV AL, BYTE PTR [ECX]
    MOV ECX, @aux19
    CMP AL, BYTE PTR [ECX]
; 49  ( BF , [48] , [51] )
    JLE L0_51
; 50  ( POUT , "px quedo mayor que py" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_51:
; 51  ( [] , m1:prueba , 0$s )
    MOV @aux20, OFFSET _m1@prueba@0
; 52  ( := , [51] , 2.5 )
    FLD @cte1
    MOV ECX, @aux20
    FSTP REAL4 PTR [ECX]
; 53  ( [] , m1:prueba , 1$s )
    MOV @aux21, OFFSET _m1@prueba@1
; 54  ( := , [53] , 4.0 )
    FLD @cte2
    MOV ECX, @aux21
    FSTP REAL4 PTR [ECX]
; 55  ( := , factor:prueba:medida:area , 2.0 )
    FLD @cte3
    FSTP _factor@prueba@medida@area
; 56  ( CALL , area:prueba:medida , m1:prueba )
    FLD _m1@prueba@0
    FSTP _largo@prueba@medida
    FLD _m1@prueba@1
    FSTP _ancho@prueba@medida
    CALL _area@prueba@medida
    FLD _largo@prueba@medida
    FSTP _m1@prueba@0
    FLD _ancho@prueba@medida
    FSTP _m1@prueba@1
    FLD @ret_area@prueba@medida
    FSTP @aux22
; 57  ( := , r:prueba , [56] )
    FLD @aux22
    FSTP _r@prueba
; 58  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
    invoke ExitProcess, 0

; METODO mover:prueba:punto
_mover@prueba@punto:
; 0   ( + , px:prueba:punto , d:prueba:punto:mover )
    MOV AL, _px@prueba@punto
    MOV BL, _d@prueba@punto@mover
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux23, AL
; 1   ( := , px:prueba:punto , [0] )
    MOV AL, @aux23
    MOV _px@prueba@punto, AL
; 2   ( - , py:prueba:punto , d:prueba:punto:mover )
    MOV AL, _py@prueba@punto
    MOV BL, _d@prueba@punto@mover
    SUB AL, BL
    MOV @aux24, AL
; 3   ( := , py:prueba:punto , [2] )
    MOV AL, @aux24
    MOV _py@prueba@punto, AL
; 4   ( RET , px:prueba:punto , - )
    MOV AL, _px@prueba@punto
    MOV @ret_mover@prueba@punto, AL
    RET
; 5   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_mover@prueba@punto, AL
    RET

; METODO area:prueba:medida
_area@prueba@medida:
; 0   ( * , largo:prueba:medida , ancho:prueba:medida )
    FLD _largo@prueba@medida
    FMUL _ancho@prueba@medida
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux25
; 1   ( * , [0] , factor:prueba:medida:area )
    FLD @aux25
    FMUL _factor@prueba@medida@area
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux26
; 2   ( RET , [1] , - )
    FLD @aux26
    FSTP @ret_area@prueba@medida
    RET
; 3   ( RET , 0.0 , - )
    FLD @cte4
    FSTP @ret_area@prueba@medida
    RET

; Errores en ejecucion
@error_division_cero:
    invoke crt_printf, ADDR @formato_cadena, ADDR @mensaje_division_cero
    invoke ExitProcess, 1
@error_overflow_suma:
    invoke crt_printf, ADDR @formato_cadena, ADDR @mensaje_overflow_suma
    invoke ExitProcess, 1
@error_overflow_producto:
    invoke crt_printf, ADDR @formato_cadena, ADDR @mensaje_overflow_producto
    invoke ExitProcess, 1
@error_recursion:
    invoke crt_printf, ADDR @formato_cadena, ADDR @mensaje_recursion
    invoke ExitProcess, 1

end start
