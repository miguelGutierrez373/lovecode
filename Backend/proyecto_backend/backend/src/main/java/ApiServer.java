import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;

import java.io.*;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.*;

public class ApiServer {

    private static DatabaseManager db;
    private static final int PORT = 8081;

    public static void main(String[] args) throws Exception {
        db = new DatabaseManager(
            "jdbc:mysql://127.0.0.1:3308/lovecode",
            "root",
            "1234"
        );

        if (!db.connect()) {
            System.err.println("No se pudo conectar a la base de datos.");
            return;
        }

        HttpServer server = HttpServer.create(new InetSocketAddress(PORT), 0);
        server.createContext("/api/login",    new LoginHandler());
        server.createContext("/api/registro", new RegistroHandler());
        server.createContext("/api/perfiles", new PerfilesHandler());
        server.createContext("/api/like",     new LikeHandler());
        server.createContext("/api/matches", new MatchesHandler());
        server.createContext("/api/usuario", new UsuarioHandler());
        server.setExecutor(null);
        server.start();
        System.out.println("Servidor iniciado en http://localhost:" + PORT);
    }

    // ── Utilidades ────────────────────────────────────────────

    /** Lee el body de la petición como String */
    static String readBody(HttpExchange ex) throws IOException {
        try (InputStream is = ex.getRequestBody()) {
            return new String(is.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    /** Parsea un body tipo JSON simple {"clave":"valor"} */
    static Map<String, String> parseJson(String json) {
    Map<String, String> map = new LinkedHashMap<>();
    json = json.trim();
    if (json.startsWith("{")) json = json.substring(1);
    if (json.endsWith("}"))   json = json.substring(0, json.length() - 1);

    int i = 0;
    while (i < json.length()) {
        // Leer clave
        while (i < json.length() && (json.charAt(i) == '"' || json.charAt(i) == ' ')) i++;
        int keyStart = i;
        while (i < json.length() && json.charAt(i) != '"' && json.charAt(i) != ':') i++;
        String key = json.substring(keyStart, i).replaceAll("\"", "").trim();
        while (i < json.length() && json.charAt(i) != ':') i++;
        i++; // saltar ':'
        while (i < json.length() && json.charAt(i) == ' ') i++;

        // Leer valor
        String value;
        if (i < json.length() && json.charAt(i) == '"') {
            i++; // saltar '"' inicial
            StringBuilder sb = new StringBuilder();
            while (i < json.length()) {
                char c = json.charAt(i);
                if (c == '"') { i++; break; }
                sb.append(c);
                i++;
            }
            value = sb.toString();
        } else {
            int valStart = i;
            while (i < json.length() && json.charAt(i) != ',' && json.charAt(i) != '}') i++;
            value = json.substring(valStart, i).trim();
        }

        if (!key.isEmpty()) map.put(key, value);
        while (i < json.length() && (json.charAt(i) == ',' || json.charAt(i) == ' ')) i++;
    }
    return map;
}

    static String hashPassword(String password) {
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes(java.nio.charset.StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) {
            return password; // fallback si falla
        }
    }

    /** Envía una respuesta JSON con el código HTTP indicado */
    static void sendJson(HttpExchange ex, int code, String json) throws IOException {
        byte[] bytes = json.getBytes(StandardCharsets.UTF_8);
        ex.getResponseHeaders().add("Content-Type", "application/json; charset=utf-8");
        ex.getResponseHeaders().add("Access-Control-Allow-Origin", "*");
        ex.getResponseHeaders().add("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        ex.getResponseHeaders().add("Access-Control-Allow-Headers", "Content-Type");
        ex.sendResponseHeaders(code, bytes.length);
        try (OutputStream os = ex.getResponseBody()) { os.write(bytes); }
    }

    /** Maneja preflight CORS (OPTIONS) */
    static boolean handleCors(HttpExchange ex) throws IOException {
        if (ex.getRequestMethod().equalsIgnoreCase("OPTIONS")) {
            sendJson(ex, 204, "");
            return true;
        }
        return false;
    }

    // ── /api/login ────────────────────────────────────────────
    static class LoginHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange ex) throws IOException {
            if (handleCors(ex)) return;

            Map<String, String> body = parseJson(readBody(ex));
            String email = body.getOrDefault("email", "").replace("'", "''");
            String pass = hashPassword(body.getOrDefault("password", "").replace("'", "''"));

            if (email.isEmpty() || pass.isEmpty()) {
                sendJson(ex, 400, "{\"ok\":false,\"mensaje\":\"Faltan campos\"}");
                return;
            }

            String sql = "SELECT idUsuario, nomUsuario, apellido1 FROM usuario " +
                         "WHERE email='" + email + "' AND contrasenia_has='" + pass + "'";
            List<Map<String, String>> rows = db.executeQuery(sql);

            if (rows.isEmpty()) {
                sendJson(ex, 401, "{\"ok\":false,\"mensaje\":\"Credenciales incorrectas\"}");
            } else {
                Map<String, String> u = rows.get(0);
                sendJson(ex, 200,
                    "{\"ok\":true,\"idUsuario\":" + u.get("idUsuario") +
                    ",\"nombre\":\"" + u.get("nomUsuario") + " " + u.get("apellido1") + "\"}");
            }
        }
    }

    // ── /api/registro ─────────────────────────────────────────
    static class RegistroHandler implements HttpHandler {
    @Override
    public void handle(HttpExchange ex) throws IOException {
        if (handleCors(ex)) return;

        Map<String, String> b = parseJson(readBody(ex));
        String nom    = b.getOrDefault("nomUsuario", "").replace("'", "''");
        String ap1    = b.getOrDefault("apellido1",  "").replace("'", "''");
        String ap2    = b.getOrDefault("apellido2",  "").replace("'", "''");
        String email  = b.getOrDefault("email",      "").replace("'", "''");
        String pass = hashPassword(b.getOrDefault("password", "").replace("'", "''"));
        System.out.println("Hash generado: " + pass + " longitud: " + pass.length());
        String ciudad = b.getOrDefault("ciudad",     "").replace("'", "''");
        String estado = b.getOrDefault("estado",     "").replace("'", "''");
        String tecnos = b.getOrDefault("tecnologias",""); // "Python,React,Git"

        if (nom.isEmpty() || ap1.isEmpty() || ap2.isEmpty() || email.isEmpty() || pass.isEmpty()) {
            sendJson(ex, 400, "{\"ok\":false,\"mensaje\":\"Faltan campos obligatorios\"}");
            return;
        }

        // 1. Insertar usuario
        String sqlUsuario = "INSERT INTO usuario " +
            "(nomUsuario, fechRegistro, apellido1, apellido2, email, ciudad, estado, contrasenia_has) VALUES " +
            "('" + nom + "', CURDATE(), '" + ap1 + "', '" + ap2 + "', '" +
            email + "', '" + ciudad + "', '" + estado + "', '" + pass + "')";

        int result = db.executeUpdate(sqlUsuario);
        if (result <= 0) {
            sendJson(ex, 409, "{\"ok\":false,\"mensaje\":\"El email ya está registrado o hubo un error\"}");
            return;
        }

        // 2. Obtener el id del usuario recién creado
        List<Map<String, String>> rows = db.executeQuery(
            "SELECT idUsuario FROM usuario WHERE email='" + email + "'"
        );
        if (rows.isEmpty()) {
            sendJson(ex, 500, "{\"ok\":false,\"mensaje\":\"Error al obtener el usuario creado\"}");
            return;
        }
        String idUsuario = rows.get(0).get("idUsuario");

        // 3. Insertar tecnologías y relacionarlas con el usuario
        if (!tecnos.isEmpty()) {
            for (String tecno : tecnos.split(",")) {
                tecno = tecno.trim().replace("'", "''");
                if (tecno.isEmpty()) continue;

                // Insertar tecnología si no existe
                db.executeUpdate("INSERT IGNORE INTO tecnologia (nomTecno) VALUES ('" + tecno + "')");

                // Obtener su id
                List<Map<String, String>> t = db.executeQuery(
                    "SELECT idTecno FROM tecnologia WHERE nomTecno='" + tecno + "'"
                );
                if (!t.isEmpty()) {
                    String idTecno = t.get(0).get("idTecno");
                    // Relacionar usuario con tecnología
                    db.executeUpdate(
                        "INSERT IGNORE INTO usuario_tecnologia (idUsuario, idTecno) VALUES (" + idUsuario + "," + idTecno + ")"
                    );
                }
            }
        }

        sendJson(ex, 201, "{\"ok\":true,\"mensaje\":\"Usuario registrado correctamente\"}");
    }
}

    // ── /api/perfiles ─────────────────────────────────────────
    static class PerfilesHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange ex) throws IOException {
            if (handleCors(ex)) return;

            String sql = "SELECT u.idUsuario, u.nomUsuario, u.apellido1, u.email, u.ciudad, u.estado, " +
                         "GROUP_CONCAT(t.nomTecno SEPARATOR ',') AS tecnologias " +
                         "FROM usuario u " +
                         "LEFT JOIN usuario_tecnologia ut ON u.idUsuario = ut.idUsuario " +
                         "LEFT JOIN tecnologia t ON ut.idTecno = t.idTecno " +
                         "GROUP BY u.idUsuario";

            List<Map<String, String>> rows = db.executeQuery(sql);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < rows.size(); i++) {
                Map<String, String> r = rows.get(i);
                if (i > 0) json.append(",");
                json.append("{")
                    .append("\"id\":").append(r.get("idUsuario")).append(",")
                    .append("\"nombre\":\"").append(r.getOrDefault("nomUsuario","")).append(" ").append(r.getOrDefault("apellido1","")).append("\",")
                    .append("\"email\":\"").append(r.getOrDefault("email","")).append("\",")
                    .append("\"ciudad\":\"").append(r.getOrDefault("ciudad","")).append("\",")
                    .append("\"estado\":\"").append(r.getOrDefault("estado","")).append("\",")
                    .append("\"tecnologias\":\"").append(r.getOrDefault("tecnologias","")).append("\"")
                    .append("}");
            }
            json.append("]");
            sendJson(ex, 200, json.toString());
        }
    }

    // ── /api/like ─────────────────────────────────────────────
    static class LikeHandler implements HttpHandler {
        @Override
        public void handle(HttpExchange ex) throws IOException {
            if (handleCors(ex)) return;

            Map<String, String> b = parseJson(readBody(ex));
            String emisor   = b.getOrDefault("idEmisor",   "").replace("'", "''");
            String receptor = b.getOrDefault("idReceptor", "").replace("'", "''");

            if (emisor.isEmpty() || receptor.isEmpty()) {
                sendJson(ex, 400, "{\"ok\":false,\"mensaje\":\"Faltan IDs\"}");
                return;
            }

            // Insertar like
            String sqlLike = "INSERT IGNORE INTO likes (idEmisorLike, idReceptorLike) VALUES (" + emisor + "," + receptor + ")";
            db.executeUpdate(sqlLike);

            // Comprobar si hay match (el receptor ya dio like al emisor)
            String sqlCheck = "SELECT idLike FROM likes WHERE idEmisorLike=" + receptor + " AND idReceptorLike=" + emisor;
            List<Map<String, String>> check = db.executeQuery(sqlCheck);

            boolean esMatch = !check.isEmpty();
            if (esMatch) {
                String sqlMatch = "INSERT IGNORE INTO matches (idEmisorMatch, idReceptorMatch) VALUES (" + emisor + "," + receptor + ")";
                db.executeUpdate(sqlMatch);
            }

            sendJson(ex, 200, "{\"ok\":true,\"match\":" + esMatch + "}");
        }
    }
    // ── /api/matches ──────────────────────────────────────────
static class MatchesHandler implements HttpHandler {
    @Override
    public void handle(HttpExchange ex) throws IOException {
        if (handleCors(ex)) return;

        String query = ex.getRequestURI().getQuery(); // idUsuario=1
        String idUsuario = "";
        if (query != null) {
            for (String p : query.split("&")) {
                String[] kv = p.split("=");
                if (kv.length == 2 && kv[0].equals("idUsuario")) idUsuario = kv[1];
            }
        }

        if (idUsuario.isEmpty()) {
            sendJson(ex, 400, "{\"ok\":false,\"mensaje\":\"Falta idUsuario}");
            return;
        }

        String sql = "SELECT u.idUsuario, u.nomUsuario, u.apellido1, u.email, u.ciudad, u.estado " +
                     "FROM matches m " +
                     "JOIN usuario u ON (m.idEmisorMatch = u.idUsuario OR m.idReceptorMatch = u.idUsuario) " +
                     "WHERE (m.idEmisorMatch = " + idUsuario + " OR m.idReceptorMatch = " + idUsuario + ") " +
                     "AND u.idUsuario != " + idUsuario;

        List<Map<String, String>> rows = db.executeQuery(sql);
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < rows.size(); i++) {
            Map<String, String> r = rows.get(i);
            if (i > 0) json.append(",");
            json.append("{")
                .append("\"id\":").append(r.get("idUsuario")).append(",")
                .append("\"nombre\":\"").append(r.getOrDefault("nomUsuario","")).append(" ").append(r.getOrDefault("apellido1","")).append("\",")
                .append("\"email\":\"").append(r.getOrDefault("email","")).append("\",")
                .append("\"ciudad\":\"").append(r.getOrDefault("ciudad","")).append("\",")
                .append("\"estado\":\"").append(r.getOrDefault("estado","")).append("\"")
                .append("}");
        }
        json.append("]");
        sendJson(ex, 200, json.toString());
    }
}

// ── /api/usuario ──────────────────────────────────────────
static class UsuarioHandler implements HttpHandler {
    @Override
    public void handle(HttpExchange ex) throws IOException {
        if (handleCors(ex)) return;

        String query = ex.getRequestURI().getQuery();
        String idUsuario = "";
        if (query != null) {
            for (String p : query.split("&")) {
                String[] kv = p.split("=");
                if (kv.length == 2 && kv[0].equals("idUsuario")) idUsuario = kv[1];
            }
        }

        if (idUsuario.isEmpty()) {
            sendJson(ex, 400, "{\"ok\":false,\"mensaje\":\"Falta idUsuario\"}");
            return;
        }

        String sql = "SELECT u.idUsuario, u.nomUsuario, u.apellido1, u.apellido2, u.email, u.ciudad, u.estado, u.fechRegistro, " +
                     "GROUP_CONCAT(t.nomTecno SEPARATOR ',') AS tecnologias " +
                     "FROM usuario u " +
                     "LEFT JOIN usuario_tecnologia ut ON u.idUsuario = ut.idUsuario " +
                     "LEFT JOIN tecnologia t ON ut.idTecno = t.idTecno " +
                     "WHERE u.idUsuario = " + idUsuario + " GROUP BY u.idUsuario";

        List<Map<String, String>> rows = db.executeQuery(sql);
        if (rows.isEmpty()) {
            sendJson(ex, 404, "{\"ok\":false,\"mensaje\":\"Usuario no encontrado\"}");
            return;
        }

        Map<String, String> u = rows.get(0);
        String json = "{" +
            "\"id\":"          + u.get("idUsuario")                  + "," +
            "\"nombre\":\""    + u.getOrDefault("nomUsuario","")     + "\"," +
            "\"apellido1\":\"" + u.getOrDefault("apellido1","")      + "\"," +
            "\"apellido2\":\"" + u.getOrDefault("apellido2","")      + "\"," +
            "\"email\":\""     + u.getOrDefault("email","")          + "\"," +
            "\"ciudad\":\""    + u.getOrDefault("ciudad","")         + "\"," +
            "\"estado\":\""    + u.getOrDefault("estado","")         + "\"," +
            "\"fechRegistro\":\"" + u.getOrDefault("fechRegistro","")+ "\"," +
            "\"tecnologias\":\"" + u.getOrDefault("tecnologias","")  + "\"" +
            "}";
        sendJson(ex, 200, json);
    }
}
}

