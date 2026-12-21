package lexico;
import acciones.AccionSemantica;
import errores.Errores;
import tablas.TablaDeSimbolos;
import tablas.TablaPalabrasReservadas;
import tablas.Token;
import parser.ParserVal;
import java.io.IOException;

public class AnalizadorLexico {

    public static final int MAX_LONGITUD_ID = 22;
    private static final int ESTADO_INICIAL = 0;
    private static final int ESTADO_CADENA = 16;
    private final Fuente fuente;
    private final TablaDeSimbolos tablaSimbolos;
    private final TablaPalabrasReservadas palabrasReservadas;
    private final int[][] transiciones;
    private final AccionSemantica[][] acciones;
    private final Errores errores;
    private StringBuilder lexema;
    private StringBuilder lexemaCompleto;
    private boolean truncado;
    private int lineaInicioToken;
    public ParserVal yylval;
    private Token ultimoToken;

    public AnalizadorLexico(Fuente fuente) throws IOException {
        this.fuente = fuente;
        this.tablaSimbolos = new TablaDeSimbolos();
        this.palabrasReservadas = new TablaPalabrasReservadas();
        this.errores = new Errores();
        this.lexema = new StringBuilder();
        this.lexemaCompleto = new StringBuilder();
        this.truncado = false;
        this.lineaInicioToken = fuente.getLinea();
        this.transiciones = Matrices.cargarMatriz(Matrices.ARCHIVO_TRANSICIONES);
        int[][] numeros = Matrices.cargarMatriz(Matrices.ARCHIVO_ACCIONES);
        this.acciones = CargadorAcciones.cargar(numeros, this);
    }
    
    public int yylex() {
        ultimoToken = proximoToken();
        if (ultimoToken == null) {
            yylval = new ParserVal();
            return 0;
        }
        if (ultimoToken.getEntrada() != null) {
            yylval = new ParserVal(ultimoToken.getEntrada());
        } else {
            yylval = new ParserVal();
        }
        return ultimoToken.getCodigo();
    }

    public Token getUltimoToken() {
        return ultimoToken;
    }

    private Token proximoToken() {
        int estado = ESTADO_INICIAL;
        while (fuente.hayMasCaracteres()) {
            char c = fuente.leer();
            int columna = Matrices.mapearColumna(c);
            Token token = acciones[estado][columna].ejecutar(c);
            estado = transiciones[estado][columna];
            if (estado == Matrices.ESTADO_FINAL) {
                estado = ESTADO_INICIAL;
            }
            if (token != null) {
                return token;
            }
        }
        return cerrarAlFinDeArchivo(estado);
    }

    private Token cerrarAlFinDeArchivo(int estado) {
        if (estado == ESTADO_INICIAL) {
            return null;
        }
        if (estado == ESTADO_CADENA) {
            informarError(lineaInicioToken, "cadena sin cerrar; la cadena empieza aca.");
            vaciarLexema();
            return null;
        }
        char blanco = ' ';
        int columna = Matrices.mapearColumna(blanco);
        Token token = acciones[estado][columna].ejecutar(blanco);
        fuente.irAlFinal();
        return token;
    }

    public void iniciarLexema(char c) {
        vaciarLexema();
        lexema.append(c);
        lexemaCompleto.append(c);
        lineaInicioToken = fuente.getLinea();
    }

    public void iniciarLexemaVacio() {
        vaciarLexema();
        lineaInicioToken = fuente.getLinea();
    }

    public void vaciarLexema() {
        lexema = new StringBuilder();
        lexemaCompleto = new StringBuilder();
        truncado = false;
    }

    public void agregarAlLexema(char c) {
        lexema.append(c);
        lexemaCompleto.append(c);
    }

    public void descartarPorTruncamiento(char c) {
        lexemaCompleto.append(c);
        truncado = true;
    }

    public int getLongitudLexema() {
        return lexema.length();
    }

    public String getLexema() {
        return lexema.toString();
    }

    public String getLexemaCompleto() {
        return lexemaCompleto.toString();
    }

    public boolean estaTruncado() {
        return truncado;
    }

    public int getLineaInicioToken() {
        return lineaInicioToken;
    }

    public int getLineaActual() {
        return fuente.getLinea();
    }

    public void incrementarLinea() {
        fuente.incrementarLinea();
    }

    public void devolverCaracter() {
        fuente.devolver();
    }

    public TablaDeSimbolos getTablaDeSimbolos() {
        return tablaSimbolos;
    }

    public TablaPalabrasReservadas getPalabrasReservadas() {
        return palabrasReservadas;
    }

    public Errores getErrores() {
        return errores;
    }

    public void informarError(int linea, String descripcion) {
        errores.agregar(linea, Errores.LEXICO, descripcion);
    }

    public void informarWarning(int linea, String descripcion) {
        errores.agregarWarning(linea, descripcion);
    }

    // Salida del TP1 (lexico.Main): ahi todos los errores son lexicos
    public void imprimirErroresYWarnings() {
        errores.imprimirErrores("ERRORES LEXICOS");
        errores.imprimirWarnings();
    }
}
