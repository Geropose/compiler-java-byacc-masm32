package tablas;

import java.util.HashMap;

public class TablaPalabrasReservadas {

    private final HashMap<String, Integer> tabla = new HashMap<>();

    public TablaPalabrasReservadas() {
        cargar();
    }

    private void cargar() {
        agregar("if",       Token.PR_IF);
        agregar("else",     Token.PR_ELSE);
        agregar("end_if",   Token.PR_END_IF);
        agregar("begin",    Token.PR_BEGIN);
        agregar("end",      Token.PR_END);
        agregar("pout",     Token.PR_POUT);
        agregar("ret",      Token.PR_RET);
        agregar("class",    Token.PR_CLASS);
        agregar("function", Token.PR_FUNCTION);
        agregar("shortint", Token.PR_SHORTINT);
        agregar("singlef",  Token.PR_SINGLEF);
        agregar("from",     Token.PR_FROM);
        agregar("to",       Token.PR_TO);
        agregar("by",       Token.PR_BY);
        agregar("repeat",   Token.PR_REPEAT);
        agregar("auto",     Token.PR_AUTO);
        agregar("comptime", Token.PR_COMPTIME);
        agregar("extends",  Token.PR_EXTENDS);
        agregar("tosf",     Token.PR_TOSF);
    }

    private void agregar(String palabra, int codigo) {
        tabla.put(palabra.toLowerCase(), codigo);
    }

    public Integer buscar(String lexema) {
        return tabla.get(lexema.toLowerCase());
    }
}
