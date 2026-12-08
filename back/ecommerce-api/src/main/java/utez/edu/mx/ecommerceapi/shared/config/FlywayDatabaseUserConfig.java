package utez.edu.mx.ecommerceapi.shared.config;

import org.flywaydb.core.api.FlywayException;
import org.flywaydb.core.api.callback.Callback;
import org.flywaydb.core.api.callback.Context;
import org.flywaydb.core.api.callback.Event;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

@Configuration(proxyBeanMethods = false)
public class FlywayDatabaseUserConfig {

    @Bean
    Callback applicationDatabaseUser(
            @Value("${spring.datasource.username}") String username,
            @Value("${spring.datasource.password}") String password,
            @Value("${spring.flyway.user}") String migrationUser,
            @Value("${app.database.user-host:localhost}") String host) {
        return new ApplicationUserCallback(username, password, migrationUser, host);
    }

    static final class ApplicationUserCallback implements Callback {
        static final Set<String> TABLES = Set.of(
                "rol", "usuarios", "categorias", "productos", "refresh_tokens",
                "pedido_secuencia", "pedidos", "pedido_cambios_estado", "pedido_escaneos",
                "ventas", "detalle_venta", "pagos", "entradas", "detalle_entrada",
                "salidas", "detalle_salidas");
        private static final Set<String> CRUD = Set.of("SELECT", "INSERT", "UPDATE", "DELETE");
        private final String account;
        private final String password;

        ApplicationUserCallback(String username, String password, String migrationUser, String host) {
            if (username == null || !username.matches("[A-Za-z0-9_]{1,32}")
                    || username.equalsIgnoreCase("root") || username.equalsIgnoreCase(migrationUser)) {
                throw new IllegalArgumentException("La API necesita una cuenta distinta de root y de la cuenta de Flyway.");
            }
            if (host == null || !host.matches("[A-Za-z0-9_.:%-]{1,255}")) {
                throw new IllegalArgumentException("DB_APP_HOST debe identificar un host MySQL válido.");
            }
            if (password == null || password.isBlank()) {
                throw new IllegalArgumentException("Configura la contraseña de userapi mediante DB_APP_PASSWORD.");
            }
            // Usuario y host se validan; la contraseña nunca se concatena al SQL.
            this.account = "'" + username + "'@'" + host + "'";
            this.password = password;
        }

        @Override
        public boolean supports(Event event, Context context) {
            return event == Event.BEFORE_MIGRATE || event == Event.AFTER_MIGRATE;
        }

        @Override
        public boolean canHandleInTransaction(Event event, Context context) {
            // CREATE USER / GRANT no forman parte de una transacción de negocio.
            return false;
        }

        @Override
        public void handle(Event event, Context context) {
            try {
                Connection connection = context.getConnection();
                if (event == Event.BEFORE_MIGRATE) {
                    requireExistingDatabase(connection);
                    try (PreparedStatement sql = connection.prepareStatement(
                            "CREATE USER IF NOT EXISTS " + account + " IDENTIFIED BY ?")) {
                        sql.setString(1, password);
                        sql.execute();
                    }
                    // La cuenta pertenece a esta API. Si ya existía, su clave debe
                    // coincidir con el properties que usará la conexión de Spring.
                    try (PreparedStatement sql = connection.prepareStatement(
                            "ALTER USER " + account + " IDENTIFIED BY ?")) {
                        sql.setString(1, password);
                        sql.execute();
                    }
                } else if (event == Event.AFTER_MIGRATE) {
                    verifyPrivileges(connection);
                }
            } catch (SQLException exception) {
                // No incluir el SQL de creación ni la contraseña en el mensaje.
                throw new FlywayException("No se pudo preparar la cuenta de la API. Revisa los permisos "
                        + "de la cuenta administrativa de Flyway. SQLState=" + exception.getSQLState());
            }
        }

        private void requireExistingDatabase(Connection connection) throws SQLException {
            Set<String> missing = new HashSet<>(TABLES);
            // V1 crea este historial si falta en una base local anterior.
            // No exigir antes de migrar una tabla que la migración debe incorporar.
            missing.remove("pedido_cambios_estado");
            try (PreparedStatement sql = connection.prepareStatement(
                    "SELECT TABLE_NAME FROM information_schema.TABLES "
                            + "WHERE TABLE_SCHEMA = ? AND TABLE_TYPE = 'BASE TABLE'")) {
                sql.setString(1, connection.getCatalog());
                try (ResultSet rows = sql.executeQuery()) {
                    while (rows.next()) missing.remove(rows.getString(1).toLowerCase(Locale.ROOT));
                }
            }
            if (!missing.isEmpty()) {
                throw new FlywayException("Este arranque conserva una base existente del ecommerce. "
                        + "Faltan tablas: " + missing + ". Revisa la URL; no se recrearon tablas ni datos.");
            }
        }

        private void verifyPrivileges(Connection connection) throws SQLException {
            String database = connection.getCatalog();
            Set<String> covered = new HashSet<>();
            try (Statement sql = connection.createStatement();
                 ResultSet rows = sql.executeQuery("SHOW GRANTS FOR " + account)) {
                while (rows.next()) {
                    String grant = rows.getString(1);
                    String[] parts = grant.split(" ON ", 2);
                    if (parts.length != 2 || !parts[0].startsWith("GRANT ")
                            || grant.contains("WITH GRANT OPTION")) {
                        unsafeGrants(); // También rechaza roles asignados a esta cuenta.
                    }
                    Set<String> privileges = new HashSet<>(Arrays.asList(
                            parts[0].substring(6).split(",\\s*")));
                    String object = parts[1].split(" TO ", 2)[0];
                    if (privileges.equals(Set.of("USAGE")) && object.equals("*.*")) continue;
                    if (!CRUD.containsAll(privileges)) unsafeGrants();
                    boolean businessTable = false;
                    for (String table : TABLES) {
                        if (object.equals("`" + database + "`.`" + table + "`")) {
                            businessTable = true;
                            if (privileges.equals(CRUD)) covered.add(table);
                            break;
                        }
                    }
                    if (!businessTable) unsafeGrants();
                }
            }
            if (!covered.containsAll(TABLES)) {
                throw new FlywayException("Faltan permisos CRUD en tablas de la API. Revisa la migración de permisos.");
            }
        }

        private static void unsafeGrants() {
            throw new FlywayException("La cuenta de la API debe tener solo CRUD sobre las tablas del ecommerce, "
                    + "sin roles, permisos DDL ni GRANT OPTION. Usa una cuenta exclusiva para esta API.");
        }

        @Override
        public String getCallbackName() {
            return "application-database-user";
        }
    }
}
