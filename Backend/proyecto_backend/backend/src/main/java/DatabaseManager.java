import java.sql.*;
import java.util.*;


public class DatabaseManager {

    private Connection connection;
    private String url;
    private String user;
    private String password;


    public DatabaseManager(String url, String user, String password) {
        this.url = url;
        this.user = user;
        this.password = password;
    }


    public boolean connect() {
        try {
            connection = DriverManager.getConnection(url, user, password);
            System.out.println("Conexión establecida con: " + url);
            return true;
        } catch (SQLException e) {
            System.err.println("Error al conectar: " + e.getMessage());
            return false;
        }
    }


    public void disconnect() {
        if (connection != null) {
            try {
                connection.close();
                System.out.println("Conexión cerrada.");
            } catch (SQLException e) {
                System.err.println("Error al cerrar la conexión: " + e.getMessage());
            }
        }
    }

    public boolean isConnected() {
        try {
            return connection != null && !connection.isClosed();
        } catch (SQLException e) {
            return false;
        }
    }

    public List<Map<String, String>> executeQuery(String sql) {
        List<Map<String, String>> results = new ArrayList<>();

        if (!isConnected()) {
            System.err.println("No hay conexión activa.");
            return results;
        }

        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            ResultSetMetaData meta = rs.getMetaData();
            int columnCount = meta.getColumnCount();

            // Recoger nombres de columnas
            List<String> columns = new ArrayList<>();
            for (int i = 1; i <= columnCount; i++) {
                columns.add(meta.getColumnLabel(i));
            }

            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                for (String col : columns) {
                    String value = rs.getString(col);
                    row.put(col, value != null ? value : "NULL");
                }
                results.add(row);
            }

        } catch (SQLException e) {
            System.err.println("Error en la consulta: " + e.getMessage());
        }

        return results;
    }

    public int executeUpdate(String sql) {
        if (!isConnected()) {
            System.err.println("No hay conexión activa.");
            return -1;
        }

        try (Statement stmt = connection.createStatement()) {
            int affected = stmt.executeUpdate(sql);
            System.out.println("Filas afectadas: " + affected);
            return affected;
        } catch (SQLException e) {
            System.err.println("Error al ejecutar: " + e.getMessage());
            return -1;
        }
    }

    public static void printResults(List<Map<String, String>> results) {
        if (results.isEmpty()) {
            System.out.println("  (Sin resultados)");
            return;
        }

        // Calcular anchos de columna
        Set<String> columns = results.get(0).keySet();
        Map<String, Integer> widths = new LinkedHashMap<>();
        for (String col : columns) {
            widths.put(col, col.length());
        }
        for (Map<String, String> row : results) {
            for (String col : columns) {
                int len = row.getOrDefault(col, "").length();
                if (len > widths.get(col)) widths.put(col, len);
            }
        }

        StringBuilder separator = new StringBuilder("+");
        for (String col : columns) {
            separator.append("-".repeat(widths.get(col) + 2)).append("+");
        }

        // Cabecera
        System.out.println(separator);
        StringBuilder header = new StringBuilder("|");
        for (String col : columns) {
            header.append(String.format(" %-" + widths.get(col) + "s |", col));
        }
        System.out.println(header);
        System.out.println(separator);

        // Filas
        for (Map<String, String> row : results) {
            StringBuilder line = new StringBuilder("|");
            for (String col : columns) {
                line.append(String.format(" %-" + widths.get(col) + "s |", row.getOrDefault(col, "")));
            }
            System.out.println(line);
        }
        System.out.println(separator);
        System.out.printf("  %d fila(s) encontrada(s)%n%n", results.size());
    }

    public List<String> listTables() {
        List<String> tables = new ArrayList<>();
        if (!isConnected()) return tables;

        try {
            DatabaseMetaData meta = connection.getMetaData();
            ResultSet rs = meta.getTables("lovecode", null, "%", new String[]{"TABLE"});
            while (rs.next()) {
                tables.add(rs.getString("TABLE_NAME"));
            }
            rs.close();
        } catch (SQLException e) {
            System.err.println("Error al listar tablas: " + e.getMessage());
        }
        return tables;
    }

    public List<String> listColumns(String tableName) {
        List<String> columns = new ArrayList<>();
        if (!isConnected()) return columns;

        try {
            DatabaseMetaData meta = connection.getMetaData();
            ResultSet rs = meta.getColumns("lovecode", null, tableName, "%");
            while (rs.next()) {
                String col = rs.getString("COLUMN_NAME");
                String type = rs.getString("TYPE_NAME");
                columns.add(col + " (" + type + ")");
            }
            rs.close();
        } catch (SQLException e) {
            System.err.println("Error al listar columnas: " + e.getMessage());
        }
        return columns;
    }
}
