package utez.edu.mx.ecommerceapi.shared.config;

import org.flywaydb.core.api.FlywayException;
import org.flywaydb.core.api.callback.Context;
import org.flywaydb.core.api.callback.Event;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

import static org.junit.jupiter.api.Assertions.*;

class FlywayDatabaseUserConfigTest {
    private static final String DATABASE = "ecommerce_db";

    @Test
    void rechazaRootCuentaAdministrativaYNombresInyectados() {
        assertThrows(IllegalArgumentException.class, () -> callback("root", "clave", "localhost"));
        assertThrows(IllegalArgumentException.class, () -> callback("migrador", "clave", "localhost"));
        assertThrows(IllegalArgumentException.class, () -> callback("api' OR 1=1", "clave", "localhost"));
        assertThrows(IllegalArgumentException.class, () -> callback("userapi", "clave", "localhost'"));
        assertThrows(IllegalArgumentException.class, () -> callback("userapi", " ", "localhost"));
    }

    @Test
    void usaEventosAntesYDespuesDeMigrarSinTransaccionDDL() {
        var callback = callback("userapi", "clave", "localhost");
        assertTrue(callback.supports(Event.BEFORE_MIGRATE, null));
        assertTrue(callback.supports(Event.AFTER_MIGRATE, null));
        assertFalse(callback.supports(Event.BEFORE_VALIDATE, null));
        assertFalse(callback.canHandleInTransaction(Event.BEFORE_MIGRATE, null));
    }

    @Test
    void creaCuentaAntesDeMigrarConContrasenaParametrizada() {
        var db = new DatabaseDouble();
        String password = "Con'comillas; y caracteres $ especiales";
        callback("userapi", password, "localhost").handle(Event.BEFORE_MIGRATE, db.context());
        String creation = db.prepared.stream().filter(sql -> sql.startsWith("CREATE USER")).findFirst().orElseThrow();
        assertEquals("CREATE USER IF NOT EXISTS 'userapi'@'localhost' IDENTIFIED BY ?", creation);
        assertFalse(creation.contains(password));
        assertEquals(password, db.parameters.get(creation).get(1));
        assertEquals(2, db.executions);
        assertTrue(db.statements.isEmpty());
    }

    @Test
    void sincronizaLaContrasenaAunqueLaCuentaYaExistiera() {
        var db = new DatabaseDouble();
        String password = "Clave' literal del properties $ 123!";
        callback("userapi", password, "localhost").handle(Event.BEFORE_MIGRATE, db.context());
        String alteration = db.prepared.getLast();
        assertEquals("ALTER USER 'userapi'@'localhost' IDENTIFIED BY ?", alteration);
        assertEquals(password, db.parameters.get(alteration).get(1));
        assertFalse(alteration.contains(password));
        assertEquals(2, db.executions);
    }

    @Test
    void creaLaCuentaParaLaIpQueMysqlRecibeComoOrigen() {
        var db = new DatabaseDouble();
        callback("userapi", "clave", "172.17.0.1").handle(Event.BEFORE_MIGRATE, db.context());
        assertEquals("ALTER USER 'userapi'@'172.17.0.1' IDENTIFIED BY ?", db.prepared.getLast());
        assertEquals("clave", db.parameters.get(db.prepared.getLast()).get(1));
    }

    @Test
    void noInicializaUnaBaseVaciaNiCreaUsuarioSiFaltanTablas() {
        var db = new DatabaseDouble();
        db.tables.clear();
        assertThrows(FlywayException.class,
                () -> callback("userapi", "clave", "localhost").handle(Event.BEFORE_MIGRATE, db.context()));
        assertEquals(0, db.executions);
        assertFalse(db.prepared.stream().anyMatch(sql -> sql.startsWith("CREATE")));
    }

    @Test
    void permiteQueFlywayCreeElHistorialAusenteEnUnaBaseAnterior() {
        var db = new DatabaseDouble();
        db.tables.remove("pedido_cambios_estado");
        assertDoesNotThrow(() -> callback("userapi", "clave", "localhost")
                .handle(Event.BEFORE_MIGRATE, db.context()));
        assertEquals(2, db.executions);
        assertTrue(db.prepared.stream().anyMatch(sql -> sql.startsWith("CREATE USER IF NOT EXISTS")));
        // La creación de tablas pertenece a la migración, no a este callback.
        assertFalse(db.prepared.stream().anyMatch(sql -> sql.startsWith("CREATE TABLE")));
    }

    @Test
    void aceptaSoloCrudSobreTodasLasTablasDeNegocio() {
        var db = new DatabaseDouble();
        assertDoesNotThrow(() -> callback("userapi", "clave", "localhost")
                .handle(Event.AFTER_MIGRATE, db.context()));
        assertEquals(List.of("SHOW GRANTS FOR 'userapi'@'localhost'"), db.statements);
    }

    @Test
    void rechazaDDLPermisosGlobalesOtrasBasesHistorialRolesYGrantOption() {
        for (String forbidden : List.of(
                "GRANT DROP ON `ecommerce_db`.`productos` TO 'userapi'@'localhost'",
                "GRANT ALL PRIVILEGES ON `ecommerce_db`.* TO 'userapi'@'localhost'",
                "GRANT SELECT ON *.* TO 'userapi'@'localhost'",
                "GRANT SELECT ON `otra_base`.`productos` TO 'userapi'@'localhost'",
                "GRANT UPDATE ON `ecommerce_db`.`flyway_schema_history` TO 'userapi'@'localhost'",
                "GRANT 'rol_admin'@'%' TO 'userapi'@'localhost'",
                "GRANT SELECT ON `ecommerce_db`.`productos` TO 'userapi'@'localhost' WITH GRANT OPTION")) {
            var db = new DatabaseDouble();
            db.grants.add(forbidden);
            assertThrows(FlywayException.class, () -> callback("userapi", "clave", "localhost")
                    .handle(Event.AFTER_MIGRATE, db.context()), forbidden);
        }
    }

    @Test
    void rechazaUnaCuentaSinCrudCompleto() {
        var db = new DatabaseDouble();
        db.grants.removeIf(grant -> grant.contains(".`productos`"));
        assertThrows(FlywayException.class, () -> callback("userapi", "clave", "localhost")
                .handle(Event.AFTER_MIGRATE, db.context()));
    }

    private static FlywayDatabaseUserConfig.ApplicationUserCallback callback(String user, String password, String host) {
        return new FlywayDatabaseUserConfig.ApplicationUserCallback(user, password, "migrador", host);
    }

    // Doble JDBC: estas pruebas no abren sockets ni se conectan a MySQL.
    private static final class DatabaseDouble {
        final List<String> tables = new ArrayList<>(FlywayDatabaseUserConfig.ApplicationUserCallback.TABLES);
        final List<String> grants = new ArrayList<>();
        final List<String> prepared = new ArrayList<>();
        final List<String> statements = new ArrayList<>();
        final Map<String, Map<Integer, Object>> parameters = new HashMap<>();
        int executions;

        DatabaseDouble() {
            grants.add("GRANT USAGE ON *.* TO 'userapi'@'localhost'");
            for (String table : tables) {
                grants.add("GRANT SELECT, INSERT, UPDATE, DELETE ON `" + DATABASE + "`.`" + table
                        + "` TO 'userapi'@'localhost'");
            }
        }

        Context context() {
            Connection connection = proxy(Connection.class, (object, method, args) -> switch (method.getName()) {
                case "getCatalog" -> DATABASE;
                case "prepareStatement" -> {
                    String sql = (String) args[0];
                    prepared.add(sql);
                    parameters.put(sql, new HashMap<>());
                    yield proxy(PreparedStatement.class, (statement, action, values) -> switch (action.getName()) {
                        case "setString" -> { parameters.get(sql).put((Integer) values[0], values[1]); yield null; }
                        case "executeQuery" -> result(tables);
                        case "execute" -> { executions++; yield false; }
                        case "close" -> null;
                        default -> throw new UnsupportedOperationException(action.getName());
                    });
                }
                case "createStatement" -> proxy(Statement.class, (statement, action, values) -> switch (action.getName()) {
                    case "executeQuery" -> { statements.add((String) values[0]); yield result(grants); }
                    case "close" -> null;
                    default -> throw new UnsupportedOperationException(action.getName());
                });
                default -> throw new UnsupportedOperationException(method.getName());
            });
            return proxy(Context.class, (object, method, args) -> {
                if (method.getName().equals("getConnection")) return connection;
                throw new UnsupportedOperationException(method.getName());
            });
        }

        ResultSet result(List<String> strings) {
            int[] index = {-1};
            return proxy(ResultSet.class, (object, method, args) -> switch (method.getName()) {
                case "next" -> ++index[0] < strings.size();
                case "getString" -> strings.get(index[0]);
                case "close" -> null;
                default -> throw new UnsupportedOperationException(method.getName());
            });
        }

        @SuppressWarnings("unchecked")
        static <T> T proxy(Class<T> type, java.lang.reflect.InvocationHandler handler) {
            return (T) Proxy.newProxyInstance(type.getClassLoader(), new Class<?>[]{type}, handler);
        }
    }
}
