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
@cad1 db "adding 100 and 100", 0
@cad2 db "this line is never printed", 0
@aux1 db 0
_a@overflow db 0
_b@overflow db 0

.code
start:

; PROGRAMA PRINCIPAL overflow
; 0   ( := , a:overflow , 100$s )
    MOV AL, 100
    MOV _a@overflow, AL
; 1   ( := , b:overflow , 100$s )
    MOV AL, 100
    MOV _b@overflow, AL
; 2   ( POUT , "adding 100 and 100" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 3   ( + , a:overflow , b:overflow )
    MOV AL, _a@overflow
    MOV BL, _b@overflow
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 4   ( POUT , [3] , - )
    MOV AL, @aux1
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 5   ( POUT , "this line is never printed" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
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
