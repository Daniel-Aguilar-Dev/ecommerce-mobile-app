package utez.edu.mx.ecommerceapi.inventario.repository;

import java.util.List;
import java.util.Optional;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Collection;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.inventario.entity.Salida;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;

public interface SalidaRepository extends JpaRepository<Salida, Long> {
    boolean existsByDetallesProductoId(Long productoId);
    @Query("select coalesce(sum(d.cantidad * coalesce(d.costoUnitario, d.producto.costoPromedio)), 0) " +
            "from DetalleSalida d where d.salida.fecha >= :desde and d.salida.fecha < :hasta " +
            "and d.salida.revertida = false and d.salida.motivo in :motivos")
    BigDecimal totalPerdidas(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta,
            @Param("motivos") Collection<MotivoSalidaEnum> motivos);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from Salida s where s.venta.id = :ventaId")
    Optional<Salida> buscarPorVentaForUpdate(@Param("ventaId") Long ventaId);

    @Query("select s from Salida s join fetch s.usuario join fetch s.detalles d join fetch d.producto " +
            "where (:productoId is null or d.producto.id = :productoId) order by s.fecha desc")
    List<Salida> historial(@Param("productoId") Long productoId);
}
