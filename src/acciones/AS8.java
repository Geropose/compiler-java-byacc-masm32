package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

// Agrega el carácter al lexema y devuelve el token compuesto (ej: :=,<=,==).
public class AS8 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS8(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.agregarAlLexema(c);
        String lexema = analizador.getLexema();

        if (lexema.equals(":=")) return new Token(Token.OP_ASIGNACION);
        if (lexema.equals("==")) return new Token(Token.OP_IGUAL);
        if (lexema.equals("<=")) return new Token(Token.OP_MENOR_IGUAL);
        if (lexema.equals(">=")) return new Token(Token.OP_MAYOR_IGUAL);
        if (lexema.equals("!=")) return new Token(Token.OP_DISTINTO);

        return null;
    }
}
