package acciones;
import lexico.AnalizadorLexico;
import tablas.Token;

/*
 error de un token a medio armar: el analizador ya habia empezado un token y llego un caracter que no puede continuarlo. Se informa con el mensaje
 propio del estado, se descarta lo armado y el caracter se devuelve a la entrada, porque suele ser el comienzo del token siguiente.
*/

public class ASError implements AccionSemantica {

    private final AnalizadorLexico analizador;
    private final String descripcion;

    public ASError(AnalizadorLexico analizador, String descripcion) {
        this.analizador = analizador;
        this.descripcion = descripcion;
    }

    @Override
    public Token ejecutar(char c) {
        // Se informa con la linea donde empezo el token: el error pertenece a ese token.
        analizador.informarError(analizador.getLineaInicioToken(), descripcion);
        analizador.vaciarLexema();
        if (c != lexico.Fuente.FIN_DE_ARCHIVO) {
            analizador.devolverCaracter();
        }
        return null;
    }
}
