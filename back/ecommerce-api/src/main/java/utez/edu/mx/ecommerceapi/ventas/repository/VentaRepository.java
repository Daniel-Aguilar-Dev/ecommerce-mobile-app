package utez.edu.mx.ecommerceapi.ventas.repository;

import java.util.List;
import java.util.Optional;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;
import utez.edu.mx.ecommerceapi.pedidos.entity.PedidoEstadoEnum;

public interface VentaRepository extends JpaRepository<Venta, Long> {
    boolean existsByDetallesProductoId(Long productoId);
    @Query("select distinct v from Venta v join fetch v.responsable left join fetch v.detalles d " +
            "left join fetch v.cliente left join fetch d.producto where (:pedidoId is null or v.pedidoId = :pedidoId) " +
            "and (:fechaDesde is null or v.fechaVenta >= :fechaDesde) " +
            "and (:fechaHasta is null or v.fechaVenta < :fechaHasta) " +
            "and (:responsableId is null or v.responsable.id = :responsableId) " +
            "and (:productoId is null or exists (select d2.id from DetalleVenta d2 where d2.venta = v and d2.producto.id = :productoId)) " +
            "and (:origen is null or (:origen = 'DIRECTA' and v.pedidoId is null) or (:origen = 'PEDIDO' and v.pedidoId is not null)) " +
            "order by v.fechaVenta desc")
    List<Venta> historial(@Param("pedidoId") Long pedidoId,
            @Param("fechaDesde") LocalDateTime fechaDesde,
            @Param("fechaHasta") LocalDateTime fechaHasta,
            @Param("responsableId") Long responsableId,
            @Param("productoId") Long productoId,
            @Param("origen") String origen);

    @Query("select distinct v from Venta v join fetch v.responsable left join fetch v.detalles d " +
            "left join fetch d.producto where v.id = :id")
    Optional<Venta> buscarPorId(@Param("id") Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select v from Venta v where v.id = :id")
    Optional<Venta> buscarPorIdForUpdate(@Param("id") Long id);

    @Query("select coalesce(sum(v.total), 0) from Venta v where v.estado = :estado " +
            "and v.fechaVenta >= :desde and v.fechaVenta < :hasta and " +
            "(v.pedidoId is null or not exists (select p.id from Pedido p where p.id = v.pedidoId and p.estado = :cancelado))")
    BigDecimal ingresosValidos(@Param("estado") EstadoVentaEnum estado,
            @Param("cancelado") PedidoEstadoEnum cancelado,
            @Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    @Query("select coalesce(sum(d.costoUnitario * d.cantidad), 0) from DetalleVenta d " +
            "where d.venta.estado = :estado and d.venta.fechaVenta >= :desde and d.venta.fechaVenta < :hasta and " +
            "(d.venta.pedidoId is null or not exists (select p.id from Pedido p where p.id = d.venta.pedidoId and p.estado = :cancelado))")
    BigDecimal costoMercanciaVendida(@Param("estado") EstadoVentaEnum estado,
            @Param("cancelado") PedidoEstadoEnum cancelado,
            @Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);
}
