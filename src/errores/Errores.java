package errores;

import java.util.ArrayList;

// Junta los errores de todas las etapas para mostrarlos en una sola lista, ordenada por linea.
public class Errores {

    public static final String LEXICO = "LEXICO";
    public static final String SINTACTICO = "SINTACTICO";
    public static final String SEMANTICO = "SEMANTICO";

    // La linea y el mensaje de cada error van en la misma posicion de las dos listas
    private final ArrayList<Integer> lineas = new ArrayList<>();
    private final ArrayList<String> mensajes = new ArrayList<>();
    private final ArrayList<String> warnings = new ArrayList<>();

    public void agregar(int linea, String etapa, String descripcion) {
        // Se inserta despues del ultimo error con una linea menor o igual: la lista queda ordenada
        // y los errores de una misma linea quedan en el orden en que se encontraron.
        int posicion = lineas.size();
        while (posicion > 0 && lineas.get(posicion - 1) > linea) {
            posicion--;
        }
        lineas.add(posicion, linea);
        mensajes.add(posicion, "Linea " + linea + ": ERROR " + etapa + " - " + descripcion);
    }

    public void agregarWarning(int linea, String descripcion) {
        warnings.add("Linea " + linea + ": WARNING - " + descripcion);
    }

    // Los warnings no cuentan
    public boolean hayErrores() {
        return !mensajes.isEmpty();
    }

    public void imprimirErrores(String titulo) {
        System.out.println();
        System.out.println(titulo);
        if (mensajes.isEmpty()) {
            System.out.println("(ninguno)");
        }
        for (String mensaje : mensajes) {
            System.out.println(mensaje);
        }
    }

    public void imprimirWarnings() {
        System.out.println();
        System.out.println("WARNINGS");
        if (warnings.isEmpty()) {
            System.out.println("(ninguno)");
        }
        for (String warning : warnings) {
            System.out.println(warning);
        }
    }
}
