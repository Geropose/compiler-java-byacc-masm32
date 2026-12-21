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
@cad1 db "herencia multiple reconocida", 0
@aux1 dd 0
@aux2 db 0
_comando@pruebaherenciamultiple@componente@operar db 0
_comp1@pruebaherenciamultiple@0 db 0
_comp1@pruebaherenciamultiple@1 db 0
_comp1@pruebaherenciamultiple@2 db 0
_estado@pruebaherenciamultiple db 0
_id@pruebaherenciamultiple@componente db 0
_modo@pruebaherenciamultiple@visualizable db 0
@ret_operar@pruebaherenciamultiple@componente db 0
_version@pruebaherenciamultiple@serializable db 0

.code
start:

; PROGRAMA PRINCIPAL pruebaherenciamultiple
; 0   ( [] , comp1:pruebaherenciamultiple , 0$s )
    MOV @aux1, OFFSET _comp1@pruebaherenciamultiple@0
; 1   ( := , [0] , 1$s )
    MOV AL, 1
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 2   ( := , comando:pruebaherenciamultiple:componente:operar , 10$s )
    MOV AL, 10
    MOV _comando@pruebaherenciamultiple@componente@operar, AL
; 3   ( CALL , operar:pruebaherenciamultiple:componente , comp1:pruebaherenciamultiple )
    MOV AL, _comp1@pruebaherenciamultiple@0
    MOV _id@pruebaherenciamultiple@componente, AL
    MOV AL, _comp1@pruebaherenciamultiple@1
    MOV _modo@pruebaherenciamultiple@visualizable, AL
    MOV AL, _comp1@pruebaherenciamultiple@2
    MOV _version@pruebaherenciamultiple@serializable, AL
    CALL _operar@pruebaherenciamultiple@componente
    MOV AL, _id@pruebaherenciamultiple@componente
    MOV _comp1@pruebaherenciamultiple@0, AL
    MOV AL, _modo@pruebaherenciamultiple@visualizable
    MOV _comp1@pruebaherenciamultiple@1, AL
    MOV AL, _version@pruebaherenciamultiple@serializable
    MOV _comp1@pruebaherenciamultiple@2, AL
    MOV AL, @ret_operar@pruebaherenciamultiple@componente
    MOV @aux2, AL
; 4   ( := , estado:pruebaherenciamultiple , [3] )
    MOV AL, @aux2
    MOV _estado@pruebaherenciamultiple, AL
; 5   ( POUT , "herencia multiple reconocida" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 6   ( POUT , estado:pruebaherenciamultiple , - )
    MOV AL, _estado@pruebaherenciamultiple
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; METODO operar:pruebaherenciamultiple:componente
_operar@pruebaherenciamultiple@componente:
; 0   ( := , id:pruebaherenciamultiple:componente , comando:pruebaherenciamultiple:componente:operar )
    MOV AL, _comando@pruebaherenciamultiple@componente@operar
    MOV _id@pruebaherenciamultiple@componente, AL
; 1   ( RET , id:pruebaherenciamultiple:componente , - )
    MOV AL, _id@pruebaherenciamultiple@componente
    MOV @ret_operar@pruebaherenciamultiple@componente, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_operar@pruebaherenciamultiple@componente, AL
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
