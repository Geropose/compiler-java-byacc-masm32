package acciones;
import lexico.AnalizadorLexico;
import tablas.EntradaTS;
import tablas.Token;

/*
 cierra una palabra y decide que es: palabra reservada, identificador o error. El lexico llega aca cuando, despues de letras, digitos o guiones bajos,
 aparece cualquier otro caracter (un espacio, un parentesis, un operador), que no es parte de la palabra sino el comienzo del token siguiente.
*/

public class AS10 implements AccionSemantica {

    private final AnalizadorLexico analizador;

    public AS10(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {

        // El caracter que corto la palabra es el comienzo del token siguiente: se devuelve para volver a leerlo.
        analizador.devolverCaracter();

        String lexema = analizador.getLexema();
        int linea = analizador.getLineaInicioToken();

        Integer codigoReservada = analizador.getPalabrasReservadas().buscar(lexema);
        if (codigoReservada != null) {
            return new Token(codigoReservada);
        }

        if (tieneMayusculas(analizador.getLexemaCompleto())) {
            analizador.informarError(linea, "el identificador \"" + analizador.getLexemaCompleto()
                    + "\" tiene mayusculas; los identificadores van solo en minusculas.");
            return null;
        }

        // Se paso de 22 caracteres: se notifica, pero el identificador es valido.
        if (analizador.estaTruncado()) {
            analizador.informarWarning(linea, "el identificador \""
                    + analizador.getLexemaCompleto() + "\" supera los "
                    + AnalizadorLexico.MAX_LONGITUD_ID + " caracteres y se trunca a \""
                    + lexema + "\".");
        }

        // Se busca en la Tabla de Simbolos, solo se da de alta si es la primera vez que aparece.
        EntradaTS entrada = analizador.getTablaDeSimbolos().buscarOInsertar(
                lexema, new EntradaTS(lexema));

        return new Token(Token.ID, entrada);
    }

    private boolean tieneMayusculas(String lexema) {
        for (int i = 0; i < lexema.length(); i++) {
            char c = lexema.charAt(i);
            if (c >= 'A' && c <= 'Z') {
                return true;
            }
        }
        return false;
    }
}
