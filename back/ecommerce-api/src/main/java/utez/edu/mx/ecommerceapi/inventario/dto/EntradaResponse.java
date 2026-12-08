package utez.edu.mx.ecommerceapi.inventario.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record EntradaResponse(
    Long id,
    LocalDateTime fecha,
    String proveedor,
    String usuarioResponsable,
    List<DetalleResponse> detalles
) {
    public record DetalleResponse(
        Long id,
        Long productoId,
        String productoNombre,
        int cantidad,
        BigDecimal precioUnitario,
        BigDecimal precioVenta
    ) {}
}
