package acciones;
import lexico.AnalizadorLexico;
import tablas.EntradaTS;
import tablas.Token;

/*
 cierra una constante entera corta cuando llega la s del sufijo $s. La s es el ultimo caracter de la constante, asi que se agrega al lexema y no se
 devuelve nada a la entrada. El lexico no ve el signo, por eso solo controla que el numero no pase de 128, el borde exacto lo decide el parser
*/

public class AS11 implements AccionSemantica {

    public static final long MIN_ENTERO_CORTO = -128; // -2^7
    public static final long MAX_ENTERO_CORTO = 127; // 2^7 - 1
    public static final long MAX_SIN_SIGNO = 128;
    private final AnalizadorLexico analizador;

    public AS11(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {

        analizador.agregarAlLexema(c); // La s del sufijo es parte de la constante: "123$" pasa a ser "123$s"
        String lexema = analizador.getLexema();
        int linea = analizador.getLineaInicioToken();
        String parteNumerica = lexema.substring(0, lexema.indexOf('$'));
        long valor;
        try {
            valor = Long.parseLong(parteNumerica);
        } catch (NumberFormatException e) {
            valor = Long.MAX_VALUE;
        }

        // Que 128 sin signo es error lo decide el parser
        if (valor > MAX_SIN_SIGNO) {
            analizador.informarError(linea, "la constante entera \"" + lexema
                    + "\" esta fuera del rango " + MIN_ENTERO_CORTO + " a "
                    + MAX_ENTERO_CORTO + ".");
            return null;
        }

        // Se busca en la Tabla de Simbolos, solo se da de alta si es la primera vez que aparece
        EntradaTS entrada = analizador.getTablaDeSimbolos().buscarOInsertar(
                lexema,
                new EntradaTS(lexema, EntradaTS.TIPO_SHORTINT, EntradaTS.USO_CONSTANTE, (int) valor));

        return new Token(Token.CTE_INT, entrada);
    }
}