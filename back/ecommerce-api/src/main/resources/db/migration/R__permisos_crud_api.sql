-- Cuenta configurada para el host que MySQL ve como origen de Spring.
-- Al cambiar apiUser/apiHost Flyway vuelve a aplicar estos permisos.
REVOKE ALL PRIVILEGES, GRANT OPTION FROM '${apiUser}'@'${apiHost}';

GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`rol` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`usuarios` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`categorias` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`productos` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`refresh_tokens` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`pedido_secuencia` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`pedidos` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`pedido_cambios_estado` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`pedido_escaneos` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`ventas` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`detalle_venta` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`pagos` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`entradas` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`detalle_entrada` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`salidas` TO '${apiUser}'@'${apiHost}';
GRANT SELECT, INSERT, UPDATE, DELETE ON `${flyway:defaultSchema}`.`detalle_salidas` TO '${apiUser}'@'${apiHost}';
