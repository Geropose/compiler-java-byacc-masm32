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
@cad1 db "atributo r1 menor", 0
@aux1 dd 0
@aux10 dd 0
@aux11 db 0
@aux12 dd 0
@aux13 dd 0
@aux2 dd 0
@aux3 dd 0
@aux4 dd 0
@aux5 dd 0
@aux6 db 0
@aux7 dd 0
@aux8 dd 0
@aux9 db 0
_dato1@pruebaaccesoposicional@registro db 0
_dato2@pruebaaccesoposicional@registro db 0
_dato3@pruebaaccesoposicional@registro db 0
_idx@pruebaaccesoposicional db 0
_r1@pruebaaccesoposicional@0 db 0
_r1@pruebaaccesoposicional@1 db 0
_r1@pruebaaccesoposicional@2 db 0
_r2@pruebaaccesoposicional@0 db 0
_r2@pruebaaccesoposicional@1 db 0
_r2@pruebaaccesoposicional@2 db 0
_total@pruebaaccesoposicional db 0

.code
start:

; PROGRAMA PRINCIPAL pruebaaccesoposicional
; 0   ( := , idx:pruebaaccesoposicional , 1$s )
    MOV AL, 1
    MOV _idx@pruebaaccesoposicional, AL
; 1   ( [] , r1:pruebaaccesoposicional , 0$s )
    MOV @aux1, OFFSET _r1@pruebaaccesoposicional@0
; 2   ( := , [1] , 10$s )
    MOV AL, 10
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 3   ( [] , r1:pruebaaccesoposicional , 1$s )
    MOV @aux2, OFFSET _r1@pruebaaccesoposicional@1
; 4   ( := , [3] , 20$s )
    MOV AL, 20
    MOV ECX, @aux2
    MOV BYTE PTR [ECX], AL
; 5   ( [] , r2:pruebaaccesoposicional , 0$s )
    MOV @aux3, OFFSET _r2@pruebaaccesoposicional@0
; 6   ( := , [5] , 30$s )
    MOV AL, 30
    MOV ECX, @aux3
    MOV BYTE PTR [ECX], AL
; 7   ( [] , r1:pruebaaccesoposicional , idx:pruebaaccesoposicional )
    MOVSX EAX, _idx@pruebaaccesoposicional
    IMUL EAX, EAX, 1
    ADD EAX, OFFSET _r1@pruebaaccesoposicional@0
    MOV @aux4, EAX
; 8   ( [] , r2:pruebaaccesoposicional , 0$s )
    MOV @aux5, OFFSET _r2@pruebaaccesoposicional@0
; 9   ( + , [8] , 5$s )
    MOV ECX, @aux5
    MOV AL, BYTE PTR [ECX]
    MOV BL, 5
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux6, AL
; 10  ( := , [7] , [9] )
    MOV AL, @aux6
    MOV ECX, @aux4
    MOV BYTE PTR [ECX], AL
; 11  ( [] , r1:pruebaaccesoposicional , 0$s )
    MOV @aux7, OFFSET _r1@pruebaaccesoposicional@0
; 12  ( [] , r1:pruebaaccesoposicional , 1$s )
    MOV @aux8, OFFSET _r1@pruebaaccesoposicional@1
; 13  ( + , [11] , [12] )
    MOV ECX, @aux7
    MOV AL, BYTE PTR [ECX]
    MOV ECX, @aux8
    MOV BL, BYTE PTR [ECX]
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux9, AL
; 14  ( [] , r2:pruebaaccesoposicional , 0$s )
    MOV @aux10, OFFSET _r2@pruebaaccesoposicional@0
; 15  ( + , [13] , [14] )
    MOV AL, @aux9
    MOV ECX, @aux10
    MOV BL, BYTE PTR [ECX]
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux11, AL
; 16  ( := , total:pruebaaccesoposicional , [15] )
    MOV AL, @aux11
    MOV _total@pruebaaccesoposicional, AL
; 17  ( [] , r1:pruebaaccesoposicional , 0$s )
    MOV @aux12, OFFSET _r1@pruebaaccesoposicional@0
; 18  ( [] , r2:pruebaaccesoposicional , 0$s )
    MOV @aux13, OFFSET _r2@pruebaaccesoposicional@0
; 19  ( < , [17] , [18] )
    MOV ECX, @aux12
    MOV AL, BYTE PTR [ECX]
    MOV ECX, @aux13
    CMP AL, BYTE PTR [ECX]
; 20  ( BF , [19] , [22] )
    JGE L0_22
; 21  ( POUT , "atributo r1 menor" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_22:
; 22  ( POUT , total:pruebaaccesoposicional , - )
    MOV AL, _total@pruebaaccesoposicional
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
