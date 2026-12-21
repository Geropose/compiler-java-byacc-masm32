package tablas;

import java.util.ArrayList;

public class EntradaTS {

    // Tipos de dato
    public static final String TIPO_SHORTINT = "shortint";
    public static final String TIPO_SINGLEF = "singlef";
    public static final String TIPO_CADENA = "cadena";

    // Usos que puede tener una entrada
    public static final String USO_CONSTANTE = "constante";
    public static final String USO_CADENA = "cadena";
    public static final String USO_VARIABLE = "variable";
    public static final String USO_VARIABLE_COMPTIME = "variable comptime";
    public static final String USO_PARAMETRO = "parametro";
    public static final String USO_PROGRAMA = "nombre de programa";
    public static final String USO_FUNCION = "funcion";
    public static final String USO_FUNCION_AUTO = "funcion auto";
    public static final String USO_CLASE = "clase";
    public static final String USO_ATRIBUTO = "atributo";
    public static final String USO_METODO = "metodo";
    public static final String USO_OBJETO = "objeto";
    public static final String USO_AUXILIAR = "auxiliar";   // las agrega el generador de assembler

    private final String lexema;
    private String tipo;
    private String uso;
    private Number valor;   // constantes, y el valor actual de una variable comptime (tema 22)

    // Funciones y metodos: sus parametros, en orden
    private final ArrayList<EntradaTS> parametros = new ArrayList<>();

    // Clases: el codigo (tema 24), sus atributos y sus clases padre (tema 30), en orden
    private String codigo = "";
    private final ArrayList<EntradaTS> atributos = new ArrayList<>();
    private final ArrayList<EntradaTS> padres = new ArrayList<>();

    // Identificador recien leido por el lexico: el tipo y el uso los completa el parser
    public EntradaTS(String lexema) {
        this(lexema, "", "", null);
    }

    public EntradaTS(String lexema, String tipo, String uso, Number valor) {
        this.lexema = lexema;
        this.tipo = tipo;
        this.uso = uso;
        this.valor = valor;
    }

    public String getLexema() {
        return lexema;
    }

    public String getTipo() {
        return tipo;
    }

    public void setTipo(String tipo) {
        this.tipo = tipo;
    }

    public String getUso() {
        return uso;
    }

    public void setUso(String uso) {
        this.uso = uso;
    }

    public Number getValor() {
        return valor;
    }

    public void setValor(Number valor) {
        this.valor = valor;
    }

    public ArrayList<EntradaTS> getParametros() {
        return parametros;
    }

    public String getCodigo() {
        return codigo;
    }

    public void setCodigo(String codigo) {
        this.codigo = codigo;
    }

    public ArrayList<EntradaTS> getAtributos() {
        return atributos;
    }

    public ArrayList<EntradaTS> getPadres() {
        return padres;
    }

    // Las posiciones de una clase: sus atributos propios en orden y despues los heredados, en el orden del extends
    public ArrayList<EntradaTS> posiciones() {
        ArrayList<EntradaTS> lista = new ArrayList<>(atributos);
        for (EntradaTS padre : padres) {
            lista.addAll(padre.posiciones());
        }
        return lista;
    }
}
