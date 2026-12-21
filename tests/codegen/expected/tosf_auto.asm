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
@cad1 db "b es negativo", 0
@cte2 REAL4 0.0
@cte1 REAL4 2.0
@cte3 REAL4 4.0
@aux1 REAL4 0.0
@aux10 db 0
@aux11 REAL4 0.0
@aux12 REAL4 0.0
@aux13 REAL4 0.0
@aux14 REAL4 0.0
@aux15 REAL4 0.0
@aux16 db 0
@aux17 db 0
@aux2 db 0
@aux3 db 0
@aux4 REAL4 0.0
@aux5 REAL4 0.0
@aux6 REAL4 0.0
@aux7 REAL4 0.0
@aux8 REAL4 0.0
@aux9 db 0
_a@prueba db 0
_b@prueba db 0
@ret_escala@prueba REAL4 0.0
_n@prueba@escala db 0
_n@prueba@siguiente db 0
_r@prueba REAL4 0.0
@ret_siguiente@prueba db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , a:prueba , 7$s )
    MOV AL, 7
    MOV _a@prueba, AL
; 1   ( := , b:prueba , -3$s )
    MOV AL, -3
    MOV _b@prueba, AL
; 2   ( TOSF , a:prueba , - )
    MOV AL, _a@prueba
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux1
; 3   ( := , r:prueba , [2] )
    FLD @aux1
    FSTP _r@prueba
; 4   ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 5   ( * , b:prueba , 2$s )
    MOV AL, _b@prueba
    MOV BL, 2
    IMUL BL
    MOV @aux2, AL
; 6   ( + , a:prueba , [5] )
    MOV AL, _a@prueba
    MOV BL, @aux2
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 7   ( TOSF , [6] , - )
    MOV AL, @aux3
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux4
; 8   ( / , [7] , 2.0 )
    FLD @cte1
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD @aux4
    FDIV @cte1
    FSTP @aux5
; 9   ( := , r:prueba , [8] )
    FLD @aux5
    FSTP _r@prueba
; 10  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 11  ( TOSF , b:prueba , - )
    MOV AL, _b@prueba
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux6
; 12  ( < , [11] , 0.0 )
    FLD @aux6
    FCOMP @cte2
    FSTSW AX
    SAHF
; 13  ( BF , [12] , [15] )
    JAE L0_15
; 14  ( POUT , "b es negativo" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_15:
; 15  ( := , n:prueba:escala , a:prueba )
    MOV AL, _a@prueba
    MOV _n@prueba@escala, AL
; 16  ( CALL , escala:prueba , - )
    CALL _escala@prueba
    FLD @ret_escala@prueba
    FSTP @aux7
; 17  ( := , r:prueba , [16] )
    FLD @aux7
    FSTP _r@prueba
; 18  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 19  ( := , n:prueba:escala , 20$s )
    MOV AL, 20
    MOV _n@prueba@escala, AL
; 20  ( CALL , escala:prueba , - )
    CALL _escala@prueba
    FLD @ret_escala@prueba
    FSTP @aux8
; 21  ( := , r:prueba , [20] )
    FLD @aux8
    FSTP _r@prueba
; 22  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 23  ( := , n:prueba:siguiente , a:prueba )
    MOV AL, _a@prueba
    MOV _n@prueba@siguiente, AL
; 24  ( CALL , siguiente:prueba , - )
    CALL _siguiente@prueba
    MOV AL, @ret_siguiente@prueba
    MOV @aux9, AL
; 25  ( := , a:prueba , [24] )
    MOV AL, @aux9
    MOV _a@prueba, AL
; 26  ( POUT , a:prueba , - )
    MOV AL, _a@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 27  ( := , n:prueba:siguiente , b:prueba )
    MOV AL, _b@prueba
    MOV _n@prueba@siguiente, AL
; 28  ( CALL , siguiente:prueba , - )
    CALL _siguiente@prueba
    MOV AL, @ret_siguiente@prueba
    MOV @aux10, AL
; 29  ( TOSF , [28] , - )
    MOV AL, @aux10
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux11
; 30  ( := , n:prueba:escala , b:prueba )
    MOV AL, _b@prueba
    MOV _n@prueba@escala, AL
; 31  ( CALL , escala:prueba , - )
    CALL _escala@prueba
    FLD @ret_escala@prueba
    FSTP @aux12
; 32  ( * , [29] , [31] )
    FLD @aux11
    FMUL @aux12
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux13
; 33  ( := , r:prueba , [32] )
    FLD @aux13
    FSTP _r@prueba
; 34  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
    invoke ExitProcess, 0

; FUNCION AUTO escala:prueba
_escala@prueba:
; 0   ( > , n:prueba:escala , 10$s )
    MOV AL, _n@prueba@escala
    CMP AL, 10
; 1   ( BF , [0] , [5] )
    JLE L1_5
; 2   ( TOSF , n:prueba:escala , - )
    MOV AL, _n@prueba@escala
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux14
; 3   ( / , [2] , 4.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD @aux14
    FDIV @cte3
    FSTP @aux15
; 4   ( RET , [3] , - )
    FLD @aux15
    FSTP @ret_escala@prueba
    RET
L1_5:
; 5   ( * , n:prueba:escala , 2$s )
    MOV AL, _n@prueba@escala
    MOV BL, 2
    IMUL BL
    MOV @aux16, AL
; 6   ( RET , [5] , - )
    MOV AL, @aux16
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @ret_escala@prueba
    RET
; 7   ( RET , 0.0 , - )
    FLD @cte2
    FSTP @ret_escala@prueba
    RET

; FUNCION AUTO siguiente:prueba
_siguiente@prueba:
; 0   ( + , n:prueba:siguiente , 1$s )
    MOV AL, _n@prueba@siguiente
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux17, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux17
    MOV @ret_siguiente@prueba, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_siguiente@prueba, AL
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
