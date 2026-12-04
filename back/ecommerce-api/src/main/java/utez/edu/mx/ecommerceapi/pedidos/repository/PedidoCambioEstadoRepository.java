package utez.edu.mx.ecommerceapi.pedidos.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import utez.edu.mx.ecommerceapi.pedidos.entity.PedidoCambioEstado;

public interface PedidoCambioEstadoRepository extends JpaRepository<PedidoCambioEstado, Long> {
    List<PedidoCambioEstado> findAllByPedidoIdOrderByFechaAscIdAsc(Long pedidoId);
}
