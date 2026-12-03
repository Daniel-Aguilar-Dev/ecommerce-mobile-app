package utez.edu.mx.ecommerceapi.usuarios.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;

public record UsuarioInternoRequest(
        @NotBlank @Size(max = 50) String nombre,
        @NotBlank @Size(max = 100) String apellidos,
        @NotBlank @Email @Size(max = 255) String correo,
        @NotBlank @Pattern(regexp = "^\\+?[0-9]{10,15}$") String telefono,
        @NotBlank @Size(min = 8, max = 255) String contrasena,
        RolEnum rol) {}
