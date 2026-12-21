package acciones;

import lexico.AnalizadorLexico;
import tablas.Token;

/*
 error del estado inicial: llega un caracter con el que no puede empezar ningun token, como @, # o un _ suelto. Se informa y se descarta. A diferencia
 de ASError NO se devuelve a la entrada: si se devolviera, se volveria a leer, daria el mismo error y el analizador quedaria en un bucle infinito.
*/

public class ASErrorInicial implements AccionSemantica {

    private final AnalizadorLexico analizador;
    private final String descripcion;

    public ASErrorInicial(AnalizadorLexico analizador, String descripcion) {
        this.analizador = analizador;
        this.descripcion = descripcion;
    }

    @Override
    public Token ejecutar(char c) {
        // En el estado inicial todavia no empezo ningun token del cual tomar la linea.
        analizador.informarError(analizador.getLineaActual(), descripcion + " ('" + c + "')");
        analizador.vaciarLexema();
        return null;
    }
}
