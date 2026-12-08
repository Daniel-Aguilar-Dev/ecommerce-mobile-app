package utez.edu.mx.ecommerceapi.pagos.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import utez.edu.mx.ecommerceapi.pagos.entity.MetodoPagoEnum;

public record PagoPendienteDto(
        Long ventaId,
        Long clienteId,
        String cliente,
        LocalDateTime fechaVenta,
        LocalDate fechaPagoEsperada,
        BigDecimal total,
        BigDecimal montoPagado,
        BigDecimal saldoPendiente,
        List<AbonoDto> historial) {

    public record AbonoDto(Long id, BigDecimal monto, MetodoPagoEnum metodo,
            LocalDateTime fechaPago, Long registradoPorId, String registradoPor) {}
}
