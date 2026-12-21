package lexico;
import java.io.IOException;

public class Main {
    public static void main(String[] args) throws IOException {
        if (args.length < 1) {
            System.out.println("Error: Debe indicar el archivo a compilar");
            return;
        }
        Fuente fuente = new Fuente(args[0]);
        AnalizadorLexico analizador = new AnalizadorLexico(fuente);
        System.out.println("TOKENS DETECTADOS");
        int codigo = analizador.yylex();
        while (codigo != 0) {
            System.out.println(analizador.getUltimoToken());
            codigo = analizador.yylex();
        }
        analizador.imprimirErroresYWarnings();
        analizador.getTablaDeSimbolos().imprimir();
    }
}
