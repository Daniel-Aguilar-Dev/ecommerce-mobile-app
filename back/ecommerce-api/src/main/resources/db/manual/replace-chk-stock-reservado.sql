-- Ejecutar únicamente después de revisar check-stock-reservado.sql y confirmar
-- que no quedan filas que incumplan la regla correcta.
ALTER TABLE productos DROP CHECK chk_stock_reservado;

ALTER TABLE productos
    ADD CONSTRAINT chk_stock_reservado
    CHECK (stock_reservado >= 0 AND stock_reservado <= stock_actual);
