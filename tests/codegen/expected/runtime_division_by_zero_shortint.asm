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
@cad2 db "NO: despues del error", 0
@cad1 db "ahora 10 / 0", 0
@aux1 db 0
@aux2 db 0
_a@prueba db 0
_b@prueba db 0
_c@prueba db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , a:prueba , 10$s )
    MOV AL, 10
    MOV _a@prueba, AL
; 1   ( := , b:prueba , 2$s )
    MOV AL, 2
    MOV _b@prueba, AL
; 2   ( / , a:prueba , b:prueba )
    MOV AL, _a@prueba
    CBW
    CWD
    MOV BL, _b@prueba
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux1, AL
; 3   ( := , c:prueba , [2] )
    MOV AL, @aux1
    MOV _c@prueba, AL
; 4   ( POUT , c:prueba , - )
    MOV AL, _c@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 5   ( := , b:prueba , 0$s )
    MOV AL, 0
    MOV _b@prueba, AL
; 6   ( POUT , "ahora 10 / 0" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 7   ( / , a:prueba , b:prueba )
    MOV AL, _a@prueba
    CBW
    CWD
    MOV BL, _b@prueba
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux2, AL
; 8   ( := , c:prueba , [7] )
    MOV AL, @aux2
    MOV _c@prueba, AL
; 9   ( POUT , "NO: despues del error" , - )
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
