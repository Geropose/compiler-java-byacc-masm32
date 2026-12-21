package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

// Agrega el caracter al lexema.
public class AS2 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS2(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.agregarAlLexema(c);
        return null;
    }
}
