package parser;
import codigo.GeneradorAssembler;
import codigo.ReduccionSimple;
import lexico.AnalizadorLexico;
import lexico.Fuente;
import java.io.IOException;

public class Compilador {

    private static final boolean MOSTRAR_TOKENS_Y_ESTRUCTURAS = false;

    public static void main(String[] args) throws IOException {
        if (args.length < 1) {
            System.out.println("Error: Debe indicar el archivo a compilar");
            return;
        }
        Fuente fuente = new Fuente(args[0]);
        AnalizadorLexico lexico = new AnalizadorLexico(fuente);
        Parser parser = new Parser(lexico);
        parser.yyparse();
        parser.terminarAnalisis();

        if (MOSTRAR_TOKENS_Y_ESTRUCTURAS) {
            parser.imprimirTokens();
            parser.imprimirEstructuras();
            System.out.println();
        }
        parser.getCodigo().imprimir("CODIGO INTERMEDIO");
        new ReduccionSimple(lexico.getTablaDeSimbolos()).aplicar(parser.getCodigo());
        System.out.println();
        parser.getCodigo().imprimir("CODIGO INTERMEDIO CON REDUCCION SIMPLE");
        lexico.getErrores().imprimirErrores("ERRORES");
        lexico.getErrores().imprimirWarnings();

        // El assembler solo se genera si no hubo errores. Va antes de la tabla porque le agrega las auxiliares
        System.out.println();
        if (lexico.getErrores().hayErrores()) {
            System.out.println("No se genera codigo Assembler por errores de compilacion.");
        } else {
            String ruta = rutaDelAssembler(args);
            try {
                new GeneradorAssembler(parser.getCodigo(), lexico.getTablaDeSimbolos()).generar(ruta);
                System.out.println("Assembler generado en " + ruta);
            } catch (IOException e) {
                // por ejemplo, si la carpeta del segundo parametro no existe
                System.out.println("No se pudo escribir el assembler en " + ruta);
            }
        }
        lexico.getTablaDeSimbolos().imprimir();
    }

    private static String rutaDelAssembler(String[] args) {
        if (args.length > 1) {
            return args[1];
        }
        String fuente = args[0];
        int punto = fuente.lastIndexOf('.');
        int barra = Math.max(fuente.lastIndexOf('\\'), fuente.lastIndexOf('/'));
        if (punto > barra) {
            fuente = fuente.substring(0, punto);
        }
        return fuente + ".asm";
    }
}
