package utez.edu.mx.ecommerceapi.inventario.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

public record DetalleEntradaRequest(
    @NotNull 
    Long productoId,

    @Positive 
    int cantidad,

    @NotNull 
    @Positive
    BigDecimal precioUnitario,

    @NotNull
    @Positive
    BigDecimal precioVenta
) {}
