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
@cad4 db "NO: x no es 4", 0
@cad5 db "NO: x no paso de 3", 0
@cad2 db "impar", 0
@cad1 db "par", 0
@cad3 db "x llego a 4", 0
@cte1 REAL4 0.5
@cte2 REAL4 2.0
@cte3 REAL4 3.0
@cte4 REAL4 4.0
@aux1 db 0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 db 0
@aux6 db 0
@aux7 db 0
@aux8 REAL4 0.0
@aux9 db 0
_i@prueba db 0
_j@prueba db 0
_pares@prueba db 0
_s@prueba db 0
_x@prueba REAL4 0.0

.code
start:

; PROGRAMA PRINCIPAL prueba
; 0   ( := , pares:prueba , 0$s )
    MOV AL, 0
    MOV _pares@prueba, AL
; 1   ( := , i:prueba , 1$s )
    MOV AL, 1
    MOV _i@prueba, AL
L0_2:
; 2   ( < , i:prueba , 4$s )
    MOV AL, _i@prueba
    CMP AL, 4
; 3   ( BF , [2] , [28] )
    JGE L0_28
; 4   ( := , j:prueba , 2$s )
    MOV AL, 2
    MOV _j@prueba, AL
L0_5:
; 5   ( > , j:prueba , 0$s )
    MOV AL, _j@prueba
    CMP AL, 0
; 6   ( BF , [5] , [25] )
    JLE L0_25
; 7   ( + , i:prueba , j:prueba )
    MOV AL, _i@prueba
    MOV BL, _j@prueba
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux1, AL
; 8   ( := , s:prueba , [7] )
    MOV AL, @aux1
    MOV _s@prueba, AL
; 9   ( / , s:prueba , 2$s )
    MOV AL, _s@prueba
    CBW
    CWD
    MOV BL, 2
    CMP BL, 0
    JE @error_division_cero
    MOVSX BX, BL
    IDIV BX
    MOV @aux2, AL
; 10  ( * , [9] , 2$s )
    MOV AL, @aux2
    MOV BL, 2
    IMUL BL
    MOV @aux3, AL
; 11  ( == , [10] , s:prueba )
    MOV AL, @aux3
    CMP AL, _s@prueba
; 12  ( BF , [11] , [17] )
    JNE L0_17
; 13  ( POUT , "par" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 14  ( + , pares:prueba , 1$s )
    MOV AL, _pares@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 15  ( := , pares:prueba , [14] )
    MOV AL, @aux4
    MOV _pares@prueba, AL
; 16  ( BI , [18] , - )
    JMP L0_18
L0_17:
; 17  ( POUT , "impar" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
L0_18:
; 18  ( == , i:prueba , 2$s )
    MOV AL, _i@prueba
    CMP AL, 2
; 19  ( BF , [18] , [22] )
    JNE L0_22
; 20  ( * , i:prueba , j:prueba )
    MOV AL, _i@prueba
    MOV BL, _j@prueba
    IMUL BL
    MOV @aux5, AL
; 21  ( POUT , [20] , - )
    MOV AL, @aux5
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
L0_22:
; 22  ( - , j:prueba , 1$s )
    MOV AL, _j@prueba
    MOV BL, 1
    SUB AL, BL
    MOV @aux6, AL
; 23  ( := , j:prueba , [22] )
    MOV AL, @aux6
    MOV _j@prueba, AL
; 24  ( BI , [5] , - )
    JMP L0_5
L0_25:
; 25  ( + , i:prueba , 1$s )
    MOV AL, _i@prueba
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux7, AL
; 26  ( := , i:prueba , [25] )
    MOV AL, @aux7
    MOV _i@prueba, AL
; 27  ( BI , [2] , - )
    JMP L0_2
L0_28:
; 28  ( POUT , pares:prueba , - )
    MOV AL, _pares@prueba
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 29  ( := , x:prueba , 0.5 )
    FLD @cte1
    FSTP _x@prueba
; 30  ( := , i:prueba , 3$s )
    MOV AL, 3
    MOV _i@prueba, AL
L0_31:
; 31  ( > , i:prueba , 0$s )
    MOV AL, _i@prueba
    CMP AL, 0
; 32  ( BF , [31] , [38] )
    JLE L0_38
; 33  ( * , x:prueba , 2.0 )
    FLD _x@prueba
    FMUL @cte2
    FLD ST(0)
    FABS
    FCOMP @max_singlef
    FSTSW AX
    SAHF
    JA @error_overflow_producto
    FSTP @aux8
; 34  ( := , x:prueba , [33] )
    FLD @aux8
    FSTP _x@prueba
; 35  ( - , i:prueba , 1$s )
    MOV AL, _i@prueba
    MOV BL, 1
    SUB AL, BL
    MOV @aux9, AL
; 36  ( := , i:prueba , [35] )
    MOV AL, @aux9
    MOV _i@prueba, AL
; 37  ( BI , [31] , - )
    JMP L0_31
L0_38:
; 38  ( > , x:prueba , 3.0 )
    FLD _x@prueba
    FCOMP @cte3
    FSTSW AX
    SAHF
; 39  ( BF , [38] , [46] )
    JBE L0_46
; 40  ( == , x:prueba , 4.0 )
    FLD _x@prueba
    FCOMP @cte4
    FSTSW AX
    SAHF
; 41  ( BF , [40] , [44] )
    JNE L0_44
; 42  ( POUT , "x llego a 4" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad3
; 43  ( BI , [45] , - )
    JMP L0_45
L0_44:
; 44  ( POUT , "NO: x no es 4" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad4
L0_45:
; 45  ( BI , [47] , - )
    JMP L0_47
L0_46:
; 46  ( POUT , "NO: x no paso de 3" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad5
L0_47:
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
