package codigo;

public class Terceto {

    private final String operador;
    private Operando operando1;
    private Operando operando2;
    private final String tipo;
    private String auxiliar;       // la variable donde queda el resultado en el assembler (null si no deja ninguno)

    public Terceto(String operador, Operando operando1, Operando operando2, String tipo) {
        this.operador = operador;
        this.operando1 = operando1;
        this.operando2 = operando2;
        this.tipo = tipo;
    }

    public String getAuxiliar() {
        return auxiliar;
    }

    public void setAuxiliar(String auxiliar) {
        this.auxiliar = auxiliar;
    }

    public String getOperador() {
        return operador;
    }

    public Operando getOperando1() {
        return operando1;
    }

    public void setOperando1(Operando operando1) {
        this.operando1 = operando1;
    }

    public Operando getOperando2() {
        return operando2;
    }

    public void setOperando2(Operando operando2) {
        this.operando2 = operando2;
    }

    public String getTipo() {
        return tipo;
    }

    @Override
    public String toString() {
        return "( " + operador + " , " + mostrar(operando1) + " , " + mostrar(operando2) + " )";
    }

    private String mostrar(Operando operando) {
        if (operando == null) {
            return "-";
        }
        return operando.toString();
    }
}
