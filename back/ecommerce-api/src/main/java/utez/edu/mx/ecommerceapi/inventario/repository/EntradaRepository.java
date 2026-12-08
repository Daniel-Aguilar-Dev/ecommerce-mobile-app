package utez.edu.mx.ecommerceapi.inventario.repository;

import java.time.LocalDateTime;
import java.util.List;
import java.math.BigDecimal;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import utez.edu.mx.ecommerceapi.inventario.entity.Entrada;

public interface EntradaRepository extends JpaRepository<Entrada, Long> {
    @Query("select coalesce(sum(d.cantidad * d.precioUnitario), 0) from DetalleEntrada d " +
            "where d.entrada.fechaEntrada >= :desde and d.entrada.fechaEntrada < :hasta")
    BigDecimal totalCompras(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    // Consulta el historial aplicando los filtros seleccionados
    @Query("""
        SELECT DISTINCT e
        FROM Entrada e
        JOIN FETCH e.usuario
        LEFT JOIN FETCH e.detalles d
        LEFT JOIN FETCH d.producto
        WHERE (:productoId IS NULL OR EXISTS (
            SELECT d2.id
            FROM DetalleEntrada d2
            WHERE d2.entrada = e
              AND d2.producto.id = :productoId
        ))
        AND (:fechaInicio IS NULL OR e.fechaEntrada >= :fechaInicio)
        AND (:fechaFin IS NULL OR e.fechaEntrada <= :fechaFin)
        ORDER BY e.fechaEntrada DESC
        """)
    List<Entrada> buscarHistorial(
        @Param("productoId") Long productoId,
        @Param("fechaInicio") LocalDateTime fechaInicio,
        @Param("fechaFin") LocalDateTime fechaFin
    );
}
