package utez.edu.mx.ecommerceapi.usuarios.dto;

import jakarta.validation.constraints.NotNull;

public record UsuarioEstadoRequest(@NotNull Boolean activo) {}
