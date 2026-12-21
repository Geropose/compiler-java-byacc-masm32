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
@cte2 REAL4 1.5
@cte3 REAL4 2.0
@cte1 REAL4 3.0
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 db 0
_a@prueba db 0
_b@prueba db 0
@ret_f@prueba db 0
_i@prueba db 0
_p@prueba@f db 0
_r@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( * , 6$s , b:prueba )
    MOV AL, 6
    MOV BL, _b@prueba
    IMUL BL
    MOV @aux1, AL
; 1   ( := , a:prueba , [0] )
    MOV AL, @aux1
    MOV _a@prueba, AL
; 2   ( := , a:prueba , 24$s )
    MOV AL, 24
    MOV _a@prueba, AL
; 3   ( := , r:prueba , 3.0 )
    FLD @cte1
    FSTP _r@prueba
; 4   ( + , b:prueba , 1$s )
    MOV AL, _b@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 5   ( := , a:prueba , [4] )
    MOV AL, @aux2
    MOV _a@prueba, AL
; 6   ( := , a:prueba , 8$s )
    MOV AL, 8
    MOV _a@prueba, AL
; 7   ( > , a:prueba , 1$s )
    MOV AL, _a@prueba
    CMP AL, 1
; 8   ( BF , [7] , [11] )
    JLE L0_11
; 9   ( := , a:prueba , 10$s )
    MOV AL, 10
    MOV _a@prueba, AL
; 10  ( BI , [12] , - )
    JMP L0_12
L0_11:
; 11  ( := , a:prueba , 2$s )
    MOV AL, 2
    MOV _a@prueba, AL
L0_12:
; 12  ( := , b:prueba , 5$s )
    MOV AL, 5
    MOV _b@prueba, AL
; 13  ( := , i:prueba , 1$s )
    MOV AL, 1
    MOV _i@prueba, AL
L0_14:
; 14  ( < , i:prueba , 4$s )
    MOV AL, _i@prueba
    CMP AL, 4
; 15  ( BF , [14] , [21] )
    JGE L0_21
; 16  ( + , a:prueba , 4$s )
    MOV AL, _a@prueba
    MOV BL, 4
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 17  ( := , a:prueba , [16] )
    MOV AL, @aux3
    MOV _a@prueba, AL
; 18  ( + , i:prueba , 1$s )
    MOV AL, _i@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 19  ( := , i:prueba , [18] )
    MOV AL, @aux4
    MOV _i@prueba, AL
; 20  ( BI , [14] , - )
    JMP L0_14
L0_21:
; 21  ( := , b:prueba , 7$s )
    MOV AL, 7
    MOV _b@prueba, AL
; 22  ( := , p:prueba:f , 2$s )
    MOV AL, 2
    MOV _p@prueba@f, AL
; 23  ( CALL , f:prueba , - )
    CALL _f@prueba
    MOV AL, @ret_f@prueba
    MOV @aux5, AL
; 24  ( := , a:prueba , [23] )
    MOV AL, @aux5
    MOV _a@prueba, AL
    invoke ExitProcess, 0

; FUNCION f:prueba
_f@prueba:
; 0   ( + , p:prueba:f , 6$s )
    MOV AL, _p@prueba@f
    MOV BL, 6
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux6, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux6
    MOV @ret_f@prueba, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_f@prueba, AL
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
