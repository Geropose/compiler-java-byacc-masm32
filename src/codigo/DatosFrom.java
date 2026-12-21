package codigo;

public class DatosFrom {

    private final Operando variable;
    private final Operando paso;
    private final boolean ascendente;
    private final int condicion;         // numero del terceto de la condicion, a donde vuelve el BI
    private final int saltoFalso;        // numero del BF que sale del bucle

    public DatosFrom(Operando variable, Operando paso, boolean ascendente, int condicion, int saltoFalso) {
        this.variable = variable;
        this.paso = paso;
        this.ascendente = ascendente;
        this.condicion = condicion;
        this.saltoFalso = saltoFalso;
    }

    public Operando getVariable() {
        return variable;
    }

    public Operando getPaso() {
        return paso;
    }

    public boolean esAscendente() {
        return ascendente;
    }

    public int getCondicion() {
        return condicion;
    }

    public int getSaltoFalso() {
        return saltoFalso;
    }
}
