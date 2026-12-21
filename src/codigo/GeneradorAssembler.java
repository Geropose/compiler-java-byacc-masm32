package codigo;

import java.io.FileWriter;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.HashMap;
import tablas.EntradaTS;
import tablas.TablaDeSimbolos;

public class GeneradorAssembler {

    private final CodigoIntermedio codigo;
    private final TablaDeSimbolos tabla;

    private final ArrayList<String> datos = new ArrayList<>();
    private final ArrayList<String> instrucciones = new ArrayList<>();

    // Constantes singlef y cadenas: van en .data con un nombre armado con un contador
    private final HashMap<EntradaTS, String> nombresEnData = new HashMap<>();
    private int constantes = 0;
    private int cadenas = 0;
    private int auxiliares = 0;
    private final ArrayList<String> direcciones = new ArrayList<>();

    public GeneradorAssembler(CodigoIntermedio codigo, TablaDeSimbolos tabla) {
        this.codigo = codigo;
        this.tabla = tabla;
    }

    public void generar(String ruta) throws IOException {
        instrucciones.add("start:");
        generarLista(0);
        instrucciones.add("    invoke ExitProcess, 0");
        for (int numero = 1; numero < codigo.getListas().size(); numero++) {
            generarLista(numero);
        }
        generarRutinasDeError();
        generarDatos();
        escribir(ruta);
    }

    private void generarRutinasDeError() {
        instrucciones.add("");
        instrucciones.add("; Errores en ejecucion");
        rutinaDeError("@error_division_cero", "@mensaje_division_cero");
        rutinaDeError("@error_overflow_suma", "@mensaje_overflow_suma");
        rutinaDeError("@error_overflow_producto", "@mensaje_overflow_producto");
        rutinaDeError("@error_recursion", "@mensaje_recursion");
    }

    private void rutinaDeError(String etiqueta, String mensaje) {
        instrucciones.add(etiqueta + ":");
        instruccion("invoke crt_printf, ADDR @formato_cadena, ADDR " + mensaje);
        instruccion("invoke ExitProcess, 1");
    }

    // Nombres en el assembler
    // El nombre de un simbolo: _ y el lexema con los ':' cambiados por '@' (x:prueba:f -> _x@prueba@f).
    private String nombre(EntradaTS simbolo) {
        if (simbolo.getUso().equals(EntradaTS.USO_CONSTANTE) && simbolo.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
            return String.valueOf(simbolo.getValor().intValue());
        }
        if (simbolo.getUso().equals(EntradaTS.USO_CONSTANTE) || simbolo.getUso().equals(EntradaTS.USO_CADENA)) {
            String nombre = nombresEnData.get(simbolo);
            if (nombre == null) {
                if (simbolo.getUso().equals(EntradaTS.USO_CADENA)) {
                    cadenas++;
                    nombre = "@cad" + cadenas;
                } else {
                    constantes++;
                    nombre = "@cte" + constantes;
                }
                nombresEnData.put(simbolo, nombre);
            }
            return nombre;
        }
        if (simbolo.getUso().equals(EntradaTS.USO_AUXILIAR)) {
            return simbolo.getLexema();
        }
        return "_" + simbolo.getLexema().replace(':', '@');
    }

    private String operando(Operando operando, ArrayList<Terceto> lista) {
        if (operando.getSimbolo() != null) {
            return nombre(operando.getSimbolo());
        }
        Terceto terceto = lista.get(operando.getTerceto());
        if (terceto.getOperador().equals("[]")) {
            instruccion("MOV ECX, " + terceto.getAuxiliar());
            if (terceto.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
                return "REAL4 PTR [ECX]";
            }
            return "BYTE PTR [ECX]";
        }
        return terceto.getAuxiliar();
    }

    private String nombreRetorno(EntradaTS funcion) {
        return "@ret" + nombre(funcion);
    }

    private String nombrePosicion(EntradaTS objeto, int posicion) {
        return nombre(objeto) + "@" + posicion;
    }

    private void generarLista(int numero) {
        ArrayList<Terceto> lista = codigo.getListas().get(numero);
        instrucciones.add("");
        instrucciones.add("; " + codigo.getTitulo(numero));
        if (codigo.getFuncion(numero) != null) {
            instrucciones.add(nombre(codigo.getFuncion(numero)) + ":");
        }

        // Primera pasada: se marcan los tercetos a los que llega un BF o un BI.
        // Hay un lugar de mas para los saltos que van al final de la lista
        boolean[] esDestino = new boolean[lista.size() + 1];
        for (Terceto terceto : lista) {
            if (terceto.getOperador().equals("BF")) {
                esDestino[terceto.getOperando2().getTerceto()] = true;
            } else if (terceto.getOperador().equals("BI")) {
                esDestino[terceto.getOperando1().getTerceto()] = true;
            }
        }

        // Segunda pasada: el codigo, con la etiqueta antes de cada terceto marcado
        for (int i = 0; i < lista.size(); i++) {
            Terceto terceto = lista.get(i);
            if (esDestino[i]) {
                instrucciones.add(etiqueta(numero, i) + ":");
            }
            instrucciones.add("; " + String.format("%-4d", i) + terceto);
            generarTerceto(terceto, lista, numero);
        }
        if (esDestino[lista.size()]) {
            instrucciones.add(etiqueta(numero, lista.size()) + ":");
        }
    }

    private String etiqueta(int lista, int terceto) {
        return "L" + lista + "_" + terceto;
    }

    private void generarTerceto(Terceto terceto, ArrayList<Terceto> lista, int numeroLista) {
        String operador = terceto.getOperador();
        boolean aritmetico = operador.equals("+") || operador.equals("-") || operador.equals("*") || operador.equals("/");
        boolean comparacion = terceto.getTipo().equals(Operando.TIPO_BOOLEANO);

        if (operador.equals("BF")) {
            generarSaltoPorFalso(terceto, lista, numeroLista);
            return;
        }
        if (operador.equals("BI")) {
            instruccion("JMP " + etiqueta(numeroLista, terceto.getOperando1().getTerceto()));
            return;
        }

        if (aritmetico || operador.equals("TOSF") || operador.equals("CALL") || operador.equals("[]")) {
            crearAuxiliar(terceto);
        }
        if (operador.equals("CALL")) {
            generarLlamada(terceto, codigo.getFuncion(numeroLista));
        } else if (operador.equals("RET")) {
            generarRetorno(terceto, lista, codigo.getFuncion(numeroLista));
        } else if (operador.equals("[]")) {
            generarAcceso(terceto);
        } else if (aritmetico) {
            generarOperacion(terceto, lista);
        } else if (comparacion) {
            generarComparacion(terceto, lista);
        } else if (operador.equals("TOSF")) {
            generarConversion(terceto, lista);
        } else if (operador.equals(":=")) {
            generarAsignacion(terceto, lista);
        } else if (operador.equals("POUT")) {
            generarPout(terceto, lista);
        }
    }

    private void crearAuxiliar(Terceto terceto) {
        auxiliares++;
        String nombre = "@aux" + auxiliares;
        tabla.buscarOInsertar(nombre, new EntradaTS(nombre, terceto.getTipo(), EntradaTS.USO_AUXILIAR, null));
        terceto.setAuxiliar(nombre);
    }

    private void instruccion(String texto) {
        instrucciones.add("    " + texto);
    }

    private void generarOperacion(Terceto terceto, ArrayList<Terceto> lista) {
        String operador = terceto.getOperador();
        if (terceto.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            if (operador.equals("/")) {
                // chequeo a: el divisor no puede ser cero (-0.0 tambien da igual a 0.0)
                instruccion("FLD " + operando(terceto.getOperando2(), lista));
                instruccion("FCOMP @cero");
                instruccion("FSTSW AX");
                instruccion("SAHF");
                instruccion("JE @error_division_cero");
            }
            instruccion("FLD " + operando(terceto.getOperando1(), lista));
            String op2 = operando(terceto.getOperando2(), lista);
            if (operador.equals("+")) {
                instruccion("FADD " + op2);
            } else if (operador.equals("-")) {
                instruccion("FSUB " + op2);
            } else if (operador.equals("*")) {
                instruccion("FMUL " + op2);
                instruccion("FLD ST(0)");
                instruccion("FABS");
                instruccion("FCOMP @max_singlef");
                instruccion("FSTSW AX");
                instruccion("SAHF");
                instruccion("JA @error_overflow_producto");
            } else {
                instruccion("FDIV " + op2);
            }
            instruccion("FSTP " + terceto.getAuxiliar());
            return;
        }
        instruccion("MOV AL, " + operando(terceto.getOperando1(), lista));
        if (operador.equals("/")) {
            // se divide en 16 bits: con IDIV de 8 bits, -128 / -1 no entra en AL y el programa se cae
            instruccion("CBW");
            instruccion("CWD");
            instruccion("MOV BL, " + operando(terceto.getOperando2(), lista));
            // chequeo: el divisor no puede ser cero
            instruccion("CMP BL, 0");
            instruccion("JE @error_division_cero");
            instruccion("MOVSX BX, BL");
            instruccion("IDIV BX");
        } else {
            instruccion("MOV BL, " + operando(terceto.getOperando2(), lista));
            if (operador.equals("+")) {
                instruccion("ADD AL, BL");
                // chequeo: el flag de overflow se prende si el resultado no entra en -128..127
                instruccion("JO @error_overflow_suma");
            } else if (operador.equals("-")) {
                instruccion("SUB AL, BL");
            } else {
                instruccion("IMUL BL");
            }
        }
        instruccion("MOV " + terceto.getAuxiliar() + ", AL");
    }

    // < > <= >= == !=. No lleva auxiliar: el resultado queda en los flags para el BF que viene despues
    private void generarComparacion(Terceto terceto, ArrayList<Terceto> lista) {
        if (terceto.getOperando1().getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            instruccion("FLD " + operando(terceto.getOperando1(), lista));
            instruccion("FCOMP " + operando(terceto.getOperando2(), lista));
            // los flags del coprocesador se pasan a los del procesador
            instruccion("FSTSW AX");
            instruccion("SAHF");
        } else {
            instruccion("MOV AL, " + operando(terceto.getOperando1(), lista));
            instruccion("CMP AL, " + operando(terceto.getOperando2(), lista));
        }
    }

    // (BF, [comparacion], destino): salta si la comparacion dio falso, con el salto contrario al comparador.
    // La comparacion es siempre el terceto anterior, asi que los flags no cambiaron
    private void generarSaltoPorFalso(Terceto terceto, ArrayList<Terceto> lista, int numeroLista) {
        Terceto comparacion = lista.get(terceto.getOperando1().getTerceto());
        String comparador = comparacion.getOperador();
        String salto;
        if (comparador.equals("==")) {
            salto = "JNE";
        } else if (comparador.equals("!=")) {
            salto = "JE";
        } else if (comparacion.getOperando1().getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            if (comparador.equals("<")) {
                salto = "JAE";
            } else if (comparador.equals(">")) {
                salto = "JBE";
            } else if (comparador.equals("<=")) {
                salto = "JA";
            } else {
                salto = "JB";
            }
        } else {
            // shortint: saltos con signo
            if (comparador.equals("<")) {
                salto = "JGE";
            } else if (comparador.equals(">")) {
                salto = "JLE";
            } else if (comparador.equals("<=")) {
                salto = "JG";
            } else {
                salto = "JL";
            }
        }
        instruccion(salto + " " + etiqueta(numeroLista, terceto.getOperando2().getTerceto()));
    }

    private void generarConversion(Terceto terceto, ArrayList<Terceto> lista) {
        convertir(operando(terceto.getOperando1(), lista), terceto.getAuxiliar());
    }

    private void convertir(String origen, String destino) {
        instruccion("MOV AL, " + origen);
        instruccion("CBW");
        instruccion("MOV @conversion, AX");
        instruccion("FILD @conversion");
        instruccion("FSTP " + destino);
    }

    private void generarAsignacion(Terceto terceto, ArrayList<Terceto> lista) {
        EntradaTS destino = terceto.getOperando1().getSimbolo();
        if (destino != null && destino.getUso().equals(EntradaTS.USO_OBJETO)) {
            // entre objetos (tema 24): posicion por posicion. El TP3 ya controlo que sean compatibles
            EntradaTS origen = terceto.getOperando2().getSimbolo();
            ArrayList<EntradaTS> posiciones = tabla.buscar(destino.getTipo()).posiciones();
            for (int i = 0; i < posiciones.size(); i++) {
                copiar(nombrePosicion(origen, i), nombrePosicion(destino, i), posiciones.get(i).getTipo());
            }
            return;
        }
        if (terceto.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            instruccion("FLD " + operando(terceto.getOperando2(), lista));
            instruccion("FSTP " + operando(terceto.getOperando1(), lista));
        } else {
            instruccion("MOV AL, " + operando(terceto.getOperando2(), lista));
            instruccion("MOV " + operando(terceto.getOperando1(), lista) + ", AL");
        }
    }

    private void generarAcceso(Terceto terceto) {
        EntradaTS objeto = terceto.getOperando1().getSimbolo();
        EntradaTS indice = terceto.getOperando2().getSimbolo();
        direcciones.add(terceto.getAuxiliar());
        if (indice.getUso().equals(EntradaTS.USO_CONSTANTE)) {
            instruccion("MOV " + terceto.getAuxiliar() + ", OFFSET " + nombrePosicion(objeto, indice.getValor().intValue()));
            return;
        }
        // indice variable: las posiciones estan seguidas y son todas del mismo tipo,
        // asi que la direccion es la de la primera mas indice por tamano
        int tamano = 1;
        if (terceto.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            tamano = 4;
        }
        instruccion("MOVSX EAX, " + nombre(indice));
        instruccion("IMUL EAX, EAX, " + tamano);
        instruccion("ADD EAX, OFFSET " + nombrePosicion(objeto, 0));
        instruccion("MOV " + terceto.getAuxiliar() + ", EAX");
    }

    private void copiar(String origen, String destino, String tipo) {
        if (tipo.equals(EntradaTS.TIPO_SINGLEF)) {
            instruccion("FLD " + origen);
            instruccion("FSTP " + destino);
        } else {
            instruccion("MOV AL, " + origen);
            instruccion("MOV " + destino + ", AL");
        }
    }

    private void generarLlamada(Terceto terceto, EntradaTS actual) {
        EntradaTS funcion = terceto.getOperando1().getSimbolo();
        Operando objeto = terceto.getOperando2();
        // chequeo i: si la funcion se llama a si misma, al llegar aca se corta el programa
        if (actual != null && actual.getLexema().equals(funcion.getLexema())) {
            instruccion("JMP @error_recursion");
            return;
        }
        if (objeto != null) {
            copiarAtributos(objeto.getSimbolo(), true);
        }
        instruccion("CALL " + nombre(funcion));
        if (objeto != null) {
            copiarAtributos(objeto.getSimbolo(), false);
        }
        copiar(nombreRetorno(funcion), terceto.getAuxiliar(), funcion.getTipo());
    }

    private void copiarAtributos(EntradaTS objeto, boolean haciaLaClase) {
        ArrayList<EntradaTS> posiciones = tabla.buscar(objeto.getTipo()).posiciones();
        // en un diamante el mismo atributo aparece dos veces; se usa solo la primera, segun el orden del extends
        ArrayList<EntradaTS> copiados = new ArrayList<>();
        for (int i = 0; i < posiciones.size(); i++) {
            EntradaTS atributo = posiciones.get(i);
            if (copiados.contains(atributo)) {
                continue;
            }
            copiados.add(atributo);
            if (haciaLaClase) {
                copiar(nombrePosicion(objeto, i), nombre(atributo), atributo.getTipo());
            } else {
                copiar(nombre(atributo), nombrePosicion(objeto, i), atributo.getTipo());
            }
        }
    }

    private void generarRetorno(Terceto terceto, ArrayList<Terceto> lista, EntradaTS funcion) {
        if (funcion == null) {
            instruccion("invoke ExitProcess, 0");
            return;
        }
        String valor = operando(terceto.getOperando1(), lista);
        if (funcion.getTipo().equals(EntradaTS.TIPO_SINGLEF) && terceto.getTipo().equals(EntradaTS.TIPO_SHORTINT)) {
            // conversion implicita un ret de un shortint en una auto function singlef
            convertir(valor, nombreRetorno(funcion));
        } else {
            copiar(valor, nombreRetorno(funcion), funcion.getTipo());
        }
        instruccion("RET");
    }

    private void generarPout(Terceto terceto, ArrayList<Terceto> lista) {
        String valor = operando(terceto.getOperando1(), lista);
        String tipo = terceto.getOperando1().getTipo();
        if (tipo.equals(EntradaTS.TIPO_CADENA)) {
            instruccion("invoke crt_printf, ADDR @formato_cadena, ADDR " + valor);
        } else if (tipo.equals(EntradaTS.TIPO_SINGLEF)) {
            instruccion("FLD " + valor);
            instruccion("FSTP @doble");
            instruccion("invoke crt_printf, ADDR @formato_flotante, @doble");
        } else {
            instruccion("MOV AL, " + valor);
            instruccion("MOVSX EAX, AL");
            instruccion("invoke crt_printf, ADDR @formato_entero, EAX");
        }
    }


    private void generarDatos() {
        datos.add("@formato_cadena db \"%s\", 10, 0");
        datos.add("@formato_entero db \"%d\", 10, 0");
        datos.add("@formato_flotante db \"%f\", 10, 0");
        datos.add("@doble REAL8 0.0");          // printf imprime un singlef como REAL8
        datos.add("@conversion dw 0");          // para el tosf
        datos.add("@cero REAL4 0.0");           // para controlar el divisor de los singlef
        datos.add("@mensaje_division_cero db \"Error en ejecucion: division por cero\", 0");
        datos.add("@mensaje_overflow_suma db \"Error en ejecucion: overflow en una suma de enteros\", 0");
        datos.add("@max_singlef REAL4 3.40282347E+38");    // el maximo de singlef del TP1
        datos.add("@mensaje_overflow_producto db \"Error en ejecucion: overflow en un producto de flotantes\", 0");
        datos.add("@mensaje_recursion db \"Error en ejecucion: una funcion no puede invocarse a si misma\", 0");
        for (EntradaTS simbolo : tabla.entradasOrdenadas()) {
            declarar(simbolo);
        }
    }

    private void declarar(EntradaTS simbolo) {
        String uso = simbolo.getUso();
        if (direcciones.contains(simbolo.getLexema())) {
            datos.add(nombre(simbolo) + " dd 0");
        } else if (uso.equals(EntradaTS.USO_VARIABLE) || uso.equals(EntradaTS.USO_PARAMETRO) || uso.equals(EntradaTS.USO_ATRIBUTO)
                || uso.equals(EntradaTS.USO_AUXILIAR)) {
            datos.add(nombre(simbolo) + " " + reservar(simbolo.getTipo()));
        } else if (uso.equals(EntradaTS.USO_FUNCION) || uso.equals(EntradaTS.USO_FUNCION_AUTO) || uso.equals(EntradaTS.USO_METODO)) {
            if (!simbolo.getTipo().isEmpty()) {
                datos.add(nombreRetorno(simbolo) + " " + reservar(simbolo.getTipo()));
            }
        } else if (uso.equals(EntradaTS.USO_OBJETO)) {
            ArrayList<EntradaTS> posiciones = tabla.buscar(simbolo.getTipo()).posiciones();
            for (int i = 0; i < posiciones.size(); i++) {
                datos.add(nombrePosicion(simbolo, i) + " " + reservar(posiciones.get(i).getTipo()));
            }
        } else if (uso.equals(EntradaTS.USO_CONSTANTE) && simbolo.getTipo().equals(EntradaTS.TIPO_SINGLEF)) {
            datos.add(nombre(simbolo) + " REAL4 " + simbolo.getValor().doubleValue());
        } else if (uso.equals(EntradaTS.USO_CADENA)) {
            datos.add(nombre(simbolo) + " " + cadena(simbolo.getLexema()));
        }
    }

    private String reservar(String tipo) {
        if (tipo.equals(EntradaTS.TIPO_SINGLEF)) {
            return "REAL4 0.0";
        }
        return "db 0";
    }

    private String cadena(String lexema) {
        if (lexema.equals("\"\"")) {
            return "db 0";
        }
        return "db " + lexema + ", 0";
    }

    private void escribir(String ruta) throws IOException {
        PrintWriter archivo = new PrintWriter(new FileWriter(ruta));
        archivo.println(".386");
        archivo.println(".model flat, stdcall");
        archivo.println("option casemap :none");
        archivo.println("include windows.inc");
        archivo.println("include kernel32.inc");
        archivo.println("include msvcrt.inc");
        archivo.println("includelib kernel32.lib");
        archivo.println("includelib msvcrt.lib");
        archivo.println();
        archivo.println(".data");
        for (String linea : datos) {
            archivo.println(linea);
        }
        archivo.println();
        archivo.println(".code");
        for (String linea : instrucciones) {
            archivo.println(linea);
        }
        archivo.println();
        archivo.println("end start");
        archivo.close();
    }
}
