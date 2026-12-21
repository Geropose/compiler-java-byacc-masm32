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
@cte2 REAL4 0.5
@cte4 REAL4 2.0
@cte1 REAL4 2.5
@cte3 REAL4 4.0
@aux1 db 0
@aux10 REAL4 0.0
@aux11 REAL4 0.0
@aux12 REAL4 0.0
@aux13 REAL4 0.0
@aux14 REAL4 0.0
@aux15 REAL4 0.0
@aux16 REAL4 0.0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 db 0
@aux7 db 0
@aux8 db 0
@aux9 db 0
_a@prueba db 0
_b@prueba db 0
_c@prueba db 0
_r@prueba db 0
_x@prueba REAL4 0.0
_y@prueba REAL4 0.0
_z@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , a:prueba , 5$s )
    MOV AL, 5
    MOV _a@prueba, AL
; 1   ( := , b:prueba , 3$s )
    MOV AL, 3
    MOV _b@prueba, AL
; 2   ( := , c:prueba , -4$s )
    MOV AL, -4
    MOV _c@prueba, AL
; 3   ( * , b:prueba , 4$s )
    MOV AL, _b@prueba
    MOV BL, 4
    IMUL BL
    MOV @aux1, AL
; 4   ( + , a:prueba , [3] )
    MOV AL, _a@prueba
    MOV BL, @aux1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 5   ( := , r:prueba , [4] )
    MOV AL, @aux2
    MOV _r@prueba, AL
; 6   ( POUT , r:prueba , - )
    MOV AL, _r@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 7   ( * , a:prueba , b:prueba )
    MOV AL, _a@prueba
    MOV BL, _b@prueba
    IMUL BL
    MOV @aux3, AL
; 8   ( / , [7] , 4$s )
    MOV AL, @aux3
    CBW
    CWD
    MOV BL, 4
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux4, AL
; 9   ( := , r:prueba , [8] )
    MOV AL, @aux4
    MOV _r@prueba, AL
; 10  ( POUT , r:prueba , - )
    MOV AL, _r@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 11  ( - , a:prueba , b:prueba )
    MOV AL, _a@prueba
    MOV BL, _b@prueba
    SUB AL, BL
    MOV @aux5, AL
; 12  ( * , c:prueba , 3$s )
    MOV AL, _c@prueba
    MOV BL, 3
    IMUL BL
    MOV @aux6, AL
; 13  ( - , [11] , [12] )
    MOV AL, @aux5
    MOV BL, @aux6
    SUB AL, BL
    MOV @aux7, AL
; 14  ( := , r:prueba , [13] )
    MOV AL, @aux7
    MOV _r@prueba, AL
; 15  ( POUT , r:prueba , - )
    MOV AL, _r@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 16  ( * , c:prueba , b:prueba )
    MOV AL, _c@prueba
    MOV BL, _b@prueba
    IMUL BL
    MOV @aux8, AL
; 17  ( POUT , [16] , - )
    MOV AL, @aux8
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 18  ( / , c:prueba , b:prueba )
    MOV AL, _c@prueba
    CBW
    CWD
    MOV BL, _b@prueba
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux9, AL
; 19  ( POUT , [18] , - )
    MOV AL, @aux9
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 20  ( := , x:prueba , 2.5 )
    FLD @cte1
    FSTP _x@prueba
; 21  ( := , y:prueba , 0.5 )
    FLD @cte2
    FSTP _y@prueba
; 22  ( * , y:prueba , 4.0 )
    FLD _y@prueba
    FMUL @cte3
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux10
; 23  ( + , x:prueba , [22] )
    FLD _x@prueba
    FADD @aux10
    FSTP @aux11
; 24  ( := , z:prueba , [23] )
    FLD @aux11
    FSTP _z@prueba
; 25  ( POUT , z:prueba , - )
    FLD _z@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 26  ( / , x:prueba , y:prueba )
    FLD _y@prueba
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _x@prueba
    FDIV _y@prueba
    FSTP @aux12
; 27  ( - , [26] , x:prueba )
    FLD @aux12
    FSUB _x@prueba
    FSTP @aux13
; 28  ( := , z:prueba , [27] )
    FLD @aux13
    FSTP _z@prueba
; 29  ( POUT , z:prueba , - )
    FLD _z@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 30  ( * , x:prueba , x:prueba )
    FLD _x@prueba
    FMUL _x@prueba
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux14
; 31  ( POUT , [30] , - )
    FLD @aux14
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 32  ( / , x:prueba , 2.0 )
    FLD @cte4
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _x@prueba
    FDIV @cte4
    FSTP @aux15
; 33  ( - , y:prueba , [32] )
    FLD _y@prueba
    FSUB @aux15
    FSTP @aux16
; 34  ( := , z:prueba , [33] )
    FLD @aux16
    FSTP _z@prueba
; 35  ( POUT , z:prueba , - )
    FLD _z@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
    invoke ExitProcess, 0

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
