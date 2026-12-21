package tablas;

import java.util.HashMap;

public class Token {

    public static final int ID          = 257;
    public static final int CTE_INT     = 258;
    public static final int CTE_FLOAT   = 259;
    public static final int CTE_STRING  = 260;
    public static final int PR_IF       = 261;
    public static final int PR_ELSE     = 262;
    public static final int PR_END_IF   = 263;
    public static final int PR_BEGIN    = 264;
    public static final int PR_END      = 265;
    public static final int PR_POUT     = 266;
    public static final int PR_RET      = 267;
    public static final int PR_CLASS    = 268;
    public static final int PR_FUNCTION = 269;
    public static final int PR_SHORTINT = 270;
    public static final int PR_SINGLEF  = 271;
    public static final int OP_ASIGNACION  = 272;
    public static final int OP_MAYOR_IGUAL = 273;
    public static final int OP_MENOR_IGUAL = 274;
    public static final int OP_IGUAL       = 275;
    public static final int OP_DISTINTO    = 276;
    public static final int PR_FROM     = 277;
    public static final int PR_TO       = 278;
    public static final int PR_BY       = 279;
    public static final int PR_REPEAT   = 280;
    public static final int PR_AUTO     = 281;
    public static final int PR_COMPTIME = 282;
    public static final int PR_EXTENDS  = 283;
    public static final int PR_TOSF     = 284;
    public static final int OP_SUMA         = '+';
    public static final int OP_RESTA        = '-';
    public static final int OP_MULTIPLICA   = '*';
    public static final int OP_DIVIDE       = '/';
    public static final int OP_ASIGNA_IGUAL = '=';
    public static final int OP_MAYOR        = '>';
    public static final int OP_MENOR        = '<';
    public static final int PARENTESIS_A    = '(';
    public static final int PARENTESIS_C    = ')';
    public static final int COMA            = ',';
    public static final int PUNTO_Y_COMA    = ';';
    public static final int CORCHETE_A      = '[';
    public static final int CORCHETE_C      = ']';
    public static final int PUNTO           = '.';

    private static final HashMap<Integer, String> NOMBRES = new HashMap<>();

    static {
        NOMBRES.put(ID,          "ID");
        NOMBRES.put(CTE_INT,     "CTE_INT");
        NOMBRES.put(CTE_FLOAT,   "CTE_FLOAT");
        NOMBRES.put(CTE_STRING,  "CTE_STRING");
        NOMBRES.put(PR_IF,       "IF");
        NOMBRES.put(PR_ELSE,     "ELSE");
        NOMBRES.put(PR_END_IF,   "END_IF");
        NOMBRES.put(PR_BEGIN,    "BEGIN");
        NOMBRES.put(PR_END,      "END");
        NOMBRES.put(PR_POUT,     "POUT");
        NOMBRES.put(PR_RET,      "RET");
        NOMBRES.put(PR_CLASS,    "CLASS");
        NOMBRES.put(PR_FUNCTION, "FUNCTION");
        NOMBRES.put(PR_SHORTINT, "SHORTINT");
        NOMBRES.put(PR_SINGLEF,  "SINGLEF");
        NOMBRES.put(OP_ASIGNACION,  "OP_ASIGNACION");
        NOMBRES.put(OP_MAYOR_IGUAL, "OP_MAYOR_IGUAL");
        NOMBRES.put(OP_MENOR_IGUAL, "OP_MENOR_IGUAL");
        NOMBRES.put(OP_IGUAL,       "OP_IGUAL");
        NOMBRES.put(OP_DISTINTO,    "OP_DISTINTO");
        NOMBRES.put(OP_SUMA,         "+");
        NOMBRES.put(OP_RESTA,        "-");
        NOMBRES.put(OP_MULTIPLICA,   "*");
        NOMBRES.put(OP_DIVIDE,       "/");
        NOMBRES.put(OP_ASIGNA_IGUAL, "=");
        NOMBRES.put(OP_MAYOR,        ">");
        NOMBRES.put(OP_MENOR,        "<");
        NOMBRES.put(PARENTESIS_A,    "(");
        NOMBRES.put(PARENTESIS_C,    ")");
        NOMBRES.put(COMA,            ",");
        NOMBRES.put(PUNTO_Y_COMA,    ";");
        NOMBRES.put(CORCHETE_A,      "[");
        NOMBRES.put(CORCHETE_C,      "]");
        NOMBRES.put(PUNTO,           ".");
        NOMBRES.put(PR_FROM,     "FROM");
        NOMBRES.put(PR_TO,       "TO");
        NOMBRES.put(PR_BY,       "BY");
        NOMBRES.put(PR_REPEAT,   "REPEAT");
        NOMBRES.put(PR_AUTO,     "AUTO");
        NOMBRES.put(PR_COMPTIME, "COMPTIME");
        NOMBRES.put(PR_EXTENDS,  "EXTENDS");
        NOMBRES.put(PR_TOSF,     "TOSF");
    }

    private final int codigo;
    private final EntradaTS entrada;

    public Token(int codigo) {
        this(codigo, null);
    }

    public Token(int codigo, EntradaTS entrada) {
        this.codigo = codigo;
        this.entrada = entrada;
    }

    public int getCodigo() {
        return codigo;
    }

    public EntradaTS getEntrada() {
        return entrada;
    }

    public static String nombreDeToken(int codigo) {
        String nombre = NOMBRES.get(codigo);
        if (nombre == null) {
            nombre = "DESCONOCIDO";
        }
        return nombre;
    }

    @Override
    public String toString() {
        String texto = "<" + nombreDeToken(codigo) + ", " + codigo;
        if (entrada != null) {
            texto = texto + ", TS: \"" + entrada.getLexema() + "\"";
        }
        return texto + ">";
    }
}
