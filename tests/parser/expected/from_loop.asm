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
@cad1 db "fin de bucles from", 0
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
_i@pruebafrom db 0
_suma@pruebafrom db 0
_total@pruebafrom db 0

.code
start:

; PROGRAMA PRINCIPAL pruebafrom
; 0   ( := , suma:pruebafrom , 0$s )
    MOV AL, 0
    MOV _suma@pruebafrom, AL
; 1   ( := , total:pruebafrom , 0$s )
    MOV AL, 0
    MOV _total@pruebafrom, AL
; 2   ( := , i:pruebafrom , 1$s )
    MOV AL, 1
    MOV _i@pruebafrom, AL
L0_3:
; 3   ( < , i:pruebafrom , 10$s )
    MOV AL, _i@pruebafrom
    CMP AL, 10
; 4   ( BF , [3] , [10] )
    JGE L0_10
; 5   ( + , suma:pruebafrom , i:pruebafrom )
    MOV AL, _suma@pruebafrom
    MOV BL, _i@pruebafrom
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 6   ( := , suma:pruebafrom , [5] )
    MOV AL, @aux1
    MOV _suma@pruebafrom, AL
; 7   ( + , i:pruebafrom , 1$s )
    MOV AL, _i@pruebafrom
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 8   ( := , i:pruebafrom , [7] )
    MOV AL, @aux2
    MOV _i@pruebafrom, AL
; 9   ( BI , [3] , - )
    JMP L0_3
L0_10:
; 10  ( := , i:pruebafrom , -5$s )
    MOV AL, -5
    MOV _i@pruebafrom, AL
L0_11:
; 11  ( < , i:pruebafrom , 5$s )
    MOV AL, _i@pruebafrom
    CMP AL, 5
; 12  ( BF , [11] , [19] )
    JGE L0_19
; 13  ( + , total:pruebafrom , i:pruebafrom )
    MOV AL, _total@pruebafrom
    MOV BL, _i@pruebafrom
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 14  ( := , total:pruebafrom , [13] )
    MOV AL, @aux3
    MOV _total@pruebafrom, AL
; 15  ( POUT , i:pruebafrom , - )
    MOV AL, _i@pruebafrom
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 16  ( + , i:pruebafrom , 2$s )
    MOV AL, _i@pruebafrom
    MOV BL, 2
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 17  ( := , i:pruebafrom , [16] )
    MOV AL, @aux4
    MOV _i@pruebafrom, AL
; 18  ( BI , [11] , - )
    JMP L0_11
L0_19:
; 19  ( POUT , "fin de bucles from" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 20  ( + , suma:pruebafrom , total:pruebafrom )
    MOV AL, _suma@pruebafrom
    MOV BL, _total@pruebafrom
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux5, AL
; 21  ( POUT , [20] , - )
    MOV AL, @aux5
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
