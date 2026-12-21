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
@cad1 db "six times seven is", 0
@aux1 db 0
_a@hello db 0
_b@hello db 0

.code
start:

; PROGRAMA PRINCIPAL hello
; 0   ( := , a:hello , 6$s )
    MOV AL, 6
    MOV _a@hello, AL
; 1   ( := , b:hello , 7$s )
    MOV AL, 7
    MOV _b@hello, AL
; 2   ( POUT , "six times seven is" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 3   ( * , a:hello , b:hello )
    MOV AL, _a@hello
    MOV BL, _b@hello
    IMUL BL
    MOV @aux1, AL
; 4   ( POUT , [3] , - )
    MOV AL, @aux1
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
