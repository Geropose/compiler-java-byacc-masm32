package codigo;

import java.util.ArrayList;
import tablas.EntradaTS;
import tablas.TablaDeSimbolos;

// Reduccion Simple sobre los tercetos terminados: un terceto + - * / con dos constantes se calcula, donde se usaba su [n] va la constante, y el terceto se borra, despues se renumera la lista
public class ReduccionSimple {

    private final TablaDeSimbolos tabla;

    public ReduccionSimple(TablaDeSimbolos tabla) {
        this.tabla = tabla;
    }

    public void aplicar(CodigoIntermedio codigo) {
        for (ArrayList<Terceto> lista : codigo.getListas()) {
            reducir(lista);
        }
    }

    public static Number calcular(String operador, Number a, Number b, String tipo) {
        if (tipo.equals(EntradaTS.TIPO_SHORTINT)) {
            long x = a.longValue();
            long y = b.longValue();
            if (operador.equals("+")) {
                return x + y;
            }
            if (operador.equals("-")) {
                return x - y;
            }
            if (operador.equals("*")) {
                return x * y;
            }
            return x / y;
        }
        double x = a.doubleValue();
        double y = b.doubleValue();
        if (operador.equals("+")) {
            return x + y;
        }
        if (operador.equals("-")) {
            return x - y;
        }
        if (operador.equals("*")) {
            return x * y;
        }
        return x / y;
    }

    private void reducir(ArrayList<Terceto> lista) {
        // La constante que reemplaza a cada terceto borrado (null si el terceto queda)
        EntradaTS[] reemplazo = new EntradaTS[lista.size()];

        for (int i = 0; i < lista.size(); i++) {
            Terceto terceto = lista.get(i);
            if (!terceto.getOperador().equals("BI")) {
                terceto.setOperando1(sustituir(terceto.getOperando1(), reemplazo));
            }
            if (!terceto.getOperador().equals("BF")) {
                terceto.setOperando2(sustituir(terceto.getOperando2(), reemplazo));
            }
            if (esAritmetico(terceto) && esConstante(terceto.getOperando1()) && esConstante(terceto.getOperando2())) {
                Number valor = calcular(terceto.getOperador(), terceto.getOperando1().getSimbolo().getValor(),
                        terceto.getOperando2().getSimbolo().getValor(), terceto.getTipo());
                reemplazo[i] = tabla.constante(terceto.getTipo(), valor);
            }
        }

        int[] nuevo = new int[lista.size() + 1];
        int borrados = 0;
        for (int i = 0; i < lista.size(); i++) {
            nuevo[i] = i - borrados;
            if (reemplazo[i] != null) {
                borrados++;
            }
        }
        nuevo[lista.size()] = lista.size() - borrados;

        ArrayList<Terceto> quedan = new ArrayList<>();
        for (int i = 0; i < lista.size(); i++) {
            if (reemplazo[i] == null) {
                Terceto terceto = lista.get(i);
                terceto.setOperando1(renumerar(terceto.getOperando1(), nuevo));
                terceto.setOperando2(renumerar(terceto.getOperando2(), nuevo));
                quedan.add(terceto);
            }
        }
        lista.clear();
        lista.addAll(quedan);
    }

    private boolean esAritmetico(Terceto terceto) {
        String operador = terceto.getOperador();
        return operador.equals("+") || operador.equals("-") || operador.equals("*") || operador.equals("/");
    }

    private boolean esConstante(Operando operando) {
        return operando != null && operando.getSimbolo() != null
                && operando.getSimbolo().getUso().equals(EntradaTS.USO_CONSTANTE);
    }

    private Operando sustituir(Operando operando, EntradaTS[] reemplazo) {
        if (operando == null || operando.getSimbolo() != null || reemplazo[operando.getTerceto()] == null) {
            return operando;
        }
        return new Operando(reemplazo[operando.getTerceto()]);
    }

    private Operando renumerar(Operando operando, int[] nuevo) {
        if (operando == null || operando.getSimbolo() != null) {
            return operando;
        }
        return new Operando(nuevo[operando.getTerceto()], operando.getTipo(), operando.getValor());
    }
}
