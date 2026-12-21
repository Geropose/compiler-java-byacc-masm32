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
@cte4 REAL4 0.0
@cte1 REAL4 1.5
@cte3 REAL4 2.0
@cte2 REAL4 4.0
@aux1 db 0
@aux2 REAL4 0.0
@aux3 REAL4 0.0
@aux4 db 0
@aux5 REAL4 0.0
@aux6 REAL4 0.0
@aux7 REAL4 0.0
@aux8 REAL4 0.0
@aux9 REAL4 0.0
_a@functions@mean REAL4 0.0
_average@functions REAL4 0.0
_b@functions@mean REAL4 0.0
@ret_half@functions REAL4 0.0
@ret_mean@functions REAL4 0.0
_n@functions db 0
@ret_square@functions db 0
_v@functions@half db 0
_x@functions@square db 0

.code
start:

; PROGRAMA PRINCIPAL functions
; 0   ( := , x:functions:square , 9$s )
    MOV AL, 9
    MOV _x@functions@square, AL
; 1   ( CALL , square:functions , - )
    CALL _square@functions
    MOV AL, @ret_square@functions
    MOV @aux1, AL
; 2   ( := , n:functions , [1] )
    MOV AL, @aux1
    MOV _n@functions, AL
; 3   ( POUT , n:functions , - )
    MOV AL, _n@functions
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 4   ( := , a:functions:mean , 1.5 )
    FLD @cte1
    FSTP _a@functions@mean
; 5   ( := , b:functions:mean , 4.0 )
    FLD @cte2
    FSTP _b@functions@mean
; 6   ( CALL , mean:functions , - )
    CALL _mean@functions
    FLD @ret_mean@functions
    FSTP @aux2
; 7   ( := , average:functions , [6] )
    FLD @aux2
    FSTP _average@functions
; 8   ( POUT , average:functions , - )
    FLD _average@functions
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 9   ( := , v:functions:half , 5$s )
    MOV AL, 5
    MOV _v@functions@half, AL
; 10  ( CALL , half:functions , - )
    CALL _half@functions
    FLD @ret_half@functions
    FSTP @aux3
; 11  ( POUT , [10] , - )
    FLD @aux3
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
    invoke ExitProcess, 0

; FUNCION square:functions
_square@functions:
; 0   ( * , x:functions:square , x:functions:square )
    MOV AL, _x@functions@square
    MOV BL, _x@functions@square
    IMUL BL
    MOV @aux4, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux4
    MOV @ret_square@functions, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_square@functions, AL
    RET

; FUNCION mean:functions
_mean@functions:
; 0   ( / , a:functions:mean , 2.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _a@functions@mean
    FDIV @cte3
    FSTP @aux5
; 1   ( / , b:functions:mean , 2.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _b@functions@mean
    FDIV @cte3
    FSTP @aux6
; 2   ( + , [0] , [1] )
    FLD @aux5
    FADD @aux6
    FSTP @aux7
; 3   ( RET , [2] , - )
    FLD @aux7
    FSTP @ret_mean@functions
    RET
; 4   ( RET , 0.0 , - )
    FLD @cte4
    FSTP @ret_mean@functions
    RET

; FUNCION AUTO half:functions
_half@functions:
; 0   ( TOSF , v:functions:half , - )
    MOV AL, _v@functions@half
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux8
; 1   ( / , [0] , 2.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD @aux8
    FDIV @cte3
    FSTP @aux9
; 2   ( RET , [1] , - )
    FLD @aux9
    FSTP @ret_half@functions
    RET
; 3   ( RET , 0.0 , - )
    FLD @cte4
    FSTP @ret_half@functions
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
