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
@cad1 db "conversion correcta", 0
@cte4 REAL4 0.0
@cte3 REAL4 2.0
@cte1 REAL4 2.5
@cte2 REAL4 5.0
@aux1 REAL4 0.0
@aux2 db 0
@aux3 db 0
@aux4 REAL4 0.0
@aux5 REAL4 0.0
@aux6 REAL4 0.0
@aux7 REAL4 0.0
@aux8 REAL4 0.0
@aux9 REAL4 0.0
_entero1@pruebatosf db 0
_entero2@pruebatosf db 0
@ret_procesar@pruebatosf REAL4 0.0
_real1@pruebatosf REAL4 0.0
_real2@pruebatosf REAL4 0.0
_val@pruebatosf@procesar REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL pruebatosf
; 0   ( := , entero1:pruebatosf , 10$s )
    MOV AL, 10
    MOV _entero1@pruebatosf, AL
; 1   ( := , entero2:pruebatosf , 3$s )
    MOV AL, 3
    MOV _entero2@pruebatosf, AL
; 2   ( TOSF , entero1:pruebatosf , - )
    MOV AL, _entero1@pruebatosf
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux1
; 3   ( := , real1:pruebatosf , [2] )
    FLD @aux1
    FSTP _real1@pruebatosf
; 4   ( * , entero2:pruebatosf , 2$s )
    MOV AL, _entero2@pruebatosf
    MOV BL, 2
    IMUL BL
    MOV @aux2, AL
; 5   ( + , entero1:pruebatosf , [4] )
    MOV AL, _entero1@pruebatosf
    MOV BL, @aux2
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 6   ( TOSF , [5] , - )
    MOV AL, @aux3
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux4
; 7   ( / , [6] , 2.5 )
    FLD @cte1
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD @aux4
    FDIV @cte1
    FSTP @aux5
; 8   ( := , real2:pruebatosf , [7] )
    FLD @aux5
    FSTP _real2@pruebatosf
; 9   ( TOSF , entero2:pruebatosf , - )
    MOV AL, _entero2@pruebatosf
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux6
; 10  ( := , val:pruebatosf:procesar , [9] )
    FLD @aux6
    FSTP _val@pruebatosf@procesar
; 11  ( CALL , procesar:pruebatosf , - )
    CALL _procesar@pruebatosf
    FLD @ret_procesar@pruebatosf
    FSTP @aux7
; 12  ( := , real1:pruebatosf , [11] )
    FLD @aux7
    FSTP _real1@pruebatosf
; 13  ( TOSF , entero1:pruebatosf , - )
    MOV AL, _entero1@pruebatosf
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux8
; 14  ( > , [13] , 5.0 )
    FLD @aux8
    FCOMP @cte2
    FSTSW AX
    SAHF
; 15  ( BF , [14] , [17] )
    JBE L0_17
; 16  ( POUT , "conversion correcta" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
L0_17:
; 17  ( POUT , real2:pruebatosf , - )
    FLD _real2@pruebatosf
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
    invoke ExitProcess, 0

; FUNCION procesar:pruebatosf
_procesar@pruebatosf:
; 0   ( * , val:pruebatosf:procesar , 2.0 )
    FLD _val@pruebatosf@procesar
    FMUL @cte3
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux9
; 1   ( RET , [0] , - )
    FLD @aux9
    FSTP @ret_procesar@pruebatosf
    RET
; 2   ( RET , 0.0 , - )
    FLD @cte4
    FSTP @ret_procesar@pruebatosf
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
