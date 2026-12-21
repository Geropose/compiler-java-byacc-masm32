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
@cad2 db "en adentro", 0
@cad1 db "en afuera", 0
@cad3 db "en nada", 0
@cte4 REAL4 0.0
@cte1 REAL4 1.5
@cte3 REAL4 2.0
@cte2 REAL4 4.0
@aux1 db 0
@aux10 db 0
@aux11 db 0
@aux12 db 0
@aux13 REAL4 0.0
@aux14 REAL4 0.0
@aux15 REAL4 0.0
@aux2 db 0
@aux3 REAL4 0.0
@aux4 db 0
@aux5 db 0
@aux6 db 0
@aux7 db 0
@aux8 db 0
@aux9 db 0
@ret_adentro@prueba@afuera db 0
@ret_afuera@prueba db 0
@ret_doble@prueba db 0
_f@prueba@promedio REAL4 0.0
_g@prueba@promedio REAL4 0.0
_n@prueba db 0
@ret_nada@prueba db 0
_p@prueba@suma db 0
@ret_promedio@prueba REAL4 0.0
_q@prueba@suma db 0
_r@prueba REAL4 0.0
@ret_suma@prueba db 0
_v@prueba@afuera db 0
_w@prueba@afuera@adentro db 0
_x@prueba@doble db 0
_z@prueba@nada db 0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , p:prueba:suma , 3$s )
    MOV AL, 3
    MOV _p@prueba@suma, AL
; 1   ( := , q:prueba:suma , 4$s )
    MOV AL, 4
    MOV _q@prueba@suma, AL
; 2   ( CALL , suma:prueba , - )
    CALL _suma@prueba
    MOV AL, @ret_suma@prueba
    MOV @aux1, AL
; 3   ( := , n:prueba , [2] )
    MOV AL, @aux1
    MOV _n@prueba, AL
; 4   ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 5   ( := , v:prueba:afuera , 4$s )
    MOV AL, 4
    MOV _v@prueba@afuera, AL
; 6   ( CALL , afuera:prueba , - )
    CALL _afuera@prueba
    MOV AL, @ret_afuera@prueba
    MOV @aux2, AL
; 7   ( := , n:prueba , [6] )
    MOV AL, @aux2
    MOV _n@prueba, AL
; 8   ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 9   ( := , f:prueba:promedio , 1.5 )
    FLD @cte1
    FSTP _f@prueba@promedio
; 10  ( := , g:prueba:promedio , 4.0 )
    FLD @cte2
    FSTP _g@prueba@promedio
; 11  ( CALL , promedio:prueba , - )
    CALL _promedio@prueba
    FLD @ret_promedio@prueba
    FSTP @aux3
; 12  ( := , r:prueba , [11] )
    FLD @aux3
    FSTP _r@prueba
; 13  ( POUT , r:prueba , - )
    FLD _r@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 14  ( := , x:prueba:doble , 5$s )
    MOV AL, 5
    MOV _x@prueba@doble, AL
; 15  ( CALL , doble:prueba , - )
    CALL _doble@prueba
    MOV AL, @ret_doble@prueba
    MOV @aux4, AL
; 16  ( := , x:prueba:doble , 6$s )
    MOV AL, 6
    MOV _x@prueba@doble, AL
; 17  ( CALL , doble:prueba , - )
    CALL _doble@prueba
    MOV AL, @ret_doble@prueba
    MOV @aux5, AL
; 18  ( := , p:prueba:suma , [15] )
    MOV AL, @aux4
    MOV _p@prueba@suma, AL
; 19  ( := , q:prueba:suma , [17] )
    MOV AL, @aux5
    MOV _q@prueba@suma, AL
; 20  ( CALL , suma:prueba , - )
    CALL _suma@prueba
    MOV AL, @ret_suma@prueba
    MOV @aux6, AL
; 21  ( POUT , [20] , - )
    MOV AL, @aux6
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 22  ( := , z:prueba:nada , 9$s )
    MOV AL, 9
    MOV _z@prueba@nada, AL
; 23  ( CALL , nada:prueba , - )
    CALL _nada@prueba
    MOV AL, @ret_nada@prueba
    MOV @aux7, AL
; 24  ( := , n:prueba , [23] )
    MOV AL, @aux7
    MOV _n@prueba, AL
; 25  ( POUT , n:prueba , - )
    MOV AL, _n@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
    invoke ExitProcess, 0

; FUNCION suma:prueba
_suma@prueba:
; 0   ( + , p:prueba:suma , q:prueba:suma )
    MOV AL, _p@prueba@suma
    MOV BL, _q@prueba@suma
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux8, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux8
    MOV @ret_suma@prueba, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_suma@prueba, AL
    RET

; FUNCION doble:prueba
_doble@prueba:
; 0   ( * , x:prueba:doble , 2$s )
    MOV AL, _x@prueba@doble
    MOV BL, 2
    IMUL BL
    MOV @aux9, AL
; 1   ( RET , [0] , - )
    MOV AL, @aux9
    MOV @ret_doble@prueba, AL
    RET
; 2   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_doble@prueba, AL
    RET

; FUNCION afuera:prueba
_afuera@prueba:
; 0   ( POUT , "en afuera" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 1   ( := , w:prueba:afuera:adentro , v:prueba:afuera )
    MOV AL, _v@prueba@afuera
    MOV _w@prueba@afuera@adentro, AL
; 2   ( CALL , adentro:prueba:afuera , - )
    CALL _adentro@prueba@afuera
    MOV AL, @ret_adentro@prueba@afuera
    MOV @aux10, AL
; 3   ( * , [2] , 10$s )
    MOV AL, @aux10
    MOV BL, 10
    IMUL BL
    MOV @aux11, AL
; 4   ( RET , [3] , - )
    MOV AL, @aux11
    MOV @ret_afuera@prueba, AL
    RET
; 5   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_afuera@prueba, AL
    RET

; FUNCION adentro:prueba:afuera
_adentro@prueba@afuera:
; 0   ( POUT , "en adentro" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
; 1   ( + , w:prueba:afuera:adentro , 1$s )
    MOV AL, _w@prueba@afuera@adentro
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux12, AL
; 2   ( RET , [1] , - )
    MOV AL, @aux12
    MOV @ret_adentro@prueba@afuera, AL
    RET
; 3   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_adentro@prueba@afuera, AL
    RET

; FUNCION promedio:prueba
_promedio@prueba:
; 0   ( / , f:prueba:promedio , 2.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _f@prueba@promedio
    FDIV @cte3
    FSTP @aux13
; 1   ( / , g:prueba:promedio , 2.0 )
    FLD @cte3
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _g@prueba@promedio
    FDIV @cte3
    FSTP @aux14
; 2   ( + , [0] , [1] )
    FLD @aux13
    FADD @aux14
    FSTP @aux15
; 3   ( RET , [2] , - )
    FLD @aux15
    FSTP @ret_promedio@prueba
    RET
; 4   ( RET , 0.0 , - )
    FLD @cte4
    FSTP @ret_promedio@prueba
    RET

; FUNCION nada:prueba
_nada@prueba:
; 0   ( POUT , "en nada" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad3
; 1   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_nada@prueba, AL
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
