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
@aux1 dd 0
@aux2 dd 0
@aux3 db 0
@aux4 db 0
@aux5 dd 0
@aux6 dd 0
@aux7 db 0
_ax@prueba@ca db 0
_bx@prueba@cb db 0
_cx@prueba@cc db 0
_d1@prueba@0 db 0
_d1@prueba@1 db 0
_d1@prueba@2 db 0
_d1@prueba@3 db 0
_d1@prueba@4 db 0
_dx@prueba@cd db 0
@ret_leer@prueba@cb db 0
_n@prueba db 0
@ret_sumar@prueba@cc db 0
_z@prueba@cb@leer db 0
_z@prueba@cc@sumar db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( [] , d1:prueba , 2$s )
    MOV @aux1, OFFSET _d1@prueba@2
; 1   ( := , [0] , 1$s )
    MOV AL, 1
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 2   ( [] , d1:prueba , 4$s )
    MOV @aux2, OFFSET _d1@prueba@4
; 3   ( := , [2] , 99$s )
    MOV AL, 99
    MOV ECX, @aux2
    MOV BYTE PTR [ECX], AL
; 4   ( := , z:prueba:cb:leer , 0$s )
    MOV AL, 0
    MOV _z@prueba@cb@leer, AL
; 5   ( CALL , leer:prueba:cb , d1:prueba )
    MOV AL, _d1@prueba@0
    MOV _dx@prueba@cd, AL
    MOV AL, _d1@prueba@1
    MOV _bx@prueba@cb, AL
    MOV AL, _d1@prueba@2
    MOV _ax@prueba@ca, AL
    MOV AL, _d1@prueba@3
    MOV _cx@prueba@cc, AL
    CALL _leer@prueba@cb
    MOV AL, _dx@prueba@cd
    MOV _d1@prueba@0, AL
    MOV AL, _bx@prueba@cb
    MOV _d1@prueba@1, AL
    MOV AL, _ax@prueba@ca
    MOV _d1@prueba@2, AL
    MOV AL, _cx@prueba@cc
    MOV _d1@prueba@3, AL
    MOV AL, @ret_leer@prueba@cb
    MOV @aux3, AL
; 6   ( := , n:prueba , [5] )
    MOV AL, @aux3
    MOV _n@prueba, AL
; 7   ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 8   ( := , z:prueba:cc:sumar , 5$s )
    MOV AL, 5
    MOV _z@prueba@cc@sumar, AL
; 9   ( CALL , sumar:prueba:cc , d1:prueba )
    MOV AL, _d1@prueba@0
    MOV _dx@prueba@cd, AL
    MOV AL, _d1@prueba@1
    MOV _bx@prueba@cb, AL
    MOV AL, _d1@prueba@2
    MOV _ax@prueba@ca, AL
    MOV AL, _d1@prueba@3
    MOV _cx@prueba@cc, AL
    CALL _sumar@prueba@cc
    MOV AL, _dx@prueba@cd
    MOV _d1@prueba@0, AL
    MOV AL, _bx@prueba@cb
    MOV _d1@prueba@1, AL
    MOV AL, _ax@prueba@ca
    MOV _d1@prueba@2, AL
    MOV AL, _cx@prueba@cc
    MOV _d1@prueba@3, AL
    MOV AL, @ret_sumar@prueba@cc
    MOV @aux4, AL
; 10  ( := , n:prueba , [9] )
    MOV AL, @aux4
    MOV _n@prueba, AL
; 11  ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 12  ( [] , d1:prueba , 2$s )
    MOV @aux5, OFFSET _d1@prueba@2
; 13  ( POUT , [12] , - )
    MOV ECX, @aux5
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 14  ( [] , d1:prueba , 4$s )
    MOV @aux6, OFFSET _d1@prueba@4
; 15  ( POUT , [14] , - )
    MOV ECX, @aux6
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; METODO leer:prueba:cb
_leer@prueba@cb:
; 0   ( RET , ax:prueba:ca , - )
    MOV AL, _ax@prueba@ca
    MOV @ret_leer@prueba@cb, AL
    RET
; 1   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_leer@prueba@cb, AL
    RET

; METODO sumar:prueba:cc
_sumar@prueba@cc:
; 0   ( + , ax:prueba:ca , z:prueba:cc:sumar )
    MOV AL, _ax@prueba@ca
    MOV BL, _z@prueba@cc@sumar
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux7, AL
; 1   ( := , ax:prueba:ca , [0] )
    MOV AL, @aux7
    MOV _ax@prueba@ca, AL
; 2   ( RET , ax:prueba:ca , - )
    MOV AL, _ax@prueba@ca
    MOV @ret_sumar@prueba@cc, AL
    RET
; 3   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_sumar@prueba@cc, AL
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
