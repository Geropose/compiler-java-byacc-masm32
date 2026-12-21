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
@cad1 db "high", 0
@cad2 db "low", 0
@aux1 db 0
@aux2 db 0
@aux3 db 0
_i@loops db 0
_total@loops db 0

.code
start:

; PROGRAMA PRINCIPAL loops
; 0   ( := , total:loops , 0$s )
    MOV AL, 0
    MOV _total@loops, AL
; 1   ( := , i:loops , 1$s )
    MOV AL, 1
    MOV _i@loops, AL
L0_2:
; 2   ( < , i:loops , 6$s )
    MOV AL, _i@loops
    CMP AL, 6
; 3   ( BF , [2] , [9] )
    JGE L0_9
; 4   ( + , total:loops , i:loops )
    MOV AL, _total@loops
    MOV BL, _i@loops
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 5   ( := , total:loops , [4] )
    MOV AL, @aux1
    MOV _total@loops, AL
; 6   ( + , i:loops , 1$s )
    MOV AL, _i@loops
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux2, AL
; 7   ( := , i:loops , [6] )
    MOV AL, @aux2
    MOV _i@loops, AL
; 8   ( BI , [2] , - )
    JMP L0_2
L0_9:
; 9   ( POUT , total:loops , - )
    MOV AL, _total@loops
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 10  ( := , i:loops , 10$s )
    MOV AL, 10
    MOV _i@loops, AL
L0_11:
; 11  ( > , i:loops , 0$s )
    MOV AL, _i@loops
    CMP AL, 0
; 12  ( BF , [11] , [22] )
    JLE L0_22
; 13  ( > , i:loops , 5$s )
    MOV AL, _i@loops
    CMP AL, 5
; 14  ( BF , [13] , [17] )
    JLE L0_17
; 15  ( POUT , "high" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 16  ( BI , [18] , - )
    JMP L0_18
L0_17:
; 17  ( POUT , "low" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
L0_18:
; 18  ( POUT , i:loops , - )
    MOV AL, _i@loops
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 19  ( - , i:loops , 5$s )
    MOV AL, _i@loops
    MOV BL, 5
    SUB AL, BL
    MOV @aux3, AL
; 20  ( := , i:loops , [19] )
    MOV AL, @aux3
    MOV _i@loops, AL
; 21  ( BI , [11] , - )
    JMP L0_11
L0_22:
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
