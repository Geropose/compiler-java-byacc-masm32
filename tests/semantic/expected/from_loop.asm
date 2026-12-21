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
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 db 0
@aux7 db 0
@aux8 db 0
@aux9 db 0
_i@prueba db 0
_j@prueba db 0
_k@prueba db 0
_suma@prueba db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , suma:prueba , 0$s )
    MOV AL, 0
    MOV _suma@prueba, AL
; 1   ( := , i:prueba , 1$s )
    MOV AL, 1
    MOV _i@prueba, AL
L0_2:
; 2   ( < , i:prueba , 10$s )
    MOV AL, _i@prueba
    CMP AL, 10
; 3   ( BF , [2] , [9] )
    JGE L0_9
; 4   ( + , suma:prueba , i:prueba )
    MOV AL, _suma@prueba
    MOV BL, _i@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 5   ( := , suma:prueba , [4] )
    MOV AL, @aux1
    MOV _suma@prueba, AL
; 6   ( + , i:prueba , 1$s )
    MOV AL, _i@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 7   ( := , i:prueba , [6] )
    MOV AL, @aux2
    MOV _i@prueba, AL
; 8   ( BI , [2] , - )
    JMP L0_2
L0_9:
; 9   ( := , j:prueba , 10$s )
    MOV AL, 10
    MOV _j@prueba, AL
L0_10:
; 10  ( > , j:prueba , 0$s )
    MOV AL, _j@prueba
    CMP AL, 0
; 11  ( BF , [10] , [18] )
    JLE L0_18
; 12  ( - , suma:prueba , j:prueba )
    MOV AL, _suma@prueba
    MOV BL, _j@prueba
    SUB AL, BL
    MOV @aux3, AL
; 13  ( := , suma:prueba , [12] )
    MOV AL, @aux3
    MOV _suma@prueba, AL
; 14  ( POUT , j:prueba , - )
    MOV AL, _j@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 15  ( - , j:prueba , 2$s )
    MOV AL, _j@prueba
    MOV BL, 2
    SUB AL, BL
    MOV @aux4, AL
; 16  ( := , j:prueba , [15] )
    MOV AL, @aux4
    MOV _j@prueba, AL
; 17  ( BI , [10] , - )
    JMP L0_10
L0_18:
; 18  ( := , k:prueba , -5$s )
    MOV AL, -5
    MOV _k@prueba, AL
L0_19:
; 19  ( < , k:prueba , 5$s )
    MOV AL, _k@prueba
    CMP AL, 5
; 20  ( BF , [19] , [25] )
    JGE L0_25
; 21  ( POUT , k:prueba , - )
    MOV AL, _k@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 22  ( + , k:prueba , 3$s )
    MOV AL, _k@prueba
    MOV BL, 3
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux5, AL
; 23  ( := , k:prueba , [22] )
    MOV AL, @aux5
    MOV _k@prueba, AL
; 24  ( BI , [19] , - )
    JMP L0_19
L0_25:
; 25  ( := , i:prueba , 0$s )
    MOV AL, 0
    MOV _i@prueba, AL
L0_26:
; 26  ( < , i:prueba , 3$s )
    MOV AL, _i@prueba
    CMP AL, 3
; 27  ( BF , [26] , [40] )
    JGE L0_40
; 28  ( := , j:prueba , 3$s )
    MOV AL, 3
    MOV _j@prueba, AL
L0_29:
; 29  ( > , j:prueba , 0$s )
    MOV AL, _j@prueba
    CMP AL, 0
; 30  ( BF , [29] , [37] )
    JLE L0_37
; 31  ( * , i:prueba , j:prueba )
    MOV AL, _i@prueba
    MOV BL, _j@prueba
    IMUL BL
    MOV @aux6, AL
; 32  ( + , suma:prueba , [31] )
    MOV AL, _suma@prueba
    MOV BL, @aux6
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux7, AL
; 33  ( := , suma:prueba , [32] )
    MOV AL, @aux7
    MOV _suma@prueba, AL
; 34  ( - , j:prueba , 1$s )
    MOV AL, _j@prueba
    MOV BL, 1
    SUB AL, BL
    MOV @aux8, AL
; 35  ( := , j:prueba , [34] )
    MOV AL, @aux8
    MOV _j@prueba, AL
; 36  ( BI , [29] , - )
    JMP L0_29
L0_37:
; 37  ( + , i:prueba , 1$s )
    MOV AL, _i@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux9, AL
; 38  ( := , i:prueba , [37] )
    MOV AL, @aux9
    MOV _i@prueba, AL
; 39  ( BI , [26] , - )
    JMP L0_26
L0_40:
; 40  ( POUT , suma:prueba , - )
    MOV AL, _suma@prueba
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
