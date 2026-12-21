package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

/*
 Inicializa el lexema de la cadena (vacio), descarta la comilla de apertura y
 registra el numero de linea actual (para el reporte de errores)

 */
public class AS4 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS4(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.iniciarLexemaVacio();
        return null;
    }
}
