package utez.edu.mx.ecommerceapi.ventas.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.LocalDate;
import java.util.List;
import utez.edu.mx.ecommerceapi.pagos.entity.EstadoPagoEnum;
import utez.edu.mx.ecommerceapi.pagos.entity.MetodoPagoEnum;
import utez.edu.mx.ecommerceapi.ventas.entity.EstadoVentaEnum;

public record VentaResponse(
        Long id,
        Long pedidoId,
        LocalDateTime fechaVenta,
        String responsable,
        Long clienteId,
        String cliente,
        boolean credito,
        LocalDate fechaPagoEsperada,
        BigDecimal total,
        BigDecimal saldoPendiente,
        BigDecimal utilidad,
        EstadoVentaEnum estado,
        String motivoAnulacion,
        LocalDateTime fechaAnulacion,
        List<DetalleResponse> detalles,
        List<PagoResponse> pagos) {

    public record DetalleResponse(
            Long productoId,
            String productoNombre,
            int cantidad,
            BigDecimal precioUnitario,
            BigDecimal costoUnitario,
            BigDecimal subtotal) {}

    public record PagoResponse(
            Long id,
            BigDecimal monto,
            MetodoPagoEnum metodo,
            EstadoPagoEnum estado,
            LocalDateTime fechaPago) {}
}
