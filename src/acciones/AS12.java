package acciones;

import lexico.AnalizadorLexico;
import tablas.EntradaTS;
import tablas.Token;

/*
 cierra una constante de punto flotante cuando llega un caracter que ya no puede ser parte del numero. Ese caracter es el comienzo del token siguiente,
 asi que se devuelve a la entrada. Se convierte el lexema, se controla el rango del enunciado y se registra la constante en la Tabla de Simbolos.
*/

public class AS12 implements AccionSemantica {

    public static final double MIN_FLOTANTE = 1.17549435E-38;
    public static final double MAX_FLOTANTE = 3.40282347E+38;
    private final AnalizadorLexico analizador;

    public AS12(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {

        // El caracter que corto el numero es el comienzo del token siguiente: se devuelve para volver a leerlo.
        analizador.devolverCaracter();
        String lexema = analizador.getLexema();
        int linea = analizador.getLineaInicioToken();
        double valor;
        try {
            valor = Double.parseDouble(lexema.replace('s', 'e'));
            if (Double.isInfinite(valor) || Double.isNaN(valor)) {
                throw new NumberFormatException("Desbordamiento IEEE 754");
            }
        } catch (NumberFormatException e) {
            analizador.informarError(linea, "la constante de punto flotante \""
                    + lexema + "\" esta mal formada o fuera de rango permitido.");
            return null;
        }
        double modulo = Math.abs(valor);
        if (modulo != 0.0 && (modulo <= MIN_FLOTANTE || modulo >= MAX_FLOTANTE)) {
            analizador.informarError(linea, "la constante de punto flotante \""
                    + lexema + "\" esta fuera del rango permitido.");
            return null;
        }
        EntradaTS entrada = analizador.getTablaDeSimbolos().buscarOInsertar(
                lexema,
                new EntradaTS(lexema, EntradaTS.TIPO_SINGLEF, EntradaTS.USO_CONSTANTE, valor));

        return new Token(Token.CTE_FLOAT, entrada);
    }
}
