package utez.edu.mx.ecommerceapi.reportes.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record DashboardResponse(
        String periodo,
        LocalDate fechaInicio,
        LocalDate fechaFin,
        BigDecimal ingresosVentas,
        BigDecimal comprasMercancia,
        BigDecimal costoMercanciaVendida,
        BigDecimal perdidasMermas,
        BigDecimal utilidadEstimada,
        List<StockBajoDto> stockBajo,
        BigDecimal totalAdeudos,
        List<AdeudoClienteDto> adeudosPorCliente) {

    public record StockBajoDto(Long productoId, String nombre, int stockActual, int stockMinimo) {}

    public record AdeudoClienteDto(Long clienteId, String cliente, BigDecimal montoPendiente,
            LocalDate fechaPagoEsperada) {}
}
