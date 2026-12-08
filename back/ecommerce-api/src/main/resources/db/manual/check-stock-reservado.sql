-- Ejecuta primero esta consulta. Solo aplica replace-chk-stock-reservado.sql
-- cuando el resultado esté vacío o después de corregir cada fila con criterio
-- de negocio.
SELECT id, nombre, stock_actual, stock_reservado
FROM productos
WHERE stock_reservado < 0
   OR stock_actual < 0
   OR stock_reservado > stock_actual;
