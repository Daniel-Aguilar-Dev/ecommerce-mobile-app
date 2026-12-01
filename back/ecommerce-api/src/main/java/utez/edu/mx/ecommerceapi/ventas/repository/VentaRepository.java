package utez.edu.mx.ecommerceapi.ventas.repository;

import java.util.List;
import java.util.Optional;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;

public interface VentaRepository extends JpaRepository<Venta, Long> {
    @Query("select distinct v from Venta v join fetch v.responsable left join fetch v.detalles d " +
            "left join fetch v.cliente left join fetch d.producto where (:pedidoId is null or v.pedidoId = :pedidoId) " +
            "order by v.fechaVenta desc")
    List<Venta> historial(@Param("pedidoId") Long pedidoId);

    @Query("select distinct v from Venta v join fetch v.responsable left join fetch v.detalles d " +
            "left join fetch d.producto where v.id = :id")
    Optional<Venta> buscarPorId(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select v from Venta v where v.id = :id")
    Optional<Venta> buscarPorIdForUpdate(@Param("id") Long id);
}
