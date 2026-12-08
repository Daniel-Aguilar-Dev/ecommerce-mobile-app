package utez.edu.mx.ecommerceapi.auth.controller;


import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.AllArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import utez.edu.mx.ecommerceapi.auth.dto.LoginRequest;
import utez.edu.mx.ecommerceapi.auth.dto.LoginResponse;
import utez.edu.mx.ecommerceapi.auth.dto.RefreshTokenRequest;
import utez.edu.mx.ecommerceapi.auth.dto.RegistroRequest;
import utez.edu.mx.ecommerceapi.auth.dto.RegistroResponse;
import utez.edu.mx.ecommerceapi.auth.dto.CambioContrasenaRequest;
import utez.edu.mx.ecommerceapi.auth.dto.PerfilRequest;
import utez.edu.mx.ecommerceapi.auth.dto.PerfilResponse;
import utez.edu.mx.ecommerceapi.auth.service.AuthService;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;

@Tag(name = "Auth")
@Controller
@AllArgsConstructor
@RequestMapping("api/v1/auth")
public class AuthController {

    private final AuthService authService;

    @Operation(summary = "Registro de usuario")
    @PostMapping("/registro")
    public ResponseEntity<ApiResponse<RegistroResponse>> registrar(@Valid @RequestBody RegistroRequest solicitud){
        RegistroResponse respuesta = authService.registrar(solicitud);

        return  ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Usuario registrado correctamente", respuesta));
    }


    @Operation(summary = "Login")
    @PostMapping("/login")
    public ResponseEntity<ApiResponse<LoginResponse>> login(@Valid @RequestBody LoginRequest solicitud) {
        LoginResponse respuesta =  authService.login(solicitud);

        return ResponseEntity.ok(ApiResponse.ok("Inicio de sesión correcto", respuesta));
    }

    @Operation(summary = "Renueva los tokens de acceso y refresh")
    @PostMapping("/refresh")
    public ResponseEntity<ApiResponse<LoginResponse>> renovar(
            @Valid @RequestBody RefreshTokenRequest solicitud
    ) {
        LoginResponse respuesta = authService.renovar(solicitud);
        return ResponseEntity.ok(ApiResponse.ok("Tokens renovados correctamente", respuesta));
    }

    @Operation(summary = "Revoca el refresh token de la sesión")
    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Void>> cerrarSesion(
            @Valid @RequestBody RefreshTokenRequest solicitud
    ) {
        authService.cerrarSesion(solicitud);
        return ResponseEntity.ok(ApiResponse.ok("Sesión cerrada correctamente"));
    }

    @Operation(summary = "Cambia la contraseña del usuario autenticado")
    @PutMapping("/contrasena")
    public ResponseEntity<ApiResponse<Void>> cambiarContrasena(@Valid @RequestBody CambioContrasenaRequest request) {
        authService.cambiarContrasena(request);
        return ResponseEntity.ok(ApiResponse.ok("Contraseña actualizada correctamente"));
    }

    @Operation(summary = "Consulta el perfil del usuario autenticado")
    @GetMapping("/perfil")
    public ResponseEntity<ApiResponse<PerfilResponse>> obtenerPerfil() {
        return ResponseEntity.ok(ApiResponse.ok("Perfil obtenido", authService.obtenerPerfil()));
    }

    @Operation(summary = "Actualiza los datos de contacto del usuario autenticado")
    @PutMapping("/perfil")
    public ResponseEntity<ApiResponse<PerfilResponse>> actualizarPerfil(@Valid @RequestBody PerfilRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Perfil actualizado correctamente", authService.actualizarPerfil(request)));
    }
}
