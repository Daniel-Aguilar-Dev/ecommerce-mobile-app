package utez.edu.mx.ecommerceapi.inventario.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import utez.edu.mx.ecommerceapi.inventario.entity.Salida;

public interface SalidaRepository extends JpaRepository<Salida, Long> {
    @Query("select s from Salida s join fetch s.usuario join fetch s.detalles d join fetch d.producto " +
            "where (:productoId is null or d.producto.id = :productoId) order by s.fecha desc")
    List<Salida> historial(@Param("productoId") Long productoId);
}
