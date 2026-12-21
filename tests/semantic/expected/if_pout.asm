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
@cad2 db "iguales", 0
@cad1 db "menor o igual", 0
@aux1 db 0
_a@prueba db 0
_b@prueba db 0
@ret_maximo@prueba db 0
_x@prueba@maximo db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , a:prueba , 1$s )
    MOV AL, 1
    MOV _a@prueba, AL
; 1   ( < , a:prueba , b:prueba )
    MOV AL, _a@prueba
    CMP AL, _b@prueba
; 2   ( BF , [1] , [9] )
    JGE L0_9
; 3   ( > , b:prueba , 10$s )
    MOV AL, _b@prueba
    CMP AL, 10
; 4   ( BF , [3] , [6] )
    JLE L0_6
; 5   ( := , b:prueba , 10$s )
    MOV AL, 10
    MOV _b@prueba, AL
L0_6:
; 6   ( + , a:prueba , b:prueba )
    MOV AL, _a@prueba
    MOV BL, _b@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 7   ( POUT , [6] , - )
    MOV AL, @aux1
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 8   ( BI , [10] , - )
    JMP L0_10
L0_9:
; 9   ( POUT , "menor o igual" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_10:
; 10  ( POUT , b:prueba , - )
    MOV AL, _b@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; FUNCION maximo:prueba
_maximo@prueba:
; 0   ( > , x:prueba:maximo , a:prueba )
    MOV AL, _x@prueba@maximo
    CMP AL, _a@prueba
; 1   ( BF , [0] , [4] )
    JLE L1_4
; 2   ( := , a:prueba , x:prueba:maximo )
    MOV AL, _x@prueba@maximo
    MOV _a@prueba, AL
; 3   ( BI , [7] , - )
    JMP L1_7
L1_4:
; 4   ( == , x:prueba:maximo , a:prueba )
    MOV AL, _x@prueba@maximo
    CMP AL, _a@prueba
; 5   ( BF , [4] , [7] )
    JNE L1_7
; 6   ( POUT , "iguales" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
L1_7:
; 7   ( RET , a:prueba , - )
    MOV AL, _a@prueba
    MOV @ret_maximo@prueba, AL
    RET
; 8   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_maximo@prueba, AL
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
