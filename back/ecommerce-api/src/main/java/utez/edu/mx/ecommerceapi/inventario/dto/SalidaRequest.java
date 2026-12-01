package utez.edu.mx.ecommerceapi.inventario.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import utez.edu.mx.ecommerceapi.inventario.entity.MotivoSalidaEnum;

public record SalidaRequest(
        @NotNull Long productoId,
        @Positive int cantidad,
        @NotNull MotivoSalidaEnum motivo,
        @Size(max = 500) String observaciones) {}
