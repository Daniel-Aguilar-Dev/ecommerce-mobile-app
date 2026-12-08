-- La base existente se adopta en versión 0 y conserva sus registros.
-- Historial añadido por la versión actual de la API. No reemplaza tablas existentes.
CREATE TABLE IF NOT EXISTS `${flyway:defaultSchema}`.`pedido_cambios_estado` (
    id BIGINT NOT NULL AUTO_INCREMENT,
    pedido_id BIGINT NOT NULL,
    estado VARCHAR(20) NOT NULL,
    usuario_id BIGINT NULL,
    usuario_nombre VARCHAR(160) NULL,
    motivo VARCHAR(300) NULL,
    fecha DATETIME(6) NOT NULL,
    PRIMARY KEY (id),
    INDEX idx_pedido_cambios_fecha (pedido_id, fecha, id)
) ENGINE=InnoDB;

-- Cuenta dedicada: se retiran permisos anteriores antes de conceder solo CRUD.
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
