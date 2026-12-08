-- Las ventas físicas no tienen pedido asociado. Ejecuta este cambio una sola vez
-- sobre la base existente; las ventas de pedidos seguirán guardando su pedido_id.
ALTER TABLE ventas
    MODIFY COLUMN pedido_id BIGINT NULL;
