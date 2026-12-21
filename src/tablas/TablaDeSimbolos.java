package tablas;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;

public class TablaDeSimbolos {

    private final HashMap<String, EntradaTS> tabla = new HashMap<>();

    public EntradaTS buscar(String lexema) {
        return tabla.get(lexema);
    }

    public EntradaTS buscarOInsertar(String lexema, EntradaTS entradaNueva) {
        EntradaTS existente = tabla.get(lexema);
        if (existente != null) {
            return existente;
        }
        tabla.put(lexema, entradaNueva);
        return entradaNueva;
    }

    // La constante con ese valor, con el lexema que le daria el lexico (4$s, 2.5, 1.0s-5). Si no esta, se agrega
    public EntradaTS constante(String tipo, Number valor) {
        String lexema;
        Number numero;
        if (tipo.equals(EntradaTS.TIPO_SHORTINT)) {
            numero = valor.intValue();
            lexema = numero + "$s";
        } else {
            numero = valor.doubleValue();
            lexema = Double.toString(valor.doubleValue()).replace('E', 's');
        }
        return buscarOInsertar(lexema, new EntradaTS(lexema, tipo, EntradaTS.USO_CONSTANTE, numero));
    }

    public void eliminar(String lexema) {
        tabla.remove(lexema);
    }

    // Borra los identificadores que dejo el lexico y que el parser nunca declaro
    public void eliminarSinUso() {
        ArrayList<String> lexemas = new ArrayList<>(tabla.keySet());
        for (String lexema : lexemas) {
            if (tabla.get(lexema).getUso().isEmpty()) {
                tabla.remove(lexema);
            }
        }
    }

    // Ordenadas por lexema: para leer la tabla mas facil y para que el .asm no cambie entre corridas
    public ArrayList<EntradaTS> entradasOrdenadas() {
        ArrayList<String> lexemas = new ArrayList<>(tabla.keySet());
        Collections.sort(lexemas);
        ArrayList<EntradaTS> entradas = new ArrayList<>();
        for (String lexema : lexemas) {
            entradas.add(tabla.get(lexema));
        }
        return entradas;
    }

    public void imprimir() {
        System.out.println();
        System.out.println("TABLA DE SIMBOLOS");
        System.out.println("Lexema | Uso | Tipo | Valor");

        for (EntradaTS entrada : entradasOrdenadas()) {
            String lexema = entrada.getLexema();
            String valor = "-";
            if (entrada.getValor() != null) {
                valor = entrada.getValor().toString();
            }
            System.out.println(lexema + " | " + textoOGuion(entrada.getUso()) + " | "
                    + textoOGuion(entrada.getTipo()) + " | " + valor);
            imprimirDetalle(entrada);
        }
        System.out.println("Total de simbolos: " + tabla.size());
    }

    // Lo que se guarda aparte para las funciones, los metodos y las clases
    private void imprimirDetalle(EntradaTS entrada) {
        if (!entrada.getParametros().isEmpty()) {
            System.out.println("    parametros: " + listar(entrada.getParametros()));
        }
        if (!entrada.getCodigo().isEmpty()) {
            System.out.println("    codigo: " + entrada.getCodigo());
        }
        if (!entrada.getAtributos().isEmpty()) {
            System.out.println("    atributos: " + listar(entrada.getAtributos()));
        }
        if (!entrada.getPadres().isEmpty()) {
            System.out.println("    padres: " + listarNombres(entrada.getPadres()));
        }
    }

    private String listarNombres(ArrayList<EntradaTS> entradas) {
        String texto = "";
        for (EntradaTS entrada : entradas) {
            if (!texto.isEmpty()) {
                texto = texto + ", ";
            }
            texto = texto + entrada.getLexema();
        }
        return texto;
    }

    private String listar(ArrayList<EntradaTS> entradas) {
        String texto = "";
        for (EntradaTS entrada : entradas) {
            if (!texto.isEmpty()) {
                texto = texto + ", ";
            }
            texto = texto + entrada.getLexema() + " (" + textoOGuion(entrada.getTipo()) + ")";
        }
        return texto;
    }

    private String textoOGuion(String texto) {
        if (texto.isEmpty()) {
            return "-";
        }
        return texto;
    }
}
