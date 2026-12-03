package utez.edu.mx.ecommerceapi.usuarios.dto;

import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;

public record UsuarioResponse(Long id, String nombre, String apellidos, String correo,
        String telefono, RolEnum rol, boolean activo) {}
