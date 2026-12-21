package acciones;
import lexico.AnalizadorLexico;
import tablas.EntradaTS;
import tablas.Token;

/*
 cierra una cadena cuando llega la comilla final. La comilla es parte del token, asi que no se devuelve a la entrada. El contenido ya viene sin saltos
 de linea: adentro de la cadena, cada salto de linea ejecuto AS5, que cuenta la linea pero no lo agrega al lexema.
*/

public class AS13 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS13(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        // Se guarda con sus comillas: asi la cadena "a" nunca comparte entrada con la variable a
        String cadena = "\"" + analizador.getLexema() + "\"";
        EntradaTS entrada = analizador.getTablaDeSimbolos().buscarOInsertar(cadena, new EntradaTS(cadena, EntradaTS.TIPO_CADENA, EntradaTS.USO_CADENA, null));
        return new Token(Token.CTE_STRING, entrada);
    }
}
