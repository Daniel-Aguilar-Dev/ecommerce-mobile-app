package utez.edu.mx.ecommerceapi.auth.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record PerfilRequest(
        @NotBlank @Size(max = 50) String nombre,
        @NotBlank @Size(max = 100) String apellidos,
        @NotBlank @Email @Size(max = 255) String correo,
        @NotBlank @Size(max = 15)
        @Pattern(regexp = "^\\+?[0-9]{10,15}$") String telefono) {}
