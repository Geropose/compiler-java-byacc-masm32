package acciones;
import lexico.AnalizadorLexico;
import tablas.Token;

/*
 resuelve un punto que no siguio con un digito. Aca llegamos de dos maneras diferentes, con el punto solo, que es el operador de acceso a metodos o despues de digitos que es un flotante sin parte decimal.
*/

public class AS14 implements AccionSemantica {
    private final AnalizadorLexico analizador;

    public AS14(AnalizadorLexico analizador) {
        this.analizador = analizador;
    }

    @Override
    public Token ejecutar(char c) {
        analizador.devolverCaracter();
        if (analizador.getLexema().equals(".")) {
            return new Token(Token.PUNTO);
        }
        analizador.informarError(analizador.getLineaInicioToken(), "la parte decimal es obligatoria despues del punto");
        analizador.vaciarLexema();
        return null;
    }
}
