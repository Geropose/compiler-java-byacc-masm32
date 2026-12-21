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
@cad2 db "NO: despues del error", 0
@cad1 db "ahora 1.0s20 * 1.0s20", 0
@cte3 REAL4 1.0E20
@cte1 REAL4 2.5
@cte2 REAL4 4.0
@aux1 REAL4 0.0
@aux2 REAL4 0.0
_x@prueba REAL4 0.0
_y@prueba REAL4 0.0
_z@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , x:prueba , 2.5 )
    FLD @cte1
    FSTP _x@prueba
; 1   ( := , y:prueba , 4.0 )
    FLD @cte2
    FSTP _y@prueba
; 2   ( * , x:prueba , y:prueba )
    FLD _x@prueba
    FMUL _y@prueba
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux1
; 3   ( := , z:prueba , [2] )
    FLD @aux1
    FSTP _z@prueba
; 4   ( POUT , z:prueba , - )
    FLD _z@prueba
    FSTP @doble
    invoke crt_printf, ADDR @formato_flotante, @doble
; 5   ( := , x:prueba , 1.0s20 )
    FLD @cte3
    FSTP _x@prueba
; 6   ( := , y:prueba , 1.0s20 )
    FLD @cte3
    FSTP _y@prueba
; 7   ( POUT , "ahora 1.0s20 * 1.0s20" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 8   ( * , x:prueba , y:prueba )
    FLD _x@prueba
    FMUL _y@prueba
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux2
; 9   ( := , z:prueba , [8] )
    FLD @aux2
    FSTP _z@prueba
; 10  ( POUT , "NO: despues del error" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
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
