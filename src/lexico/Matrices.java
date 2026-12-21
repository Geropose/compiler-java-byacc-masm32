package lexico;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.IOException;

public class Matrices {
    public static final int CANTIDAD_ESTADOS  = 17;
    public static final int CANTIDAD_COLUMNAS = 19;
    public static final String ARCHIVO_TRANSICIONES = "matrices/Automata.txt";
    public static final String ARCHIVO_ACCIONES     = "matrices/AccionesSemanticas.txt";
    public static final int ESTADO_FINAL = -1;
    public static final int ACCION_ERROR = -1;
    public static final int COL_LETRA          = 0;
    public static final int COL_S              = 1;
    public static final int COL_DIGITO         = 2;
    public static final int COL_GUION_BAJO     = 3;
    public static final int COL_PUNTO          = 4;
    public static final int COL_PESOS          = 5;
    public static final int COL_COMILLA        = 6;
    public static final int COL_BARRA          = 7;
    public static final int COL_MAS_MENOS      = 8;
    public static final int COL_IGUAL          = 9;
    public static final int COL_MENOR          = 10;
    public static final int COL_MAYOR          = 11;
    public static final int COL_DOS_PUNTOS     = 12;
    public static final int COL_ADMIRACION     = 13;
    public static final int COL_SIMBOLO_SIMPLE = 14;
    public static final int COL_BLANCO         = 15;
    public static final int COL_NUEVA_LINEA    = 16;
    public static final int COL_TAB            = 17;
    public static final int COL_OTRO           = 18;

    private static BufferedReader abrir(String ruta) throws IOException {
        File archivo = new File(ruta);
        if (archivo.exists()) {
            return new BufferedReader(new FileReader(archivo));
        }
        InputStream adentroDelJar = Matrices.class.getResourceAsStream("/" + ruta);
        if (adentroDelJar == null) {
            throw new IOException("No se encontro " + ruta + " ni en la carpeta ni adentro del ejecutable.");
        }
        return new BufferedReader(new InputStreamReader(adentroDelJar));
    }

    public static int[][] cargarMatriz(String ruta) throws IOException {
        int[][] matriz = new int[CANTIDAD_ESTADOS][CANTIDAD_COLUMNAS];
        BufferedReader lector = abrir(ruta);
        for (int fila = 0; fila < CANTIDAD_ESTADOS; fila++) {
            String linea = lector.readLine();
            if (linea == null) {
                lector.close();
                throw new IOException("El archivo " + ruta + " tiene menos de "
                                      + CANTIDAD_ESTADOS + " filas.");
            }
            String[] valores = linea.split("\t");
            if (valores.length != CANTIDAD_COLUMNAS) {
                lector.close();
                throw new IOException("La fila " + fila + " de " + ruta + " tiene "
                                      + valores.length + " columnas y deberia tener "
                                      + CANTIDAD_COLUMNAS + ".");
            }
            for (int columna = 0; columna < CANTIDAD_COLUMNAS; columna++) {
                matriz[fila][columna] = Integer.parseInt(valores[columna].trim());
            }
        }
        lector.close();
        return matriz;
    }

    public static int mapearColumna(char c) {
        if (c == 's') {
            return COL_S;
        }
        if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')) {
            return COL_LETRA;
        }
        if (c >= '0' && c <= '9') {
            return COL_DIGITO;
        }
        if (c == '_') {
            return COL_GUION_BAJO;
        }
        if (c == '.') {
            return COL_PUNTO;
        }
        if (c == '$') {
            return COL_PESOS;
        }
        if (c == '"') {
            return COL_COMILLA;
        }
        if (c == '/') {
            return COL_BARRA;
        }
        if (c == '+' || c == '-') {
            return COL_MAS_MENOS;
        }
        if (c == '=') {
            return COL_IGUAL;
        }
        if (c == '<') {
            return COL_MENOR;
        }
        if (c == '>') {
            return COL_MAYOR;
        }
        if (c == ':') {
            return COL_DOS_PUNTOS;
        }
        if (c == '!') {
            return COL_ADMIRACION;
        }
        if (c == '*' || c == '(' || c == ')' || c == ',' || c == ';' || c == '[' || c == ']') {
            return COL_SIMBOLO_SIMPLE;
        }
        if (c == ' ') {
            return COL_BLANCO;
        }
        if (c == '\n') {
            return COL_NUEVA_LINEA;
        }
        if (c == '\t') {
            return COL_TAB;
        }
        return COL_OTRO;
    }
}
