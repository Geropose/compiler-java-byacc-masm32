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
@cad1 db "c quedo en 12", 0
@cte3 REAL4 0.5
@cte1 REAL4 1.5
@cte2 REAL4 3.0
@aux1 REAL4 0.0
@aux2 REAL4 0.0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 REAL4 0.0
@aux7 REAL4 0.0
_a@prueba db 0
_b@prueba db 0
_c@prueba db 0
_r@prueba REAL4 0.0
_s@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , a:prueba , 15$s )
    MOV AL, 15
    MOV _a@prueba, AL
; 1   ( POUT , a:prueba , - )
    MOV AL, _a@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 2   ( TOSF , 15$s , - )
    MOV AL, 15
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux1
; 3   ( * , [2] , 1.5 )
    FLD @aux1
    FMUL @cte1
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux2
; 4   ( := , r:prueba , [3] )
    FLD @aux2
    FSTP _r@prueba
; 5   ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 6   ( := , c:prueba , 4$s )
    MOV AL, 4
    MOV _c@prueba, AL
; 7   ( + , c:prueba , 2$s )
    MOV AL, _c@prueba
    MOV BL, 2
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 8   ( := , b:prueba , [7] )
    MOV AL, @aux3
    MOV _b@prueba, AL
; 9   ( * , b:prueba , 3$s )
    MOV AL, _b@prueba
    MOV BL, 3
    IMUL BL
    MOV @aux4, AL
; 10  ( := , a:prueba , [9] )
    MOV AL, @aux4
    MOV _a@prueba, AL
; 11  ( POUT , a:prueba , - )
    MOV AL, _a@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 12  ( POUT , b:prueba , - )
    MOV AL, _b@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 13  ( - , a:prueba , b:prueba )
    MOV AL, _a@prueba
    MOV BL, _b@prueba
    SUB AL, BL
    MOV @aux5, AL
; 14  ( := , c:prueba , [13] )
    MOV AL, @aux5
    MOV _c@prueba, AL
; 15  ( > , c:prueba , 10$s )
    MOV AL, _c@prueba
    CMP AL, 10
; 16  ( BF , [15] , [18] )
    JLE L0_18
; 17  ( POUT , "c quedo en 12" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_18:
; 18  ( POUT , c:prueba , - )
    MOV AL, _c@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 19  ( / , r:prueba , 3.0 )
    FLD @cte2
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _r@prueba
    FDIV @cte2
    FSTP @aux6
; 20  ( := , r:prueba , [19] )
    FLD @aux6
    FSTP _r@prueba
; 21  ( + , r:prueba , 0.5 )
    FLD _r@prueba
    FADD @cte3
    FSTP @aux7
; 22  ( := , s:prueba , [21] )
    FLD @aux7
    FSTP _s@prueba
; 23  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 24  ( POUT , s:prueba , - )
    FLD _s@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 25  ( := , a:prueba , 32$s )
    MOV AL, 32
    MOV _a@prueba, AL
; 26  ( POUT , a:prueba , - )
    MOV AL, _a@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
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
