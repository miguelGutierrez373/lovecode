import java.util.*;

public class Main {


    private static final String URL  = "jdbc:mysql://192.168.1.39:3306/lovecode";
    private static final String USER = "root_proyecto";
    private static final String PASS = "1234";
    private static final Scanner scanner = new Scanner(System.in);
    private static DatabaseManager db;

    public static void main(String[] args) {
        printBanner();

        db = new DatabaseManager(URL, USER, PASS);

        // Intentar conexión inicial
        if (!db.connect()) {
            System.out.println("\nNo se pudo conectar. Revisa los parámetros en Main.java.");
            System.out.println("  Puedes seguir usando el menú para reconectar.\n");
        }

        // Menú principal
        boolean running = true;
        while (running) {
            printMenu();
            String option = scanner.nextLine().trim();

            switch (option) {
                case "1" -> menuSelectQuery();
                case "2" -> menuCustomQuery();
                case "3" -> menuListTables();
                case "4" -> menuDescribeTable();
                case "5" -> menuUpdateQuery();
                case "6" -> reconnect();
                case "0" -> running = false;
                default  -> System.out.println("  Opción no válida. Intenta de nuevo.\n");
            }
        }

        db.disconnect();
        System.out.println("\n  Hasta luego.\n");
    }

    private static void menuSelectQuery() {
        System.out.println("\n── Consulta rápida (SELECT * FROM tabla) ──");
        System.out.print("  Nombre de la tabla: ");
        String table = scanner.nextLine().trim();

        System.out.print("  Límite de filas (Enter = sin límite): ");
        String limitStr = scanner.nextLine().trim();

        String sql = "SELECT * FROM " + table;
        if (!limitStr.isEmpty()) {
            try {
                int limit = Integer.parseInt(limitStr);
                sql += " LIMIT " + limit;
            } catch (NumberFormatException e) {
                System.out.println("  Límite no válido, se ignorará.");
            }
        }

        System.out.println("\n  SQL: " + sql);
        List<Map<String, String>> results = db.executeQuery(sql);
        DatabaseManager.printResults(results);
    }

    private static void menuCustomQuery() {
        System.out.println("\n── Consulta SQL personalizada (SELECT) ──");
        System.out.println("  Escribe tu consulta (una sola línea):");
        System.out.print("  > ");
        String sql = scanner.nextLine().trim();

        if (sql.isEmpty()) {
            System.out.println("  Consulta vacía.\n");
            return;
        }

        if (!sql.toUpperCase().startsWith("SELECT")) {
            System.out.println("Esta opción solo admite SELECT. Usa la opción 5 para modificaciones.\n");
            return;
        }

        List<Map<String, String>> results = db.executeQuery(sql);
        DatabaseManager.printResults(results);
    }

    private static void menuListTables() {
        System.out.println("\n── Tablas disponibles ──");
        List<String> tables = db.listTables();
        if (tables.isEmpty()) {
            System.out.println("  (No se encontraron tablas o no hay conexión)\n");
        } else {
            tables.forEach(t -> System.out.println("  • " + t));
            System.out.println();
        }
    }

    private static void menuDescribeTable() {
        System.out.println("\n── Describir tabla ──");
        System.out.print("  Nombre de la tabla: ");
        String table = scanner.nextLine().trim();

        List<String> columns = db.listColumns(table);
        if (columns.isEmpty()) {
            System.out.println("  (Sin columnas o tabla no encontrada)\n");
        } else {
            System.out.println("  Columnas de '" + table + "':");
            columns.forEach(c -> System.out.println("    - " + c));
            System.out.println();
        }
    }

    private static void menuUpdateQuery() {
        System.out.println("\n── Ejecutar modificación (INSERT / UPDATE / DELETE) ──");
        System.out.println("  Esta acción modificará datos. Úsala con precaución.");
        System.out.println("  Escribe la sentencia SQL:");
        System.out.print("  > ");
        String sql = scanner.nextLine().trim();

        if (sql.isEmpty()) {
            System.out.println("  Sentencia vacía.\n");
            return;
        }

        System.out.print("  ¿Confirmar ejecución? (s/n): ");
        String confirm = scanner.nextLine().trim().toLowerCase();
        if (confirm.equals("s")) {
            db.executeUpdate(sql);
        } else {
            System.out.println("  Operación cancelada.\n");
        }
    }

    /** Reconecta usando los mismos parámetros */
    private static void reconnect() {
        System.out.println("\n── Reconectando ──");
        if (db.isConnected()) db.disconnect();
        db.connect();
        System.out.println();
    }


    private static void printBanner() {
        System.out.println("""
                
                ╔══════════════════════════════════════╗
                ║    JDBC Database Explorer  v1.0      ║
                ║    Java + JDBC  │  Consola           ║
                ╚══════════════════════════════════════╝
                """);
    }

    private static void printMenu() {
        String status = db != null && db.isConnected() ? "✔ Conectado" : "✘ Sin conexión";
        System.out.println("──────────────────────────────────────");
        System.out.println("  Estado: " + status);
        System.out.println("──────────────────────────────────────");
        System.out.println("  [1] SELECT * FROM tabla");
        System.out.println("  [2] Consulta SELECT personalizada");
        System.out.println("  [3] Listar tablas");
        System.out.println("  [4] Describir tabla (columnas)");
        System.out.println("  [5] INSERT / UPDATE / DELETE");
        System.out.println("  [6] Reconectar");
        System.out.println("  [0] Salir");
        System.out.println("──────────────────────────────────────");
        System.out.print("  Opción: ");
    }
}
