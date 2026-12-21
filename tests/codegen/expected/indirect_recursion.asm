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
@cad2 db "entra a f con", 0
@cad3 db "entra a g", 0
@cad1 db "termino", 0
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@ret_f@prueba db 0
@ret_g@prueba@f db 0
_m@prueba@f@g db 0
_n@prueba@f db 0
_r@prueba db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , n:prueba:f , 2$s )
    MOV AL, 2
    MOV _n@prueba@f, AL
; 1   ( CALL , f:prueba , - )
    CALL _f@prueba
    MOV AL, @ret_f@prueba
    MOV @aux1, AL
; 2   ( := , r:prueba , [1] )
    MOV AL, @aux1
    MOV _r@prueba, AL
; 3   ( POUT , "termino" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
    invoke ExitProcess, 0

; FUNCION f:prueba
_f@prueba:
; 0   ( POUT , "entra a f con" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
; 1   ( POUT , n:prueba:f , - )
    MOV AL, _n@prueba@f
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 2   ( > , n:prueba:f , 0$s )
    MOV AL, _n@prueba@f
    CMP AL, 0
; 3   ( BF , [2] , [8] )
    JLE L1_8
; 4   ( - , n:prueba:f , 1$s )
    MOV AL, _n@prueba@f
    MOV BL, 1
    SUB AL, BL
    MOV @aux2, AL
; 5   ( := , m:prueba:f:g , [4] )
    MOV AL, @aux2
    MOV _m@prueba@f@g, AL
; 6   ( CALL , g:prueba:f , - )
    CALL _g@prueba@f
    MOV AL, @ret_g@prueba@f
    MOV @aux3, AL
; 7   ( RET , [6] , - )
    MOV AL, @aux3
    MOV @ret_f@prueba, AL
    RET
L1_8:
; 8   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_f@prueba, AL
    RET
; 9   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_f@prueba, AL
    RET

; FUNCION g:prueba:f
_g@prueba@f:
; 0   ( POUT , "entra a g" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad3
; 1   ( := , n:prueba:f , m:prueba:f:g )
    MOV AL, _m@prueba@f@g
    MOV _n@prueba@f, AL
; 2   ( CALL , f:prueba , - )
    CALL _f@prueba
    MOV AL, @ret_f@prueba
    MOV @aux4, AL
; 3   ( RET , [2] , - )
    MOV AL, @aux4
    MOV @ret_g@prueba@f, AL
    RET
; 4   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_g@prueba@f, AL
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
