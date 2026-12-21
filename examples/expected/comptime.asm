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
_area@folding db 0
_x@folding db 0

.code
start:

; PROGRAMA PRINCIPAL folding
; 0   ( := , area:folding , 18$s )
    MOV AL, 18
    MOV _area@folding, AL
; 1   ( POUT , area:folding , - )
    MOV AL, _area@folding
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 2   ( POUT , 5$s , - )
    MOV AL, 5
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 3   ( := , x:folding , 3$s )
    MOV AL, 3
    MOV _x@folding, AL
; 4   ( + , x:folding , 5$s )
    MOV AL, _x@folding
    MOV BL, 5
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 5   ( := , area:folding , [4] )
    MOV AL, @aux1
    MOV _area@folding, AL
; 6   ( POUT , x:folding , - )
    MOV AL, _x@folding
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 7   ( POUT , area:folding , - )
    MOV AL, _area@folding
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
