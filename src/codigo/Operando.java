package codigo;

import tablas.EntradaTS;

public class Operando {

    public static final String TIPO_ERROR = "error";
    public static final String TIPO_BOOLEANO = "booleano";

    private final EntradaTS simbolo;    // null si es el resultado de un terceto
    private final int terceto;          // -1 si es un simbolo
    private final String tipo;
    private final Number valor;         // null si no se conoce

    public Operando(EntradaTS simbolo) {
        this.simbolo = simbolo;
        this.terceto = -1;
        this.tipo = simbolo.getTipo();
        if (simbolo.getUso().equals(EntradaTS.USO_CONSTANTE)) {
            this.valor = simbolo.getValor();
        } else {
            this.valor = null;
        }
    }

    public Operando(int terceto, String tipo) {
        this(terceto, tipo, null);
    }

    public Operando(int terceto, String tipo, Number valor) {
        this.simbolo = null;
        this.terceto = terceto;
        this.tipo = tipo;
        this.valor = valor;
    }

    public static Operando conError() {
        return new Operando(-1, TIPO_ERROR);
    }

    public boolean tieneError() {
        return tipo.equals(TIPO_ERROR);
    }

    public EntradaTS getSimbolo() {
        return simbolo;
    }

    public int getTerceto() {
        return terceto;
    }

    public String getTipo() {
        return tipo;
    }

    public Number getValor() {
        return valor;
    }

    @Override
    public String toString() {
        if (simbolo != null) {
            return simbolo.getLexema();
        }
        return "[" + terceto + "]";
    }
}
