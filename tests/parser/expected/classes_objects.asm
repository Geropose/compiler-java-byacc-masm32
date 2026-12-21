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
@cad1 db "metodo ejecutado con exito", 0
@cte2 REAL4 0.0
@cte1 REAL4 1.5
@aux1 dd 0
@aux2 db 0
@aux3 REAL4 0.0
@aux4 db 0
@aux5 REAL4 0.0
_c1@pruebaclases@0 db 0
_c1@pruebaclases@1 REAL4 0.0
_c2@pruebaclases@0 db 0
_c2@pruebaclases@1 REAL4 0.0
_escala@pruebaclases@contador REAL4 0.0
_factor@pruebaclases@contador@obtenerescala REAL4 0.0
_factorizado@pruebaclases REAL4 0.0
@ret_incrementar@pruebaclases@contador db 0
_nuevo@pruebaclases db 0
@ret_obtenerescala@pruebaclases@contador REAL4 0.0
_paso@pruebaclases@contador@incrementar db 0
_valor@pruebaclases@contador db 0

.code
start:

; PROGRAMA PRINCIPAL pruebaclases
; 0   ( [] , c1:pruebaclases , 0$s )
    MOV @aux1, OFFSET _c1@pruebaclases@0
; 1   ( := , [0] , 10$s )
    MOV AL, 10
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 2   ( := , paso:pruebaclases:contador:incrementar , 5$s )
    MOV AL, 5
    MOV _paso@pruebaclases@contador@incrementar, AL
; 3   ( CALL , incrementar:pruebaclases:contador , c1:pruebaclases )
    MOV AL, _c1@pruebaclases@0
    MOV _valor@pruebaclases@contador, AL
    FLD _c1@pruebaclases@1
    FSTP _escala@pruebaclases@contador
    CALL _incrementar@pruebaclases@contador
    MOV AL, _valor@pruebaclases@contador
    MOV _c1@pruebaclases@0, AL
    FLD _escala@pruebaclases@contador
    FSTP _c1@pruebaclases@1
    MOV AL, @ret_incrementar@pruebaclases@contador
    MOV @aux2, AL
; 4   ( := , nuevo:pruebaclases , [3] )
    MOV AL, @aux2
    MOV _nuevo@pruebaclases, AL
; 5   ( := , factor:pruebaclases:contador:obtenerescala , 1.5 )
    FLD @cte1
    FSTP _factor@pruebaclases@contador@obtenerescala
; 6   ( CALL , obtenerescala:pruebaclases:contador , c1:pruebaclases )
    MOV AL, _c1@pruebaclases@0
    MOV _valor@pruebaclases@contador, AL
    FLD _c1@pruebaclases@1
    FSTP _escala@pruebaclases@contador
    CALL _obtenerescala@pruebaclases@contador
    MOV AL, _valor@pruebaclases@contador
    MOV _c1@pruebaclases@0, AL
    FLD _escala@pruebaclases@contador
    FSTP _c1@pruebaclases@1
    FLD @ret_obtenerescala@pruebaclases@contador
    FSTP @aux3
; 7   ( := , factorizado:pruebaclases , [6] )
    FLD @aux3
    FSTP _factorizado@pruebaclases
; 8   ( POUT , "metodo ejecutado con exito" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 9   ( POUT , nuevo:pruebaclases , - )
    MOV AL, _nuevo@pruebaclases
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; METODO incrementar:pruebaclases:contador
_incrementar@pruebaclases@contador:
; 0   ( + , valor:pruebaclases:contador , paso:pruebaclases:contador:incrementar )
    MOV AL, _valor@pruebaclases@contador
    MOV BL, _paso@pruebaclases@contador@incrementar
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 1   ( := , valor:pruebaclases:contador , [0] )
    MOV AL, @aux4
    MOV _valor@pruebaclases@contador, AL
; 2   ( RET , valor:pruebaclases:contador , - )
    MOV AL, _valor@pruebaclases@contador
    MOV @ret_incrementar@pruebaclases@contador, AL
    RET
; 3   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_incrementar@pruebaclases@contador, AL
    RET

; METODO obtenerescala:pruebaclases:contador
_obtenerescala@pruebaclases@contador:
; 0   ( * , escala:pruebaclases:contador , factor:pruebaclases:contador:obtenerescala )
    FLD _escala@pruebaclases@contador
    FMUL _factor@pruebaclases@contador@obtenerescala
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux5
; 1   ( RET , [0] , - )
    FLD @aux5
    FSTP @ret_obtenerescala@pruebaclases@contador
    RET
; 2   ( RET , 0.0 , - )
    FLD @cte2
    FSTP @ret_obtenerescala@pruebaclases@contador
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
