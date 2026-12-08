package utez.edu.mx.ecommerceapi.ventas.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import utez.edu.mx.ecommerceapi.pagos.entity.MetodoPagoEnum;

import java.math.BigDecimal;

public record AbonoRequest(
        @NotNull(message = "El monto es obligatorio") @Positive(message = "El monto debe ser mayor a cero") BigDecimal monto,
        @NotNull(message = "Selecciona un método de pago") MetodoPagoEnum metodoPago,
        boolean liquidar) {}
