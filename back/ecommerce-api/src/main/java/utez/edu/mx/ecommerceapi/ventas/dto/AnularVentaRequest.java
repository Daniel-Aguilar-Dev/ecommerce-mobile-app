package utez.edu.mx.ecommerceapi.ventas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record AnularVentaRequest(
        @NotBlank(message = "Indica el motivo de la anulación")
        @Size(max = 300, message = "El motivo no puede superar 300 caracteres")
        String motivo) {}
