package utez.edu.mx.ecommerceapi.inventario.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import utez.edu.mx.ecommerceapi.inventario.entity.DetalleEntrada;

public interface DetalleEntradaRepository extends JpaRepository<DetalleEntrada, Long>{
    boolean existsByProductoId(Long productoId);

}
