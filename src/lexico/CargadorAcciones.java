package lexico;
import acciones.*;

public class CargadorAcciones {

    public static AccionSemantica[][] cargar(int[][] numeros, AnalizadorLexico analizador) {
        AccionSemantica[] porNumero = new AccionSemantica[15];
        porNumero[1]  = new AS1(analizador);
        porNumero[2]  = new AS2(analizador);
        porNumero[3]  = new AS3(analizador);
        porNumero[4]  = new AS4(analizador);
        porNumero[5]  = new AS5(analizador);
        porNumero[6]  = new AS6();
        porNumero[7]  = new AS7();
        porNumero[8]  = new AS8(analizador);
        porNumero[9]  = new AS9(analizador);
        porNumero[10] = new AS10(analizador);
        porNumero[11] = new AS11(analizador);
        porNumero[12] = new AS12(analizador);
        porNumero[13] = new AS13(analizador);
        porNumero[14] = new AS14(analizador);
        AccionSemantica[][] acciones = new AccionSemantica[Matrices.CANTIDAD_ESTADOS][Matrices.CANTIDAD_COLUMNAS];

        for (int fila = 0; fila < Matrices.CANTIDAD_ESTADOS; fila++) {
            AccionSemantica error;
            if (fila == 0) {
                error = new ASErrorInicial(analizador, descripcionDeError(fila));
            } else {
                error = new ASError(analizador, descripcionDeError(fila));
            }
            for (int columna = 0; columna < Matrices.CANTIDAD_COLUMNAS; columna++) {
                int numero = numeros[fila][columna];
                if (numero == Matrices.ACCION_ERROR) {
                    acciones[fila][columna] = error;
                } else {
                    acciones[fila][columna] = porNumero[numero];
                }
            }
        }
        return acciones;
    }

    private static String descripcionDeError(int estado) {
        if (estado == 0){
            return "caracter no perteneciente al alfabeto del lenguaje";
        }
        if (estado == 1) {
            return "se esperaba = despues de : o de !";
        }
        if (estado == 8){
            return "se esperaba = despues de : o de !";
        } 
        if (estado == 9){
            return "constante entera sin el sufijo $s";
        }
        if (estado == 10){
            return "se esperaba s despues de $";
        }
        if (estado == 13){
            return "falta el exponente despues de la s";
        }
        if (estado == 14){
            return "falta el exponente despues de la s";
        }
        return "caracter inesperado";
    }
}
