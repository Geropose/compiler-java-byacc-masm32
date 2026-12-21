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
@cad1 db "resultados auto function", 0
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@ret_duplicar@pruebaautofunc db 0
@ret_evaluar@pruebaautofunc db 0
_n@pruebaautofunc@evaluar db 0
_res1@pruebaautofunc db 0
_res2@pruebaautofunc db 0
_valor@pruebaautofunc@duplicar db 0

.code
start:

; PROGRAMA PRINCIPAL pruebaautofunc
; 0   ( := , n:pruebaautofunc:evaluar , 5$s )
    MOV AL, 5
    MOV _n@pruebaautofunc@evaluar, AL
; 1   ( CALL , evaluar:pruebaautofunc , - )
    CALL _evaluar@pruebaautofunc
    MOV AL, @ret_evaluar@pruebaautofunc
    MOV @aux1, AL
; 2   ( := , res1:pruebaautofunc , [1] )
    MOV AL, @aux1
    MOV _res1@pruebaautofunc, AL
; 3   ( := , valor:pruebaautofunc:duplicar , res1:pruebaautofunc )
    MOV AL, _res1@pruebaautofunc
    MOV _valor@pruebaautofunc@duplicar, AL
; 4   ( CALL , duplicar:pruebaautofunc , - )
    CALL _duplicar@pruebaautofunc
    MOV AL, @ret_duplicar@pruebaautofunc
    MOV @aux2, AL
; 5   ( := , res2:pruebaautofunc , [4] )
    MOV AL, @aux2
    MOV _res2@pruebaautofunc, AL
; 6   ( POUT , "resultados auto function" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 7   ( POUT , res2:pruebaautofunc , - )
    MOV AL, _res2@pruebaautofunc
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; FUNCION AUTO evaluar:pruebaautofunc
_evaluar@pruebaautofunc:
; 0   ( > , n:pruebaautofunc:evaluar , 0$s )
    MOV AL, _n@pruebaautofunc@evaluar
    CMP AL, 0
; 1   ( BF , [0] , [5] )
    JLE L1_5
; 2   ( * , n:pruebaautofunc:evaluar , 2$s )
    MOV AL, _n@pruebaautofunc@evaluar
    MOV BL, 2
    IMUL BL
    MOV @aux3, AL
; 3   ( RET , [2] , - )
    MOV AL, @aux3
    MOV @ret_evaluar@pruebaautofunc, AL
    RET
; 4   ( BI , [6] , - )
    JMP L1_6
L1_5:
; 5   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_evaluar@pruebaautofunc, AL
    RET
L1_6:
; 6   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_evaluar@pruebaautofunc, AL
    RET

; FUNCION AUTO duplicar:pruebaautofunc
_duplicar@pruebaautofunc:
; 0   ( + , valor:pruebaautofunc:duplicar , valor:pruebaautofunc:duplicar )
    MOV AL, _valor@pruebaautofunc@duplicar
    MOV BL, _valor@pruebaautofunc@duplicar
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux4
    MOV @ret_duplicar@pruebaautofunc, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_duplicar@pruebaautofunc, AL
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
