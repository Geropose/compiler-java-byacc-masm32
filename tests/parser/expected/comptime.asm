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
@cad1 db "dentro del limite comptime", 0
@aux1 db 0
_actual@pruebacomptime db 0
_res@pruebacomptime db 0

.code
start:

; PROGRAMA PRINCIPAL pruebacomptime
; 0   ( := , actual:pruebacomptime , 25$s )
    MOV AL, 25
    MOV _actual@pruebacomptime, AL
; 1   ( <= , actual:pruebacomptime , 100$s )
    MOV AL, _actual@pruebacomptime
    CMP AL, 100
; 2   ( BF , [1] , [6] )
    JG L0_6
; 3   ( + , actual:pruebacomptime , 10$s )
    MOV AL, _actual@pruebacomptime
    MOV BL, 10
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 4   ( := , res:pruebacomptime , [3] )
    MOV AL, @aux1
    MOV _res@pruebacomptime, AL
; 5   ( POUT , "dentro del limite comptime" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_6:
; 6   ( POUT , res:pruebacomptime , - )
    MOV AL, _res@pruebacomptime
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
