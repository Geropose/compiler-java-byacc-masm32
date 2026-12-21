package acciones;

import tablas.Token;

// Devuelve el token del símbolo literal simple leído (ej:+,(,;).

public class AS7 implements AccionSemantica {

    @Override
    public Token ejecutar(char c) {
        // El codigo de un token de un solo caracter es su propio ASCII.
        return new Token(c);
    }
}
