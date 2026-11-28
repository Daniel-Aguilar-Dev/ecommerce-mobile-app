package utez.edu.mx.ecommerceapi.inventario.dto;

import java.util.List;
import java.time.LocalDateTime;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

public record EntradaRequest(
    @NotNull LocalDateTime fechaEntrada,
    @NotBlank String proveedor,
    @NotEmpty List<@Valid DetalleEntradaRequest> detalles
) {}
