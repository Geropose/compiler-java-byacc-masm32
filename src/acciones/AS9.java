package acciones;
import lexico.AnalizadorLexico;
import tablas.Token;

/*
 cierra un operador de un solo caracter cuando el siguiente no lo completa. El lexico llega aca despues de leer un <, un >, un = o una /, esperando ver
 si el caracter que sigue forma <=, >=, == o el // de un comentario. Si llega cualquier otra cosa, el operador ya estaba completo con un solo caracter.
*/

public class AS9 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS9(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.devolverCaracter();

        // El lexema tiene un solo caracter: el operador, como los tokens de un solo caracter usan su codigo ASCII, ese caracter ya es el codigo del token.
        char simbolo = analizador.getLexema().charAt(0);
        return new Token(simbolo);
    }
}
