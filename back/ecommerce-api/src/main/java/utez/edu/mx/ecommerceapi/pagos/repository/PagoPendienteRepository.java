package utez.edu.mx.ecommerceapi.pagos.repository;

import java.time.LocalDate;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.ventas.entity.Venta;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;

public interface PagoPendienteRepository extends JpaRepository<Venta, Long> {
    @Query("select distinct v from Venta v join fetch v.cliente left join fetch v.pagos p " +
            "where v.credito = true and v.estado = :estado " +
            "and (:clienteId is null or v.cliente.id = :clienteId) " +
            "and (:desde is null or v.fechaPagoEsperada >= :desde) " +
            "and (:hasta is null or v.fechaPagoEsperada <= :hasta) " +
            "order by v.fechaPagoEsperada asc, v.fechaVenta desc")
    List<Venta> buscarPendientes(@Param("estado") EstadoVentaEnum estado,
            @Param("clienteId") Long clienteId,
            @Param("desde") LocalDate desde, @Param("hasta") LocalDate hasta);
}
