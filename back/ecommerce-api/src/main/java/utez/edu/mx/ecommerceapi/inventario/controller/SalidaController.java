package utez.edu.mx.ecommerceapi.inventario.controller;

import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import utez.edu.mx.ecommerceapi.inventario.dto.SalidaRequest;
import utez.edu.mx.ecommerceapi.inventario.dto.SalidaResponse;
import utez.edu.mx.ecommerceapi.inventario.service.SalidaService;
import utez.edu.mx.ecommerceapi.shared.response.ApiResponse;

@Tag(name = "Salidas", description = "Registro e historial de mermas de inventario")
@RestController
@RequestMapping("/api/v1/salidas")
public class SalidaController {
    private final SalidaService service;
    public SalidaController(SalidaService service) { this.service = service; }

    @Operation(summary = "Registra una merma y descuenta stock disponible")
    @PostMapping
    public ResponseEntity<ApiResponse<SalidaResponse>> registrar(@Valid @RequestBody SalidaRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Merma registrada correctamente", service.registrar(request)));
    }

    @Operation(summary = "Consulta el historial de mermas, opcionalmente filtrado por producto")
    @GetMapping
    public ResponseEntity<ApiResponse<List<SalidaResponse>>> historial(@RequestParam(required = false) Long productoId) {
        return ResponseEntity.ok(ApiResponse.ok("Historial de salidas obtenido", service.historial(productoId)));
    }
}
