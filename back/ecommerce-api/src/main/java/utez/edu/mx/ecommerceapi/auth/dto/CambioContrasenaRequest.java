package utez.edu.mx.ecommerceapi.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CambioContrasenaRequest(
        @NotBlank String contrasenaActual,
        @NotBlank @Size(min = 8, max = 255) String contrasenaNueva) {}
