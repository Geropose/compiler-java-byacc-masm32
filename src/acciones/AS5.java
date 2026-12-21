package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

// Incrementa el contador de lineas sin modificar el lexema.
public class AS5 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS5(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.incrementarLinea();
        return null;
    }
}
