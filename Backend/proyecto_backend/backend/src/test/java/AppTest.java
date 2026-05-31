import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

public class AppTest {

    // Test 1: comprueba que el hash no devuelve la contraseña en texto plano
    @Test
    public void testHashPasswordNoEsTextoPlano() {
        String password = "1234";
        String hash = ApiServer.hashPassword(password);
        assertNotEquals(password, hash);
    }

    // Test 2: comprueba que el hash siempre produce el mismo resultado para la misma entrada
    @Test
    public void testHashPasswordEsDeterminista() {
        String hash1 = ApiServer.hashPassword("miPassword");
        String hash2 = ApiServer.hashPassword("miPassword");
        assertEquals(hash1, hash2);
    }

    // Test 3: comprueba que el parseJson extrae correctamente el valor de una clave
    @Test
    public void testParseJsonExtraeValor() {
        String json = "{\"email\":\"test@test.com\",\"password\":\"1234\"}";
        java.util.Map<String, String> result = ApiServer.parseJson(json);
        assertEquals("test@test.com", result.get("email"));
    }
}