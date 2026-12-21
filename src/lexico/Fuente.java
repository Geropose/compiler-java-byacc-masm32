package lexico;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;

public class Fuente {

    public static final char FIN_DE_ARCHIVO = '\0';
    private final char[] contenido;
    private int posicion;
    private int linea;

    public Fuente(String ruta) throws IOException {
        String texto = new String(Files.readAllBytes(Paths.get(ruta)), StandardCharsets.UTF_8);
        // Fin de linea de Windows (\r\n), Linux (\n) o Mac viejo (\r solo): todos pasan a \n
        texto = texto.replace("\r\n", "\n");
        this.contenido = texto.replace("\r", "\n").toCharArray();
        this.posicion = 0;
        this.linea = 1;
    }

    public char leer() {
        if (posicion >= contenido.length) {
            return FIN_DE_ARCHIVO;
        }
        char c = contenido[posicion];
        posicion++;
        return c;
    }

    public void devolver() {
        if (posicion > 0) {
            posicion--;
        }
    }

    public boolean hayMasCaracteres() {
        return posicion < contenido.length;
    }

    public int getLinea() {
        return linea;
    }

    public void incrementarLinea() {
        linea++;
    }

    public void irAlFinal() {
        posicion = contenido.length;
    }
}
