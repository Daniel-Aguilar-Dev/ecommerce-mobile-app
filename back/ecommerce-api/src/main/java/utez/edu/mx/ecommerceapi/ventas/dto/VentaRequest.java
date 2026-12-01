package utez.edu.mx.ecommerceapi.ventas.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.FutureOrPresent;
import utez.edu.mx.ecommerceapi.pagos.entity.MetodoPagoEnum;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record VentaRequest(
        @NotEmpty(message = "Agrega al menos un producto")
        List<@Valid LineaRequest> items,
        @NotNull(message = "Selecciona un método de pago") MetodoPagoEnum metodoPago,
        boolean credito,
        Long clienteId,
        @FutureOrPresent(message = "La fecha estimada de pago no puede estar en el pasado") LocalDate fechaPagoEsperada,
        @Positive(message = "El monto inicial debe ser mayor a cero") BigDecimal montoInicial) {

    public record LineaRequest(
            @NotNull(message = "El producto es obligatorio") @Positive Long productoId,
            @NotNull(message = "La cantidad es obligatoria") @Positive Integer cantidad) {}
}
