package utez.edu.mx.ecommerceapi.usuarios.controller;

import java.util.List;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;
import utez.edu.mx.ecommerceapi.usuarios.dto.*;
import utez.edu.mx.ecommerceapi.usuarios.entity.RolEnum;
import utez.edu.mx.ecommerceapi.usuarios.service.UsuarioService;

@Tag(name = "Usuarios internos", description = "Administración de cuentas de administrador y empleado")
@RestController
@RequestMapping("/api/v1/usuarios")
public class UsuarioController {
    private final UsuarioService service;
    public UsuarioController(UsuarioService service) { this.service = service; }

    @GetMapping
    @Operation(summary = "Lista usuarios internos con filtros opcionales")
    public ResponseEntity<ApiResponse<List<UsuarioResponse>>> listar(
            @RequestParam(required = false) RolEnum rol,
            @RequestParam(required = false) String query) {
        return ResponseEntity.ok(ApiResponse.ok("Usuarios obtenidos", service.listar(rol, query)));
    }

    @PostMapping
    @Operation(summary = "Crea un administrador o empleado")
    public ResponseEntity<ApiResponse<UsuarioResponse>> crear(@Valid @RequestBody UsuarioInternoRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Usuario interno creado", service.crear(request)));
    }

    @PatchMapping("/{id}/estado")
    @Operation(summary = "Activa o desactiva un usuario interno")
    public ResponseEntity<ApiResponse<UsuarioResponse>> estado(@PathVariable Long id,
            @Valid @RequestBody UsuarioEstadoRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Estado actualizado", service.cambiarEstado(id, request)));
    }

    @PatchMapping("/{id}/rol")
    @Operation(summary = "Cambia el rol de un usuario interno")
    public ResponseEntity<ApiResponse<UsuarioResponse>> rol(@PathVariable Long id,
            @Valid @RequestBody UsuarioRolRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Rol actualizado", service.cambiarRol(id, request)));
    }
}
