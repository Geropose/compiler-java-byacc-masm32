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
@cad1 db "mayor", 0
@cad2 db "menor", 0
@cte1 REAL4 0.0
@aux1 dd 0
@aux10 REAL4 0.0
@aux11 REAL4 0.0
@aux2 db 0
@aux3 db 0
@aux4 db 0
@aux5 REAL4 0.0
@aux6 REAL4 0.0
@aux7 dd 0
@aux8 db 0
@aux9 db 0
_a1@programa_valido@0 db 0
_a1@programa_valido@1 db 0
_a@programa_valido db 0
_acum@programa_valido@f REAL4 0.0
_b@programa_valido db 0
_cant@programa_valido@f db 0
@ret_f@programa_valido REAL4 0.0
@ret_g@programa_valido db 0
@ret_m@programa_valido@ca db 0
_n@programa_valido@ca db 0
_p@programa_valido@ca@m db 0
_res@programa_valido db 0
_v@programa_valido@g db 0
_x@programa_valido REAL4 0.0
_y@programa_valido@cb db 0

.code
start:

; PROGRAMA PRINCIPAL programa_valido
; 0   ( := , a:programa_valido , 10$s )
    MOV AL, 10
    MOV _a@programa_valido, AL
; 1   ( := , b:programa_valido , -5$s )
    MOV AL, -5
    MOV _b@programa_valido, AL
; 2   ( := , res:programa_valido , -128$s )
    MOV AL, -128
    MOV _res@programa_valido, AL
; 3   ( [] , a1:programa_valido , 0$s )
    MOV @aux1, OFFSET _a1@programa_valido@0
; 4   ( := , [3] , 1$s )
    MOV AL, 1
    MOV ECX, @aux1
    MOV BYTE PTR [ECX], AL
; 5   ( := , p:programa_valido:ca:m , a:programa_valido )
    MOV AL, _a@programa_valido
    MOV _p@programa_valido@ca@m, AL
; 6   ( CALL , m:programa_valido:ca , a1:programa_valido )
    MOV AL, _a1@programa_valido@0
    MOV _n@programa_valido@ca, AL
    MOV AL, _a1@programa_valido@1
    MOV _y@programa_valido@cb, AL
    CALL _m@programa_valido@ca
    MOV AL, _n@programa_valido@ca
    MOV _a1@programa_valido@0, AL
    MOV AL, _y@programa_valido@cb
    MOV _a1@programa_valido@1, AL
    MOV AL, @ret_m@programa_valido@ca
    MOV @aux2, AL
; 7   ( := , res:programa_valido , [6] )
    MOV AL, @aux2
    MOV _res@programa_valido, AL
; 8   ( + , 2$s , a:programa_valido )
    MOV AL, 2
    MOV BL, _a@programa_valido
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux3, AL
; 9   ( := , b:programa_valido , [8] )
    MOV AL, @aux3
    MOV _b@programa_valido, AL
; 10  ( := , a:programa_valido , b:programa_valido )
    MOV AL, _b@programa_valido
    MOV _a@programa_valido, AL
; 11  ( + , a:programa_valido , b:programa_valido )
    MOV AL, _a@programa_valido
    MOV BL, _b@programa_valido
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux4, AL
; 12  ( TOSF , [11] , - )
    MOV AL, @aux4
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux5
; 13  ( := , cant:programa_valido:f , 2$s )
    MOV AL, 2
    MOV _cant@programa_valido@f, AL
; 14  ( := , acum:programa_valido:f , [12] )
    FLD @aux5
    FSTP _acum@programa_valido@f
; 15  ( CALL , f:programa_valido , - )
    CALL _f@programa_valido
    FLD @ret_f@programa_valido
    FSTP @aux6
; 16  ( := , x:programa_valido , [15] )
    FLD @aux6
    FSTP _x@programa_valido
; 17  ( > , a:programa_valido , b:programa_valido )
    MOV AL, _a@programa_valido
    CMP AL, _b@programa_valido
; 18  ( BF , [17] , [23] )
    JLE L0_23
; 19  ( [] , a1:programa_valido , 0$s )
    MOV @aux7, OFFSET _a1@programa_valido@0
; 20  ( := , res:programa_valido , [19] )
    MOV ECX, @aux7
    MOV AL, BYTE PTR [ECX]
    MOV _res@programa_valido, AL
; 21  ( POUT , "mayor" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad1
; 22  ( BI , [24] , - )
    JMP L0_24
L0_23:
; 23  ( POUT , "menor" , - )
    invoke crt_printf, ADDR @formato_cadena, ADDR @cad2
L0_24:
; 24  ( := , a:programa_valido , 1$s )
    MOV AL, 1
    MOV _a@programa_valido, AL
L0_25:
; 25  ( < , a:programa_valido , 5$s )
    MOV AL, _a@programa_valido
    CMP AL, 5
; 26  ( BF , [25] , [32] )
    JGE L0_32
; 27  ( + , res:programa_valido , a:programa_valido )
    MOV AL, _res@programa_valido
    MOV BL, _a@programa_valido
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux8, AL
; 28  ( := , res:programa_valido , [27] )
    MOV AL, @aux8
    MOV _res@programa_valido, AL
; 29  ( + , a:programa_valido , 1$s )
    MOV AL, _a@programa_valido
    MOV BL, 1
    ADD AL, BL
    JO @error_overflow_suma
    MOV @aux9, AL
; 30  ( := , a:programa_valido , [29] )
    MOV AL, @aux9
    MOV _a@programa_valido, AL
; 31  ( BI , [25] , - )
    JMP L0_25
L0_32:
; 32  ( POUT , res:programa_valido , - )
    MOV AL, _res@programa_valido
    MOVSX EAX, AL
    invoke crt_printf, ADDR @formato_entero, EAX
; 33  ( RET , 0$s , - )
    invoke ExitProcess, 0
    invoke ExitProcess, 0

; METODO m:programa_valido:ca
_m@programa_valido@ca:
; 0   ( RET , p:programa_valido:ca:m , - )
    MOV AL, _p@programa_valido@ca@m
    MOV @ret_m@programa_valido@ca, AL
    RET
; 1   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_m@programa_valido@ca, AL
    RET

; FUNCION f:programa_valido
_f@programa_valido:
; 0   ( TOSF , cant:programa_valido:f , - )
    MOV AL, _cant@programa_valido@f
    CBW
    MOV @conversion, AX
    FILD @conversion
    FSTP @aux10
; 1   ( / , acum:programa_valido:f , [0] )
    FLD @aux10
    FCOMP @cero
    FSTSW AX
    SAHF
    JE @error_division_cero
    FLD _acum@programa_valido@f
    FDIV @aux10
    FSTP @aux11
; 2   ( RET , [1] , - )
    FLD @aux11
    FSTP @ret_f@programa_valido
    RET
; 3   ( RET , 0.0 , - )
    FLD @cte1
    FSTP @ret_f@programa_valido
    RET

; FUNCION AUTO g:programa_valido
_g@programa_valido:
; 0   ( > , v:programa_valido:g , 0$s )
    MOV AL, _v@programa_valido@g
    CMP AL, 0
; 1   ( BF , [0] , [4] )
    JLE L3_4
; 2   ( RET , v:programa_valido:g , - )
    MOV AL, _v@programa_valido@g
    MOV @ret_g@programa_valido, AL
    RET
; 3   ( BI , [5] , - )
    JMP L3_5
L3_4:
; 4   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_g@programa_valido, AL
    RET
L3_5:
; 5   ( RET , 0$s , - )
    MOV AL, 0
    MOV @ret_g@programa_valido, AL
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
