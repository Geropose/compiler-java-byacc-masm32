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
@cad1 db "r es mayor o igual", 0
@cte3 REAL4 0.0
@cte1 REAL4 1.5
@cte2 REAL4 2.0
@aux1 db 0
@aux10 dd 0
@aux11 db 0
@aux12 db 0
@aux13 REAL4 0.0
@aux14 REAL4 0.0
@aux15 db 0
@aux2 db 0
@aux3 REAL4 0.0
@aux4 REAL4 0.0
@aux5 REAL4 0.0
@aux6 db 0
@aux7 dd 0
@aux8 db 0
@aux9 dd 0
_a@completo db 0
_b@completo db 0
_cx@completo@coord db 0
_cy@completo@coord db 0
_d@completo@punto@mover db 0
@ret_doble@completo db 0
_i@completo db 0
_k1@completo@0 db 0
_k1@completo@1 db 0
@ret_mitad@completo REAL4 0.0
@ret_mover@completo@punto db 0
_n@completo db 0
_p1@completo@0 db 0
_p1@completo@1 db 0
_px@completo@punto db 0
_py@completo@punto db 0
_pz@completo@punto3 db 0
_q1@completo@0 db 0
_q1@completo@1 db 0
_q1@completo@2 db 0
_r@completo REAL4 0.0
_s@completo REAL4 0.0
_x@completo@doble db 0
_y@completo@mitad db 0

.code
start:

; PROGRAMA PRINCIPAL completo
; 0   ( := , a:completo , 3$s )
    MOV AL, 3
    MOV _a@completo, AL
; 1   ( + , a:completo , 1$s )
    MOV AL, _a@completo
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 2   ( := , a:completo , [1] )
    MOV AL, @aux1
    MOV _a@completo, AL
; 3   ( * , a:completo , 2$s )
    MOV AL, _a@completo
    MOV BL, 2
    IMUL BL
    MOV @aux2, AL
; 4   ( := , b:completo , [3] )
    MOV AL, @aux2
    MOV _b@completo, AL
; 5   ( TOSF , b:completo , - )
    MOV AL, _b@completo
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux3
; 6   ( + , [5] , 1.5 )
    FLD @aux3
    FADD @cte1
    FSTP @aux4
; 7   ( := , r:completo , [6] )
    FLD @aux4
    FSTP _r@completo
; 8   ( := , y:completo:mitad , a:completo )
    MOV AL, _a@completo
    MOV _y@completo@mitad, AL
; 9   ( CALL , mitad:completo , - )
    CALL _mitad@completo
    FLD @ret_mitad@completo
    FSTP @aux5
; 10  ( := , s:completo , [9] )
    FLD @aux5
    FSTP _s@completo
; 11  ( := , x:completo:doble , 10$s )
    MOV AL, 10
    MOV _x@completo@doble, AL
; 12  ( CALL , doble:completo , - )
    CALL _doble@completo
    MOV AL, @ret_doble@completo
    MOV @aux6, AL
; 13  ( := , n:completo , [12] )
    MOV AL, @aux6
    MOV _n@completo, AL
; 14  ( := , p1:completo , k1:completo )
    MOV AL, _k1@completo@0
    MOV _p1@completo@0, AL
    MOV AL, _k1@completo@1
    MOV _p1@completo@1, AL
; 15  ( [] , p1:completo , 0$s )
    MOV @aux7, OFFSET _p1@completo@0
; 16  ( := , [15] , 1$s )
    MOV AL, 1
    MOV ECX, @aux7
    MOV BYTE PTR [ECX], AL
; 17  ( := , d:completo:punto:mover , 4$s )
    MOV AL, 4
    MOV _d@completo@punto@mover, AL
; 18  ( CALL , mover:completo:punto , q1:completo )
    MOV AL, _q1@completo@0
    MOV _pz@completo@punto3, AL
    MOV AL, _q1@completo@1
    MOV _px@completo@punto, AL
    MOV AL, _q1@completo@2
    MOV _py@completo@punto, AL
    CALL _mover@completo@punto
    MOV AL, _pz@completo@punto3
    MOV _q1@completo@0, AL
    MOV AL, _px@completo@punto
    MOV _q1@completo@1, AL
    MOV AL, _py@completo@punto
    MOV _q1@completo@2, AL
    MOV AL, @ret_mover@completo@punto
    MOV @aux8, AL
; 19  ( := , n:completo , [18] )
    MOV AL, @aux8
    MOV _n@completo, AL
; 20  ( [] , q1:completo , 2$s )
    MOV @aux9, OFFSET _q1@completo@2
; 21  ( := , [20] , 10$s )
    MOV AL, 10
    MOV ECX, @aux9
    MOV BYTE PTR [ECX], AL
; 22  ( := , i:completo , 0$s )
    MOV AL, 0
    MOV _i@completo, AL
L0_23:
; 23  ( < , i:completo , 2$s )
    MOV AL, _i@completo
    CMP AL, 2
; 24  ( BF , [23] , [30] )
    JGE L0_30
; 25  ( [] , p1:completo , i:completo )
    MOVSX EAX, _i@completo
    IMUL EAX, EAX, 1
    ADD EAX, OFFSET _p1@completo@0
    MOV @aux10, EAX
; 26  ( := , [25] , i:completo )
    MOV AL, _i@completo
    MOV ECX, @aux10
    MOV BYTE PTR [ECX], AL
; 27  ( + , i:completo , 1$s )
    MOV AL, _i@completo
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux11, AL
; 28  ( := , i:completo , [27] )
    MOV AL, @aux11
    MOV _i@completo, AL
; 29  ( BI , [23] , - )
    JMP L0_23
L0_30:
; 30  ( >= , r:completo , s:completo )
    FLD _r@completo
    FCOMP _s@completo
    FSTSW AX
    SAHF
; 31  ( BF , [30] , [34] )
    JB L0_34
; 32  ( POUT , "r es mayor o igual" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 33  ( BI , [35] , - )
    JMP L0_35
L0_34:
; 34  ( POUT , r:completo , - )
    FLD _r@completo
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
L0_35:
; 35  ( POUT , n:completo , - )
    MOV AL, _n@completo
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; FUNCION doble:completo
_doble@completo:
; 0   ( * , x:completo:doble , 2$s )
    MOV AL, _x@completo@doble
    MOV BL, 2
    IMUL BL
    MOV @aux12, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux12
    MOV @ret_doble@completo, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_doble@completo, AL
    RET

; FUNCION AUTO mitad:completo
_mitad@completo:
; 0   ( > , y:completo:mitad , 0$s )
    MOV AL, _y@completo@mitad
    CMP AL, 0
; 1   ( BF , [0] , [5] )
    JLE L2_5
; 2   ( TOSF , y:completo:mitad , - )
    MOV AL, _y@completo@mitad
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux13
; 3   ( / , [2] , 2.0 )
    FLD @cte2
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD @aux13
    FDIV @cte2
    FSTP @aux14
; 4   ( RET , [3] , - )
    FLD @aux14
    FSTP @ret_mitad@completo
    RET
L2_5:
; 5   ( RET , y:completo:mitad , - )
    MOV AL, _y@completo@mitad
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @ret_mitad@completo
    RET
; 6   ( RET , 0.0 , - )
    FLD @cte3
    FSTP @ret_mitad@completo
    RET

; METODO mover:completo:punto
_mover@completo@punto:
; 0   ( + , px:completo:punto , d:completo:punto:mover )
    MOV AL, _px@completo@punto
    MOV BL, _d@completo@punto@mover
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux15, AL
; 1   ( := , px:completo:punto , [0] )
    MOV AL, @aux15
    MOV _px@completo@punto, AL
; 2   ( RET , px:completo:punto , - )
    MOV AL, _px@completo@punto
    MOV @ret_mover@completo@punto, AL
    RET
; 3   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_mover@completo@punto, AL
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
