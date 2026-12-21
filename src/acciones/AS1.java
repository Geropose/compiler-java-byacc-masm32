package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;
// Inicializa el lexema, agrega el caracter leido y apaga el flag de truncamiento
public class AS1 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS1(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.iniciarLexema(c);
        return null;
    }
}
