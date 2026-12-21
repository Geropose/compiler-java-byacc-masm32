package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

/*
 Agrega el caracter al lexema mientras no pase de 22 caracteres. Si los supera,
 lo descarta y enciende el flag de truncamiento.
 */
public class AS3 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS3(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        if (analizador.getLongitudLexema() < AnalizadorLexico.MAX_LONGITUD_ID) {
            analizador.agregarAlLexema(c);
        } else {
            analizador.descartarPorTruncamiento(c);
        }
        return null;
    }
}
