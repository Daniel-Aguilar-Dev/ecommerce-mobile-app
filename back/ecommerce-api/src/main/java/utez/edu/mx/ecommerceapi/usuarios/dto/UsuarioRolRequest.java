package utez.edu.mx.ecommerceapi.usuarios.dto;

import jakarta.validation.constraints.NotNull;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;

public record UsuarioRolRequest(@NotNull RolEnum rol) {}
