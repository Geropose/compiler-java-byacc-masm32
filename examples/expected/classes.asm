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
@aux10 db 0
@aux2 dd 0
@aux3 db 0
@aux4 dd 0
@aux5 dd 0
@aux6 dd 0
@aux7 db 0
@aux8 dd 0
@aux9 dd 0
_a@classes@0 db 0
_a@classes@1 db 0
@ret_add@classes@counter db 0
_amount@classes@counter@add db 0
_b@classes@0 db 0
_b@classes@1 db 0
_limit@classes@counter db 0
_n@classes db 0
_t@classes@0 db 0
_t@classes@1 db 0
_t@classes@2 db 0
_tag@classes@tagged db 0
_value@classes@counter db 0

.code
start:

; PROGRAMA PRINCIPAL classes
; 0   ( [] , a:classes , 0$s )
    MOV @aux1, OFFSET _a@classes@0
; 1   ( := , [0] , 10$s )
    MOV AL, 10
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 2   ( [] , a:classes , 1$s )
    MOV @aux2, OFFSET _a@classes@1
; 3   ( := , [2] , 100$s )
    MOV AL, 100
    MOV ECX, @aux2
    MOV BYTE PTR [ECX], AL
; 4   ( := , amount:classes:counter:add , 5$s )
    MOV AL, 5
    MOV _amount@classes@counter@add, AL
; 5   ( CALL , add:classes:counter , a:classes )
    MOV AL, _a@classes@0
    MOV _value@classes@counter, AL
    MOV AL, _a@classes@1
    MOV _limit@classes@counter, AL
    CALL _add@classes@counter
    MOV AL, _value@classes@counter
    MOV _a@classes@0, AL
    MOV AL, _limit@classes@counter
    MOV _a@classes@1, AL
    MOV AL, @ret_add@classes@counter
    MOV @aux3, AL
; 6   ( := , n:classes , [5] )
    MOV AL, @aux3
    MOV _n@classes, AL
; 7   ( POUT , n:classes , - )
    MOV AL, _n@classes
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 8   ( := , b:classes , a:classes )
    MOV AL, _a@classes@0
    MOV _b@classes@0, AL
    MOV AL, _a@classes@1
    MOV _b@classes@1, AL
; 9   ( [] , b:classes , 0$s )
    MOV @aux4, OFFSET _b@classes@0
; 10  ( POUT , [9] , - )
    MOV ECX, @aux4
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 11  ( [] , t:classes , 0$s )
    MOV @aux5, OFFSET _t@classes@0
; 12  ( := , [11] , 7$s )
    MOV AL, 7
    MOV ECX, @aux5
    MOV BYTE PTR [ECX], AL
; 13  ( [] , t:classes , 1$s )
    MOV @aux6, OFFSET _t@classes@1
; 14  ( := , [13] , 1$s )
    MOV AL, 1
    MOV ECX, @aux6
    MOV BYTE PTR [ECX], AL
; 15  ( := , amount:classes:counter:add , 2$s )
    MOV AL, 2
    MOV _amount@classes@counter@add, AL
; 16  ( CALL , add:classes:counter , t:classes )
    MOV AL, _t@classes@0
    MOV _tag@classes@tagged, AL
    MOV AL, _t@classes@1
    MOV _value@classes@counter, AL
    MOV AL, _t@classes@2
    MOV _limit@classes@counter, AL
    CALL _add@classes@counter
    MOV AL, _tag@classes@tagged
    MOV _t@classes@0, AL
    MOV AL, _value@classes@counter
    MOV _t@classes@1, AL
    MOV AL, _limit@classes@counter
    MOV _t@classes@2, AL
    MOV AL, @ret_add@classes@counter
    MOV @aux7, AL
; 17  ( := , n:classes , [16] )
    MOV AL, @aux7
    MOV _n@classes, AL
; 18  ( [] , t:classes , 0$s )
    MOV @aux8, OFFSET _t@classes@0
; 19  ( POUT , [18] , - )
    MOV ECX, @aux8
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 20  ( [] , t:classes , 1$s )
    MOV @aux9, OFFSET _t@classes@1
; 21  ( POUT , [20] , - )
    MOV ECX, @aux9
    MOV AL, BYTE PTR [ECX]
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; METODO add:classes:counter
_add@classes@counter:
; 0   ( + , value:classes:counter , amount:classes:counter:add )
    MOV AL, _value@classes@counter
    MOV BL, _amount@classes@counter@add
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux10, AL
; 1   ( := , value:classes:counter , [0] )
    MOV AL, @aux10
    MOV _value@classes@counter, AL
; 2   ( RET , value:classes:counter , - )
    MOV AL, _value@classes@counter
    MOV @ret_add@classes@counter, AL
    RET
; 3   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_add@classes@counter, AL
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
