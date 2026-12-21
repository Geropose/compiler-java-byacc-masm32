package acciones;

import tablas.Token;

// Sin accion, ignora el caracter
public class AS6 implements AccionSemantica {

    @Override
    public Token ejecutar(char c) {
        return null;
    }
}
