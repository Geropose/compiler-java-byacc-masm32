package codigo;

import java.util.ArrayList;
import tablas.EntradaTS;

// Una lista de tercetos para el programa principal y otra para cada funcion y metodo
public class CodigoIntermedio {

    // El titulo, la funcion y la lista de cada bloque van en la misma posicion, en el orden en que se declararon
    private final ArrayList<String> titulos = new ArrayList<>();
    private final ArrayList<EntradaTS> funciones = new ArrayList<>();   // null en el programa principal
    private final ArrayList<ArrayList<Terceto>> listas = new ArrayList<>();

    // Listas abiertas: los tercetos se agregan en la ultima
    private final ArrayList<ArrayList<Terceto>> pila = new ArrayList<>();

    public CodigoIntermedio() {
        abrirLista("PROGRAMA PRINCIPAL main", null);
    }

    // El nombre del programa se conoce despues de crear su lista
    public void nombrarPrograma(String nombre) {
        titulos.set(0, "PROGRAMA PRINCIPAL " + nombre);
    }

    public void abrirLista(String titulo, EntradaTS funcion) {
        ArrayList<Terceto> lista = new ArrayList<>();
        titulos.add(titulo);
        funciones.add(funcion);
        listas.add(lista);
        pila.add(lista);
    }

    // Vuelve a la lista anterior. La del programa principal no se cierra nunca.
    public void cerrarLista() {
        if (pila.size() > 1) {
            pila.remove(pila.size() - 1);
        }
    }

    private ArrayList<Terceto> listaActual() {
        return pila.get(pila.size() - 1);
    }

    // Devuelve el numero del terceto, que es su posicion en la lista
    public int agregar(Terceto terceto) {
        listaActual().add(terceto);
        return listaActual().size() - 1;
    }

    public int proximoNumero() {
        return listaActual().size();
    }

    // Saca desde el terceto numero hasta el final de la lista actual
    public void descartarDesde(int numero) {
        while (listaActual().size() > numero) {
            listaActual().remove(listaActual().size() - 1);
        }
    }

    // Completa a donde salta un BF o un BI que se genero sin destino
    public void completarSalto(int numero, int destino) {
        Terceto salto = listaActual().get(numero);
        Operando haciaDonde = new Operando(destino, "");
        if (salto.getOperador().equals("BI")) {
            salto.setOperando1(haciaDonde);
        } else {
            salto.setOperando2(haciaDonde);
        }
    }

    public ArrayList<ArrayList<Terceto>> getListas() {
        return listas;
    }

    public String getTitulo(int lista) {
        return titulos.get(lista);
    }

    public EntradaTS getFuncion(int lista) {
        return funciones.get(lista);
    }

    public void imprimir(String titulo) {
        System.out.println(titulo);
        for (int i = 0; i < listas.size(); i++) {
            System.out.println();
            System.out.println(titulos.get(i));
            ArrayList<Terceto> lista = listas.get(i);
            if (lista.isEmpty()) {
                System.out.println("(sin tercetos)");
            }
            for (int numero = 0; numero < lista.size(); numero++) {
                System.out.println(String.format("%-4d", numero) + lista.get(numero));
            }
        }
    }
}
