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
@cte3 REAL4 0.0
@cte1 REAL4 3.0
@cte2 REAL4 3.1
@aux1 REAL4 0.0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 REAL4 0.0
@aux7 db 0
_a@prueba db 0
_b@prueba db 0
_c@prueba db 0
_d@prueba db 0
_e@prueba db 0
@ret_f@prueba REAL4 0.0
_p@prueba@f REAL4 0.0
_r@prueba REAL4 0.0
_s@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , b:prueba , 2$s )
    MOV AL, 2
    MOV _b@prueba, AL
; 1   ( := , a:prueba , b:prueba )
    MOV AL, _b@prueba
    MOV _a@prueba, AL
; 2   ( := , r:prueba , 3.0 )
    FLD @cte1
    FSTP _r@prueba
; 3   ( := , p:prueba:f , r:prueba )
    FLD _r@prueba
    FSTP _p@prueba@f
; 4   ( CALL , f:prueba , - )
    CALL _f@prueba
    FLD @ret_f@prueba
    FSTP @aux1
; 5   ( := , s:prueba , [4] )
    FLD @aux1
    FSTP _s@prueba
; 6   ( + , c:prueba , d:prueba )
    MOV AL, _c@prueba
    MOV BL, _d@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 7   ( := , b:prueba , [6] )
    MOV AL, @aux2
    MOV _b@prueba, AL
; 8   ( / , c:prueba , 3$s )
    MOV AL, _c@prueba
    CBW
    CWD
    MOV BL, 3
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux3, AL
; 9   ( := , e:prueba , [8] )
    MOV AL, @aux3
    MOV _e@prueba, AL
; 10  ( * , b:prueba , e:prueba )
    MOV AL, _b@prueba
    MOV BL, _e@prueba
    IMUL BL
    MOV @aux4, AL
; 11  ( := , a:prueba , [10] )
    MOV AL, @aux4
    MOV _a@prueba, AL
; 12  ( + , 2$s , d:prueba )
    MOV AL, 2
    MOV BL, _d@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux5, AL
; 13  ( := , b:prueba , [12] )
    MOV AL, @aux5
    MOV _b@prueba, AL
; 14  ( := , a:prueba , b:prueba )
    MOV AL, _b@prueba
    MOV _a@prueba, AL
; 15  ( := , a:prueba , 3$s )
    MOV AL, 3
    MOV _a@prueba, AL
; 16  ( == , a:prueba , 3$s )
    MOV AL, _a@prueba
    CMP AL, 3
; 17  ( BF , [16] , [19] )
    JNE L0_19
; 18  ( := , a:prueba , 1$s )
    MOV AL, 1
    MOV _a@prueba, AL
L0_19:
; 19  ( := , a:prueba , b:prueba )
    MOV AL, _b@prueba
    MOV _a@prueba, AL
; 20  ( != , a:prueba , 3$s )
    MOV AL, _a@prueba
    CMP AL, 3
; 21  ( BF , [20] , [23] )
    JE L0_23
; 22  ( := , a:prueba , 2$s )
    MOV AL, 2
    MOV _a@prueba, AL
L0_23:
; 23  ( + , s:prueba , s:prueba )
    FLD _s@prueba
    FADD _s@prueba
    FSTP @aux6
; 24  ( := , r:prueba , [23] )
    FLD @aux6
    FSTP _r@prueba
; 25  ( == , r:prueba , 3.1 )
    FLD _r@prueba
    FCOMP @cte2
    FSTSW AX
    SAHF
; 26  ( BF , [25] , [28] )
    JNE L0_28
; 27  ( := , a:prueba , 3$s )
    MOV AL, 3
    MOV _a@prueba, AL
L0_28:
; 28  ( := , c:prueba , 4$s )
    MOV AL, 4
    MOV _c@prueba, AL
; 29  ( + , b:prueba , c:prueba )
    MOV AL, _b@prueba
    MOV BL, _c@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux7, AL
; 30  ( := , a:prueba , [29] )
    MOV AL, @aux7
    MOV _a@prueba, AL
    invoke ExitProcess, 0

; FUNCION f:prueba
_f@prueba:
; 0   ( RET , p:prueba:f , - )
    FLD _p@prueba@f
    FSTP @ret_f@prueba
    RET
; 1   ( RET , 0.0 , - )
    FLD @cte3
    FSTP @ret_f@prueba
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
